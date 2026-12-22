---
name: pdlc-architecture
description: >-
  Architecture step of the PDLC (product development lifecycle) skills. Use when the user wants an architecture spec, tech design, or RFC for something they are about to build, e.g. "pdlc architecture", "write an architecture spec for X", "grill me and write the design". Interviews the user one question at a time (grill-me style) until every section of the chosen template is answered, writes the spec from references/architecture-spec-template.md or references/rfc-template.md, and publishes it to the repo, Confluence, Google Docs, or another connected place. Reads per-repo settings from .agents/skills/pdlc-architecture/config.yaml if present and asks for anything unset. Its output is the input to pdlc-implementation-specs.
---

# PDLC Architecture

> The interview below adapts the questioning approach of
> [Matt Pocock's `grill-me` skill](https://github.com/mattpocock/skills/blob/main/skills/productivity/grill-me/SKILL.md)
> (also in this repo as `grill-me`, upstream copy in
> `resources/mattpocock-skills/`): walk the decision tree one branch at a
> time, offer a recommended answer for every question, and read the code
> instead of asking when the code can answer.

Turn an idea into an architecture spec that a fresh engineer, or a fresh
agent, could build from. The spec is the input to `pdlc-implementation-specs`,
so it must make every consequential decision explicit, and say plainly which
ones are still open.

## Where this fits

```text
pdlc-architecture  ->  pdlc-implementation-specs  ->  pdlc-develop  ->  pdlc-pr-reviewer / pdlc-qa / pdlc-demo
(architecture spec)    (tasks + implementation specs)  (branches, worktrees, PRs)   (review, prove, show each PR)
```

The user runs the skills in this order and passes each one's output (a path
or URL) to the next.

## Settings (per-repo YAML)

Settings live in the repo the feature is built in, so each repo can have its
own preferences.

- **Sample:** [`config.sample.yaml`](config.sample.yaml) in this skill lists
  every setting and its options. It sets no values: nothing is assumed on the
  user's behalf.
- **Repo config:** `.agents/skills/pdlc-architecture/config.yaml` in the target repo.
  It applies only to that repo.

Rules:

1. At the start, read the repo config. If it does not exist, create it by
   copying the sample unchanged (every value unset), and tell the user in one
   line where it is.
2. For each setting this run needs: if the repo config has a value, use it and
   do not ask. If it is unset (`null`, empty, or missing), ask the user,
   listing the options from the sample. You may say which option you would
   pick and why, but never pick it silently.
3. Use the answer, and write it back into the repo config under the same key,
   keeping the file's comments and layout. Tell the user in one line which
   settings were saved, so they know the next run will not ask again.
4. If the user states a new preference mid-run ("put specs in Confluence from
   now on"), update the repo config the same way. An answer the user marks as
   a one-off ("just this time") is used but not saved.
5. Ask only for settings this run actually needs. If the destination is the
   repo, do not ask for Confluence settings.
6. A value that is not one of the listed options (or not a valid path, page,
   or folder) is treated as unset: say what was wrong and ask.
7. Never write secrets (tokens, passwords, API keys) into the YAML.
   Credentials come from connectors, CLIs that are already signed in, or
   environment variables.

## Length limits

The YAML sets `limits.max_words` and `limits.max_pages` for the architecture
spec. `0` means no limit for that measure. Ask for them, like any other
setting, before drafting, because they decide how much detail fits.

- Count words in the body: everything except the template's HTML comments,
  the metadata table, code blocks, and diagrams. For pages, use the
  destination's own page count when it gives one.
- If a draft is over a limit, tighten it before showing it: cut repetition,
  hedging, and background the reader does not need; prefer a table or a
  diagram to long prose. Keep every required section and every contract and
  decision.
- If it still does not fit, show the user which sections are longest and ask
  whether to raise the limit, cut scope, or move detail to an appendix that
  the limit does not count (and say so in the document).
- If the `technical-writing` or `unslop` skills are installed, use them to
  tighten and clean up the draft.
- Report the final word count, and the page count where the destination gives
  one, against each limit.

## Inputs

- What the user wants to build: a PRD, a PRFAQ, a feature file, an issue, a
  sentence, or a conversation. When a PRD exists, start from its requirements
  and do not re-ask what it already answers. If there is nothing to start
  from, ask for a one-paragraph description before the interview.
- The repo the feature is built in: always the current repo. It may be an
  existing codebase or a new, empty repo.
- Optional: related docs or links, and constraints the user already knows.

## Process

### 1. Load settings and context

Load settings as above. Read whatever the user pointed to. Explore the repo
enough to know the current architecture, the stack, the conventions, and the
parts this work will touch; in a new, empty repo, note that and ask about the
stack in the interview instead. Do not ask the user what the code already
says.

### 2. Choose the template

Use the `template` setting. If it is unset, ask:

- `architecture`: [references/architecture-spec-template.md](references/architecture-spec-template.md).
  Full system design: components, data, interfaces, cross-cutting concerns,
  and a decision log. Best when the output feeds implementation directly.
- `rfc`: [references/rfc-template.md](references/rfc-template.md). A proposal
  written to be reviewed and debated: motivation, design, drawbacks,
  alternatives, prior art, sign-off. Best when others must agree first.
- `custom`: a template file the user supplies (`custom_template_path`). Read
  it and treat its headings as the sections to fill.

Choose before the interview, because the template decides what you must ask
about. Settle the length limits (see [Length limits](#length-limits)) at the
same time.

### 3. Grill: interview until every section is answered

Build a list of open decisions from the template's sections, the user's input,
and what the code makes necessary (a migration of saved data, a second client,
an auth boundary, a failure mode nobody mentioned). Then interview:

- **One question at a time.** Each question resolves one decision.
- **Give a recommended answer** with each question, and a one-line reason, so
  the user can just say yes.
- **Walk the tree in dependency order.** Settle decisions that other decisions
  hang on first (scope, users, data ownership, sync vs async) before the ones
  that depend on them.
- **Explore instead of asking** whenever the codebase, docs, or a quick search
  can answer. Say what you found in one line.
- **Push back** on vague answers ("it should be fast", "scalable"): ask for a
  number, a limit, or an example.
- **Track progress.** Every few questions, show which template sections are
  resolved, which are open, and roughly how many questions remain.
- **Stop** when every section is either answered or recorded as an explicit
  open question that the user agrees can stay open. If `interview.max_questions`
  is set and reached, stop and list what is still open.

Keep a decision log as you go: decision, options considered, choice,
reason. It goes into the spec.

### 4. Draft the spec

Fill the chosen template. Rules:

- Write only what the interview, the user's input, or the code supports. Mark
  inferences as assumptions.
- Use concrete names, numbers, and contracts. Diagrams as Mermaid where a
  diagram is clearer than prose.
- Keep the "Implementation hints" section (or the RFC's rollout section)
  concrete enough that `pdlc-implementation-specs` can split the work:
  natural boundaries, ordering constraints, risky parts worth isolating.
- Fill the spec's metadata block (feature slug, status `draft`, template,
  date).
- Apply the length limits.

Show the user a short summary of the draft (sections, key decisions, open
questions) and ask for changes before publishing.

### 5. Choose the destination and publish

Use `destination.type`. If unset, find out what is available:

- `repo`: always available. Write the spec in `destination.repo.dir` (ask if
  unset), named after the feature (for example `<feature-slug>-architecture.md`
  or `<feature-slug>-rfc.md`), so one folder can hold many specs.
- `confluence`, `google-docs`, `notion`, or `other`: offer only the ones
  with a connected MCP server or connector in this session (an Atlassian or
  Confluence connector, Google Drive, Notion, and so on). Name the ones that
  are not connected and say they can be connected later.

For an external destination:

- **Location:** if the user gave a parent path (a Confluence parent page or
  folder, a Drive folder, a Notion parent), in the request or in the settings,
  create the doc there. Otherwise ask for one, and check it exists.
- **Privacy:** use `destination.private`. If it is unset, ask whether the doc
  should be private (visible only to the user) or shared like other docs in
  that location. If private, take the steps the destination needs: a
  Confluence page restriction to the user, a Google Doc shared with no one, a
  private Notion page. Check the setting took effect after creating the doc,
  and say so if the destination or connector could not make it private.
- Publishing is a write outside the repo, so show where it will go and who
  will be able to see it, and get the user's yes before creating the page or
  doc. Updating a page this skill already created for the same feature also
  gets a yes.

After publishing, read the page or file back to confirm it exists and looks
right.

### 6. Report

- Where the spec is (path or URL), with its word count, and page count where
  available, against the limits.
- Key decisions in a few lines, and open questions.
- Settings saved to `.agents/skills/pdlc-architecture/config.yaml` this run.
- Next step: `pdlc-implementation-specs`, passing this spec's path or URL.

## Principles

- The interview is the work. A spec with unasked questions just moves the
  guessing to the implementer.
- Recommend, don't decide. Every choice that changes the product, a contract,
  or cost is the user's.
- The code outranks memory. Read it before asking about it.
- Settings come from the repo's YAML or from the user, never from a guess.
