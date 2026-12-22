---
name: pdlc-develop
description: >-
  Build step of the PDLC (product development lifecycle) skills, run from Claude Code. Use when the user has an architecture spec and implementation specs (from pdlc-architecture and pdlc-implementation-specs, in the repo, Confluence, Jira, or elsewhere) and wants them turned into working code, e.g. "pdlc develop", "build these implementation specs". Builds the dependency graph, runs subagents wave by wave in dependency order, puts each task in a branch or a worktree as the user chooses, and pushes and opens draft, open, or stacked PRs on GitHub or Bitbucket as configured. Reads per-repo settings from .agents/skills/pdlc-develop/config.yaml if present and asks for anything unset. Hands each PR to pdlc-pr-reviewer, pdlc-qa and pdlc-demo.
---

# PDLC Develop

Take one architecture spec and the implementation specs the user wants
built, passed as an index page or a list of spec pages or URLs, and turn them
into working, verified code: one branch or worktree per task, built by
subagents in dependency order, pushed and opened as PRs the way the user
wants.

This skill assumes it runs in **Claude Code**, where it can start subagents
(the Agent / Task tool). If subagents are not available, it runs the same plan
one task at a time and says so.

## Where this fits

```text
pdlc-architecture  ->  pdlc-implementation-specs  ->  pdlc-develop  ->  pdlc-pr-reviewer / pdlc-qa / pdlc-demo
(architecture spec)    (tasks + implementation specs)  (branches, worktrees, PRs)   (review, prove, show each PR)
```

The user runs the skills in this order and passes each one's output (a path
or URL) to the next.

## Settings (per-repo YAML)

Settings live in the repo being built, so each repo can have its own
preferences.

- **Sample:** [`config.sample.yaml`](config.sample.yaml) in this skill lists
  every setting and its options. It sets no values: nothing is assumed on the
  user's behalf.
- **Repo config:** `.agents/skills/pdlc-develop/config.yaml` in the target repo. It
  applies only to that repo.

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
   settings were saved.
4. If the user states a new preference mid-run ("use worktrees from now on"),
   update the repo config the same way. An answer marked as a one-off ("just for
   this feature") is used but not saved.
5. Ask only for settings this run needs. If `pr.mode` is `none`, do not ask
   about PR provider details.
6. Ask all the unset settings the run needs **in one round, before any
   subagent starts**, so the build is not interrupted later.
7. A value that is not one of the listed options is treated as unset: say what
   was wrong and ask.
8. Never write secrets into the YAML. Git hosts are reached through signed-in
   CLIs (`gh`), connectors, or environment variables.

## Inputs

- The architecture spec (path or URL).
- The implementation specs the user wants built: an index page (a repo
  `index.md`, a Confluence parent page, a Jira epic, a GitHub tracking issue)
  or a list of spec files, sub-pages, or URLs. The user may pick only some of
  the specs in an index. Read external specs through the
  matching connector; if it is not connected, say so and ask the user to
  connect it or paste the specs. If either input is missing, ask for it.

## Process

### 1. Load settings, specs, and the repo state

Load settings as above. Read the architecture spec and every implementation
spec that is relevant to this user request. For each task record: ID, title, type (AFK/HITL), depends on, owned
files, acceptance criteria, verification commands, QA and demo notes.

Check the repo: current branch, uncommitted changes, the base branch
(`branch.base` setting, or ask; offer the repo's default branch as one
option), and that the git host remote exists. If the working tree is dirty,
stop and ask what to do with the changes. Never stash or discard them on your
own.

If a task's branch (by `branch.name_pattern`) or PR already exists from an
earlier run, ask whether to resume, restart, or skip that task.

### 2. Build the dependency graph and waves

- Find each task's dependencies, in this order:
  1. the index's dependency column, when the specs came with an index;
  2. each spec's own `Depends on` field;
  3. when neither has them (for example a plain list of specs or URLs), work
     the graph out from the specs: which tasks create the files, schemas,
     contracts, or data that others use. Show the inferred graph and get the
     user's yes before building on it.
  If the index and a spec disagree, show both and ask which is right.
- A dependency on a spec the user did not include: ask whether to add it,
  treat it as already done (it is merged), or stop.
- Stop and report if there is a cycle.
- Wave 1 is every task with no unfinished dependency. Each later wave is the
  tasks whose dependencies are all in earlier waves.
- Inside a wave, tasks that own the same files, share a migration, or change
  the same contract run one after another, not in parallel.
- Cap parallel subagents at `execution.max_parallel_subagents`.

### 3. Settle how to build and ship (one round of questions)

Collect every setting below that is unset, and ask them together:

- **Isolation** (`isolation`): `branch` (one branch per task, worked on in
  turn in this checkout) or `worktree` (one git worktree per task, so tasks in
  a wave really run in parallel). Worktrees are the safer choice for parallel
  waves; with `branch`, parallel tasks still each get their own branch but run
  one at a time.
- **Worktree location and tool** (`worktree.dir`, `worktree.tool`), if
  isolation is `worktree`: worktrunk (`wt`), treehouse, or plain
  `git worktree`.
- **Branch naming** (`branch.name_pattern`).
- **Git host** (`vcs.provider`): `github`, `bitbucket`, or `none` (local
  branches only, no push).
- **PR mode** (`pr.mode`): `none` (push only, or not even push if the provider
  is `none`), `draft`, or `open` (ready for review).
- **PR strategy** (`pr.strategy`):
  - `independent`: every task's branch starts from the base branch and its PR
    targets the base branch. A task that depends on another cannot start
    until that one is merged, unless the user allows stacking for that part.
  - `stacked`: a task's branch starts from its dependency's branch, and its PR
    targets that branch, so the chain can be reviewed in order before anything
    merges.
- **Stack tool** (`pr.stack_tool`), if stacked: plain `git` with the host's
  CLI, or a tool the user already uses (Graphite, git-town, spr).
- **Wave continuation** (`execution.auto_continue_waves`): start the next
  wave on its own when the current one passes, or ask each time.
- **Hand-off** (`handoff.*`): which of `pdlc-pr-reviewer`, `pdlc-qa`, and
  `pdlc-demo` to run on each PR, whether after each spec or after all of them,
  and whether in subagents, inline, or not at all because a remote pipeline
  runs them.
- **Issue status** (`issue_status.*`), if the specs link to Jira or GitHub
  issues: whether to move them to in progress and in review, and the status
  names to use.

Then show the plan and get the user's yes before starting:

- Waves, with the tasks in each, what runs in parallel, and why anything is
  serialized.
- For each task: branch name, worktree path (if any), base branch, and PR
  target.
- What will be pushed and which PRs will be created, as draft or open.

### 4. Run each wave with subagents

For each task in the wave:

1. Create its branch (and worktree, if used, with the tool in
   `worktree.tool`) from the right base:
   - `independent`: the base branch.
   - `stacked`, one dependency: the dependency's branch, at its latest
     verified commit.
   - `stacked`, several dependencies: the dependency branch that is last in
     dependency order, with the other dependency branches merged in. If that
     merge conflicts, stop and ask.
2. Start one subagent with the brief in
   [references/subagent-brief.md](references/subagent-brief.md), filled in:
   the implementation spec, the relevant architecture spec sections, the
   branch or worktree, owned files, files it must not touch, verification
   commands, and the report it must return.
3. HITL tasks: the subagent works up to the gate named in the spec, stops,
   and reports the question. Ask the user, then continue that task with their
   answer.

When a subagent finishes, check its work yourself before marking the task
done:

- The diff stays inside the files it owns (or the report explains why not).
- The spec's verification commands pass when you run them in that branch or
  worktree.
- Each acceptance criterion has a test or a stated manual check.
- Commits reference the task ID.

If a task fails or is blocked, stop every task that depends on it, keep the
others going, and ask the user whether to fix, retry, skip, or replan. Never
start dependent work on top of a failing task unless the user accepts the
risk for that task.

### 5. Push and open PRs

When a task passes and `pr.mode` is not `none`:

- Push its branch. If `confirm_before_push` is `true`, or unset and not yet
  answered, ask before the first push of the run.
- Create the PR with the body from
  [references/pr-body-template.md](references/pr-body-template.md): links to
  the architecture spec and implementation spec, what changed, verification
  results, and the dependency and stack position.
- **GitHub**: `gh pr create --base <target> --head <branch>`, with `--draft`
  when `pr.mode` is `draft`. Add reviewers and labels from settings.
- **Bitbucket**: use a connected Bitbucket MCP server or CLI if there is one;
  otherwise the REST API (`POST /2.0/repositories/{workspace}/{repo_slug}/pullrequests`
  for Bitbucket Cloud, or the Data Center/Server API at `vcs.bitbucket.server_url`),
  with credentials from the environment. For draft PRs, use the host's draft
  flag where the Bitbucket version supports it; if it is rejected, open it
  with a `Draft:` title prefix and tell the user.
- **Stacked PRs**: target the dependency's branch, list the whole stack in
  each PR body in order, and when a lower PR merges, retarget the next one to
  its new base (or let the stack tool do it).

Read each PR back after creating it and record its URL. Never merge or approve
a PR; that stays with the user and their reviewers.

### 6. Keep the issue tracker in step

When a spec clearly links to a Jira issue or a GitHub issue (an issue key or
number in its metadata, or the spec is the issue), and `issue_status.update`
is `true`:

- When a task's subagent starts, move its issue to the in-progress status
  (`issue_status.in_progress`).
- When its PR is created, move the issue to the in-review status
  (`issue_status.in_review`) and add the PR link to it.
- In Jira, use the workflow transitions available on the issue; if the
  configured status is not one of them, ask. For a GitHub issue, set the
  status field of the GitHub Project it belongs to, or, if it is in no
  project, apply the configured label.

If the specs live in Confluence, add each PR's link to its task's page when
the user agrees.

### 7. Hand off to review, QA, and demo

Run only the hand-offs enabled in the `handoff` settings, and run them the
way those settings say:

- **When** (`handoff.timing`): `after-each-spec` hands each PR off as soon as
  it is opened; `after-all-specs` waits until every task has its PR, then
  hands them all off.
- **How** (`handoff.execution`): `subagent` runs each hand-off in its own
  subagent, so reviews run in parallel and stay independent of the code's
  author; `inline` runs them one at a time in this session; `remote-pipeline`
  skips them here because a CI pipeline or other remote job runs them on each
  PR, and the report says so.

The hand-offs:

- `pdlc-pr-reviewer`: a fresh review of the PR, on GitHub or Bitbucket.
- `pdlc-qa`: runs the tests and the spec's **QA notes** and writes results to
  the PR's QA section.
- `pdlc-demo`: captures what the spec's **Demo notes** describe and writes the
  PR's Demo section.

For stacked PRs, run them bottom of the stack first. These skills each own
their own section of the PR body, so they can run in any combination.

### 8. Report

- Tasks done, blocked, and skipped, by wave.
- Branches, worktrees, and PRs (with links and draft/open state).
- Verification results per task.
- What still needs the user: HITL answers, failed tasks, PRs to review and
  merge, and the merge order for a stack.
- Settings saved to `.agents/skills/pdlc-develop/config.yaml` this run.

## Principles

- Dependency order beats speed. Never build on unverified work.
- Each subagent gets one task, clear ownership, and a definite report.
- How work is isolated and shipped is the user's choice, recorded per repo.
- Push and PR creation are visible to others; merging and approving never
  happen here.
