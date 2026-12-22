#!/usr/bin/env bash
# Installs the agent skills listed in .agents/skills.yml.
#
#   .agents/install-skills.sh            install / sync skills (idempotent)
#   .agents/install-skills.sh --update   move every skills repo to its latest
#                                        commit and pin that commit in skills.yml
#   .agents/install-skills.sh --update pstack-claude   same, for one repo
#   .agents/install-skills.sh --check    report drift and skills not selected;
#                                        changes nothing, exits 1 on drift
#
# Each source in skills.yml is a git submodule in .agents/skills-repos/<name>,
# pinned to its `ref`. Each selected skill ends up in .agents/skills/<name>,
# either as a relative symlink into the submodule (mode: link) or as a copy
# (mode: copy). .claude/skills is a symlink to .agents/skills.
#
# Skills this script installed are listed in .agents/skills/.managed. A skill
# removed from skills.yml is removed from .agents/skills; skills you wrote by
# hand in .agents/skills are never touched. A source removed from skills.yml
# has its submodule removed.
#
# Copied skills keep their config.yaml / config.yml / config.json when
# reinstalled, so per-repo skill settings survive updates.
#
# Kept in sathish316/apify-commons (agentic-engineering/install-skills.sh);
# agentic-engineering-setup.sh copies it into each repo. Works with bash 3.2
# (macOS) and needs only git and awk.
set -euo pipefail
export LC_ALL=C

ME="install-skills.sh"
die()  { echo "$ME: error: $*" >&2; exit 1; }
warn() { echo "$ME: warning: $*" >&2; }
info() { echo "$ME: $*"; }

MODE=install
UPDATE_ONLY=""
while [ $# -gt 0 ]; do
  case "$1" in
    --update) MODE=update; shift
      while [ $# -gt 0 ] && [ "${1#-}" = "$1" ]; do UPDATE_ONLY="$UPDATE_ONLY $1"; shift; done ;;
    --check) MODE=check; shift ;;
    -h|--help) sed -n '2,25p' "$0"; exit 0 ;;
    *) die "unknown argument: $1 (see --help)" ;;
  esac
done

ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || die "run this inside a git repository"
cd "$ROOT"

AGENTS_DIR=.agents
CONFIG="$AGENTS_DIR/skills.yml"
REPOS_DIR="$AGENTS_DIR/skills-repos"
SKILLS_DIR="$AGENTS_DIR/skills"
MANAGED="$SKILLS_DIR/.managed"
[ -f "$CONFIG" ] || die "$CONFIG not found"

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
PARSED="$TMP/parsed"

# --- skills.yml parser -------------------------------------------------------
# Supports the subset of YAML that skills.yml uses:
#   sources:            map of source name -> map of url/ref/path/mode
#   skills:             map of category -> list of "source/skill" (globs allowed)
# Emits tab-separated records: S <source> <key> <value>  and  K <category> <item>
parse_config() {
  awk '
    function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t\r]+$/, "", s); return s }
    function unquote(s) {
      if (s ~ /^".*"$/ || s ~ /^\047.*\047$/) s = substr(s, 2, length(s) - 2)
      return s
    }
    {
      line = $0
      sub(/\r$/, "", line)
      if (line ~ /^[ \t]*#/) next
      sub(/[ \t]+#.*$/, "", line)
      if (line ~ /^[ \t]*$/) next
      match(line, /^ */); indent = RLENGTH
      body = trim(line)
      if (indent == 0) {
        if (body ~ /^[A-Za-z_]+:/) {
          key = body; sub(/:.*/, "", key)
          section = key; src = ""; cat = ""; srcindent = -1
          next
        }
        print "E\t" NR "\t" $0; next
      }
      if (section == "sources") {
        if (body ~ /^[A-Za-z0-9._-]+:$/ && (srcindent < 0 || indent <= srcindent)) {
          srcindent = indent; src = body; sub(/:$/, "", src)
          print "S\t" src "\t_\t_"; next
        }
        if (src != "" && indent > srcindent && body ~ /^[a-z_]+:/) {
          k = body; sub(/:.*/, "", k)
          v = body; sub(/^[a-z_]+:[ \t]*/, "", v)
          print "S\t" src "\t" k "\t" unquote(trim(v)); next
        }
        print "E\t" NR "\t" $0; next
      }
      if (section == "skills") {
        if (body ~ /^- /) {
          item = body; sub(/^- +/, "", item)
          print "K\t" (cat == "" ? "default" : cat) "\t" unquote(trim(item)); next
        }
        if (body ~ /^[A-Za-z0-9._ -]+:$/) { cat = body; sub(/:$/, "", cat); next }
        print "E\t" NR "\t" $0; next
      }
      # other top-level keys (version, ...) and their children are ignored
    }
  ' "$CONFIG" > "$PARSED"
  if grep -q '^E' "$PARSED"; then
    awk -F'\t' '$1=="E"{print "  line " $2 ": " $3}' "$PARSED" >&2
    die "could not read $CONFIG (lines above)"
  fi
}

sources()        { awk -F'\t' '$1=="S" && $3=="_" {print $2}' "$PARSED"; }
is_source()      { awk -F'\t' -v s="$1" '$1=="S" && $3=="_" && $2==s {f=1} END {exit !f}' "$PARSED"; }
src_attr()       { awk -F'\t' -v s="$1" -v k="$2" '$1=="S" && $2==s && $3==k {print $4}' "$PARSED" | tail -n 1; }
skill_entries()  { awk -F'\t' '$1=="K" {print $3 "\t" $2}' "$PARSED"; }

src_mode() { m=$(src_attr "$1" mode); echo "${m:-link}"; }
src_path() {
  p=$(src_attr "$1" path); p="${p%/}"; p="${p#./}"
  [ "$p" = "." ] && p=""
  echo "$p"
}
src_skills_root() { p=$(src_path "$1"); echo "$REPOS_DIR/$1${p:+/$p}"; }

validate_config() {
  [ -n "$(sources)" ] || die "$CONFIG lists no sources"
  for s in $(sources); do
    case "$s" in *[!A-Za-z0-9._-]*) die "bad source name '$s'";; esac
    [ -n "$(src_attr "$s" url)" ] || die "source '$s' has no url"
    case "$(src_mode "$s")" in link|copy) ;; *) die "source '$s': mode must be link or copy";; esac
    [ -n "$(src_attr "$s" ref)" ] || warn "source '$s' has no ref; its submodule commit is not pinned in skills.yml"
  done
  skill_entries | while IFS="$(printf '\t')" read -r item _cat; do
    s="${item%%/*}"
    [ "$s" != "$item" ] || die "skill '$item' must be written as <source>/<skill>"
    is_source "$s" || die "skill '$item' names unknown source '$s'"
  done
}

# --- submodules --------------------------------------------------------------
submodule_name_for_path() {
  [ -f .gitmodules ] || return 0
  { git config -f .gitmodules --get-regexp '^submodule\..*\.path$' 2>/dev/null || true; } |
    awk -v p="$1" '$2==p { n=$1; sub(/^submodule\./, "", n); sub(/\.path$/, "", n); print n }'
}

have_commit() { git -C "$1" cat-file -e "$2^{commit}" 2>/dev/null; }

checkout_ref() { # <submodule path> <ref>
  sm="$1"; ref="$2"
  if ! have_commit "$sm" "$ref"; then
    git -C "$sm" fetch -q origin "$ref" 2>/dev/null || git -C "$sm" fetch -q origin
  fi
  have_commit "$sm" "$ref" || die "$sm: commit $ref not found upstream"
  if [ "$(git -C "$sm" rev-parse HEAD)" != "$(git -C "$sm" rev-parse "$ref^{commit}")" ]; then
    git -C "$sm" checkout -q --detach "$ref"
  fi
}

set_ref_in_config() { # <source> <sha>: replaces the source's ref: line, or adds one after url:
  if [ -n "$(src_attr "$1" ref)" ]; then action=replace; else action=insert; fi
  awk -v s="$1" -v sha="$2" -v action="$action" '
    function indent_of(l) { match(l, /^ */); return RLENGTH }
    {
      line = $0
      if (line ~ /^[^ #]/) { section = line; sub(/:.*/, "", section); cur = ""; srcind = -1 }
      else if (section == "sources" && line ~ /^ +[A-Za-z0-9._-]+:[ \t]*(#.*)?$/ && (srcind < 0 || indent_of(line) <= srcind)) {
        srcind = indent_of(line); cur = line; sub(/^ +/, "", cur); sub(/:.*/, "", cur)
      }
      else if (section == "sources" && cur == s && action == "replace" && line ~ /^ +ref:/) {
        print substr(line, 1, indent_of(line)) "ref: " sha; next
      }
      print line
      if (section == "sources" && cur == s && action == "insert" && line ~ /^ +url:/) {
        print substr(line, 1, indent_of(line)) "ref: " sha
      }
    }
  ' "$CONFIG" > "$TMP/cfg"
  cat "$TMP/cfg" > "$CONFIG"
}

sync_submodule() { # <source>
  s="$1"; sm="$REPOS_DIR/$s"; url=$(src_attr "$s" url); ref=$(src_attr "$s" ref)
  name=$(submodule_name_for_path "$sm")
  if [ -z "$name" ]; then
    if [ -e "$sm" ] && [ -n "$(ls -A "$sm" 2>/dev/null)" ]; then
      die "$sm exists but is not a submodule; move it away and rerun"
    fi
    info "adding submodule $sm ($url)"
    mkdir -p "$REPOS_DIR"
    git submodule add -q -- "$url" "$sm"
    name=$(submodule_name_for_path "$sm")
  else
    if [ "$(git config -f .gitmodules --get "submodule.$name.url")" != "$url" ]; then
      info "$sm: url changed to $url"
      git config -f .gitmodules "submodule.$name.url" "$url"
      git submodule sync -q -- "$sm"
    fi
    git submodule update --init -q -- "$sm"
  fi
  wanted=0
  case " $UPDATE_ONLY " in "  "|*" $s "*) wanted=1 ;; esac
  if [ "$MODE" = update ] && [ "$wanted" = 1 ]; then
    latest=$(git -C "$sm" ls-remote origin HEAD | awk 'NR==1 {print $1}')
    [ -n "$latest" ] || die "$sm: could not read the latest commit of $url"
    if [ "$latest" != "$ref" ]; then
      info "$s: $ref -> $latest"
      set_ref_in_config "$s" "$latest"
      ref="$latest"
    fi
  fi
  [ -n "$ref" ] && checkout_ref "$sm" "$ref"
  git add -- "$sm"
}

remove_unlisted_submodules() {
  [ -f .gitmodules ] || return 0
  { git config -f .gitmodules --get-regexp '^submodule\..*\.path$' 2>/dev/null || true; } | awk '{print $2}' |
  while read -r p; do
    case "$p" in "$REPOS_DIR"/*) ;; *) continue ;; esac
    s="${p#"$REPOS_DIR"/}"
    is_source "$s" && continue
    n=$(submodule_name_for_path "$p")
    info "removing submodule $p (no longer in skills.yml)"
    git submodule deinit -q -f -- "$p" || true
    git rm -q -f -- "$p"
    [ -n "$n" ] && rm -rf "$(git rev-parse --git-dir)/modules/$n"
  done
}

# --- skills ------------------------------------------------------------------
# Writes "<skill>\t<source>" lines for every selected skill to $TMP/desired.
resolve_skills() {
  : > "$TMP/desired"
  skill_entries | while IFS="$(printf '\t')" read -r item _cat; do
    s="${item%%/*}"; pat="${item#*/}"; root=$(src_skills_root "$s")
    [ -d "$root" ] || die "$root not found (is the submodule checked out?)"
    found=0
    for d in "$root"/*/; do
      [ -f "${d}SKILL.md" ] || continue
      n=$(basename "$d")
      # shellcheck disable=SC2254
      case "$n" in $pat) printf '%s\t%s\n' "$n" "$s" >> "$TMP/desired"; found=1 ;; esac
    done
    [ "$found" = 1 ] || die "skill '$item' matches nothing in $root"
  done
  sort -u "$TMP/desired" -o "$TMP/desired"
  dup=$(awk -F'\t' 'seen[$1]++ && !shown {print $1; shown=1}' "$TMP/desired")
  [ -z "$dup" ] || die "skill '$dup' is selected from two sources: $(awk -F'\t' -v n="$dup" '$1==n{printf "%s ", $2}' "$TMP/desired")"
}

link_target() { # <skill> <source>  (relative to .agents/skills)
  p=$(src_path "$2"); echo "../skills-repos/$2${p:+/$p}/$1"
}

preserve_names="config.yaml config.yml config.json"

install_skill() { # <skill> <source>
  n="$1"; s="$2"; dest="$SKILLS_DIR/$n"
  if [ "$(src_mode "$s")" = link ]; then
    t=$(link_target "$n" "$s")
    if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$t" ]; then return 0; fi
    rm -rf "$dest"
    ln -s "$t" "$dest"
  else
    keep="$TMP/keep-$n"; mkdir -p "$keep"
    if [ -d "$dest" ] && [ ! -L "$dest" ]; then
      for f in $preserve_names; do [ -f "$dest/$f" ] && cp -p "$dest/$f" "$keep/$f"; done
    fi
    rm -rf "$dest"
    cp -R "$(src_skills_root "$s")/$n" "$dest"
    for f in $preserve_names; do [ -f "$keep/$f" ] && cp -p "$keep/$f" "$dest/$f"; done
  fi
  return 0
}

sync_skills() {
  mkdir -p "$SKILLS_DIR"
  touch "$MANAGED"
  { grep -v '^#' "$MANAGED" || true; } | sed '/^$/d' | sort -u > "$TMP/managed"
  cut -f1 "$TMP/desired" > "$TMP/desired-names"
  # remove skills that were installed by this script but are no longer selected
  comm -23 "$TMP/managed" "$TMP/desired-names" | while read -r n; do
    info "removing skill $n (no longer in skills.yml)"
    rm -rf "${SKILLS_DIR:?}/$n"
  done
  # refuse to overwrite a skill someone wrote by hand
  while IFS="$(printf '\t')" read -r n s; do
    if { [ -e "$SKILLS_DIR/$n" ] || [ -L "$SKILLS_DIR/$n" ]; } && ! grep -qx -- "$n" "$TMP/managed"; then
      die "$SKILLS_DIR/$n already exists and was not installed by this script; rename it or drop $s/$n from skills.yml"
    fi
  done < "$TMP/desired"
  linked=0; copied=0
  while IFS="$(printf '\t')" read -r n s; do
    install_skill "$n" "$s"
    if [ "$(src_mode "$s")" = link ]; then linked=$((linked + 1)); else copied=$((copied + 1)); fi
  done < "$TMP/desired"
  { echo "# Skills installed by .agents/install-skills.sh from .agents/skills.yml. Do not edit."
    cat "$TMP/desired-names"; } > "$MANAGED"
  info "$((linked + copied)) skills installed in $SKILLS_DIR ($linked linked, $copied copied)"
}

ensure_claude_link() {
  if [ -L .claude/skills ]; then
    [ "$(readlink .claude/skills)" = "../.agents/skills" ] || warn ".claude/skills points to $(readlink .claude/skills), not ../.agents/skills"
  elif [ -e .claude/skills ]; then
    warn ".claude/skills is a directory; run agentic-engineering-setup.sh to move it into .agents/skills"
  else
    mkdir -p .claude
    ln -s ../.agents/skills .claude/skills
    git add -- .claude/skills
  fi
}

# --- check -------------------------------------------------------------------
check() {
  drift=0
  for s in $(sources); do
    sm="$REPOS_DIR/$s"; ref=$(src_attr "$s" ref)
    if [ ! -e "$sm/.git" ]; then echo "drift: $sm is not checked out (run $ME)"; drift=1; continue; fi
    if [ -n "$ref" ] && [ "$(git -C "$sm" rev-parse HEAD)" != "$ref" ]; then
      echo "drift: $sm is at $(git -C "$sm" rev-parse --short HEAD), skills.yml pins ${ref:0:12}"; drift=1
    fi
  done
  [ "$drift" = 0 ] || { echo "run .agents/install-skills.sh"; exit 1; }
  resolve_skills
  { grep -v '^#' "$MANAGED" 2>/dev/null || true; } | sed '/^$/d' | sort -u > "$TMP/managed"
  cut -f1 "$TMP/desired" > "$TMP/desired-names"
  comm -13 "$TMP/managed" "$TMP/desired-names" | sed 's/^/drift: not installed: /'
  comm -23 "$TMP/managed" "$TMP/desired-names" | sed 's/^/drift: installed but not in skills.yml: /'
  [ -z "$(comm -3 "$TMP/managed" "$TMP/desired-names")" ] || drift=1
  while IFS="$(printf '\t')" read -r n s; do
    if [ "$(src_mode "$s")" = link ] && [ "$(readlink "$SKILLS_DIR/$n" 2>/dev/null)" != "$(link_target "$n" "$s")" ]; then
      echo "drift: $SKILLS_DIR/$n does not link to $(link_target "$n" "$s")"; drift=1
    fi
  done < "$TMP/desired"
  for s in $(sources); do
    root=$(src_skills_root "$s")
    for d in "$root"/*/; do
      [ -f "${d}SKILL.md" ] || continue
      n=$(basename "$d")
      awk -F'\t' -v n="$n" -v s="$s" '$1==n && $2==s {f=1} END {exit !f}' "$TMP/desired" ||
        echo "available, not selected: $s/$n"
    done
  done
  if [ "$drift" = 0 ]; then echo "in sync: $(wc -l < "$TMP/desired" | tr -d ' ') skills"; else exit 1; fi
}

# --- main --------------------------------------------------------------------
parse_config
validate_config
if [ "$MODE" = check ]; then check; exit 0; fi
for s in $(sources); do sync_submodule "$s"; done
remove_unlisted_submodules
resolve_skills
sync_skills
ensure_claude_link
git add -A -- "$SKILLS_DIR" "$CONFIG"
[ -f .gitmodules ] && git add -- .gitmodules
info "done; review with 'git status' and commit"
