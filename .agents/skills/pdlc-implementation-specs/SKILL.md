---
name: pdlc-implementation-specs
description: >-
  Implementation step of the PDLC (product development lifecycle) skills. Use when the user has an architecture spec or RFC (from pdlc-architecture, in the repo, Confluence, or Google Docs) and wants it split into tasks with implementation specs, e.g. "pdlc implementation specs", "break this architecture spec into tasks". Proposes a task breakdown with dependencies, confirms it with the user, then writes one implementation spec per task from references/implementation-spec-template.md and publishes them to the repo, Confluence, Jira, or another connected place. Reads per-repo settings from .agents/skills/pdlc-implementation-specs/config.yaml if present and asks for anything unset. Its output is the input to pdlc-develop.
---

# PDLC Implementation Specs

Turn one architecture spec into a set of tasks, each with an implementation
spec precise enough that a subagent can build it without asking questions, in
an order the dependencies allow.

## Where this fits

```text
pdlc-architecture  ->  pdlc-implementation-specs  ->  pdlc-develop  ->  pdlc-pr-reviewer / pdlc-qa / pdlc-demo
(architecture spec)    (tasks + implementation specs)  (branches, worktrees, PRs)   (review, prove, show each PR)
```

The user runs the skills in this order and passes each one's output (a path
or URL) to the next.

Each implementation spec carries its own acceptance criteria, QA notes, and
demo notes, so `pdlc-qa` and `pdlc-demo` have something concrete to check and
show once `pdlc-develop` opens the PRs.

## Settings (per-repo YAML)

Settings live in the repo the feature is built in, so each repo can have its
own preferences.

- **Sample:** [`config.sample.yaml`](config.sample.yaml) in this skill lists
  every setting and its options. It sets no values: nothing is assumed on the
  user's behalf.
- **Repo config:** `.agents/skills/pdlc-implementation-specs/config.yaml` in the target
  repo. It applies only to that repo.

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
4. If the user states a new preference mid-run ("put these in Jira from now
   on"), update the repo config the same way. An answer the user marks as a
   one-off is used but not saved.
5. Ask only for settings this run needs. If the destination is the repo, do
   not ask for Jira settings.
6. A value that is not one of the listed options (or a path, project, or page
   that does not exist) is treated as unset: say what was wrong and ask.
7. Never write secrets into the YAML. Credentials come from connectors,
   signed-in CLIs, or environment variables.

## Length limits

The YAML sets `limits.max_words` and `limits.max_pages` for each
implementation spec (each task's spec is checked on its own). `0` means no
limit for that measure. Ask for them, like any other setting, before
drafting, because they decide how much detail fits.

- Count words in the body: everything except the template's HTML comments,
  the metadata table, and code blocks. For pages, use the
  destination's own page count when it gives one.
- If a draft is over a limit, tighten it before showing it: cut repetition,
  hedging, and background the reader does not need; link to the
  architecture spec instead of repeating it. Keep every required section and
  every contract, acceptance criterion, and decision.
- If it still does not fit, show the user which sections are longest and ask
  whether to raise the limit, cut scope, or move detail to an appendix that
  the limit does not count (and say so in the document).
- Report the final word count, and the page count where the destination gives
  one, against each limit.

## Inputs

One of:

- A path to an architecture spec or RFC in the repo.
- A Confluence page, Google Doc, Notion page, or other URL. Read it through
  the matching connector. If that connector is not connected, say so and ask
  the user to connect it or paste the spec.

If no input is given, ask for the spec.

## Process

### 1. Load settings, the spec, and the code

Load settings as above. Read the whole architecture spec, including the
decision log, implementation hints (or the RFC's rollout plan), and open
questions. Explore the codebase enough to know where each part of the design
lands: modules, files, test conventions, build and lint commands.

If the spec has open questions that block a task, list them and ask the user
to settle them now, or agree to carry them as a HITL task.

### 2. Propose the task breakdown

Split the work into tasks. Each task should be:

- **Independently understandable and verifiable**: it has its own acceptance
  criteria and its own test signal.
- **Small**: about half a day or less for one agent or human to implement
  and test (or the size in
  `breakdown.max_task_size`). Split bigger ones.
- **Owned**: it names the files or modules it will change, so parallel work
  does not collide.
- **Typed**: `AFK` (an agent can finish it alone) or `HITL` (needs a human
  decision or review during the build). Prefer AFK when the spec already
  decides the question.

Prefer capability-shaped tasks (one behaviour end to end) over layer-shaped
ones, except where a prerequisite (a schema migration, a shared contract, a
new library) is risky enough to isolate and others depend on it.

Present the breakdown as a table:

| ID | Title | Type | Depends on | Owns (files/modules) | Covers (spec sections, requirements) | Verification |
| --- | --- | --- | --- | --- | --- | --- |

Use IDs with the `breakdown.id_prefix` setting (for example `T01`, `T02`).

Then show the dependency graph and the execution waves it implies:

```mermaid
flowchart LR
  T01 --> T02
  T01 --> T03
  T02 --> T04
  T03 --> T04
```

- Wave 1: tasks with no dependencies.
- Wave N: tasks whose dependencies are all in earlier waves.
- Flag tasks in the same wave that own the same files: they must run one after
  another.

Check the graph before showing it: no cycles, no task that depends on a task
that does not exist, every functional requirement and goal in the spec covered
by at least one task. Name any requirement no task covers.

### 3. Confirm with the user

Ask:

- Is the granularity right (too coarse, too fine)?
- Are the dependencies right? Point out each dependency you inferred rather
  than read from the spec.
- Should any tasks be merged or split?
- Are the HITL tasks the right ones?

Iterate until the user approves. Do not write specs before approval.

### 4. Write an implementation spec per task

Settle the length limits (see [Length limits](#length-limits)) first. Use
the template from the `template` setting:

- `default`: [references/implementation-spec-template.md](references/implementation-spec-template.md).
- `custom`: the file at `custom_template_path`.

For each task, fill every section. Rules:

- Link to the architecture spec sections the task implements and the
  contracts it must honour, mostly with heading links (for example
  `architecture.md#74-interfaces-and-contracts`). Do not repeat any text from
  the architecture spec; the implementer follows the links.
- Acceptance criteria must be checkable by a test or a clear manual step.
- Give the commands to verify (tests, lint, type check) as they exist in this
  repo.
- Fill **QA notes** (cases `pdlc-qa` should run) and **Demo notes** (what
  `pdlc-demo` should capture) so the review skills have specific targets.
- Note anything the implementer must not change (shared files owned by
  another task, public APIs).
- If the `technical-writing` or `unslop` skills are available, use them on
  each spec to make it more readable.
- Apply the length limits to each spec. A spec that cannot fit is often a
  sign the task is too big: offer to split it before raising the limit.

### 5. Choose the destination and publish

Use `destination.type`. If unset, ask, offering `repo` and only those
external destinations whose connector is connected in this session
(Confluence, Jira, GitHub Issues, Google Docs, Notion, or other). Then ask for
any unset settings of the chosen destination.

All of a feature's specs go in one place, with an index table (ID, title,
type, depends on, link) of every task, so the user can hand that one location
to `pdlc-develop`:

- **repo**: one folder for the feature, `<destination.repo.dir>/<feature-slug>/`,
  with one Markdown file per task named by `destination.repo.filename`, and
  an `index.md` with the index table and the dependency graph.
- **confluence**: one parent page for the feature under the configured
  parent, holding the index table, with one child page per task (or every
  task on that one page, per `destination.confluence.layout`).
- **jira**: one epic for the feature (the configured one, or a new epic if
  `create_epic` is `true`) with the index table in its description, and one
  issue per task under it in the configured project and issue type. Put each
  spec where `spec_in` says (description, attachment, or a link to a
  Confluence page). Add "blocks" / "is blocked by" links for dependencies
  when `link_dependencies` is `true`.
- **github-issues**: one tracking issue for the feature with the index table,
  and one issue per task in the configured repo with the configured labels,
  linked from the table.
- **google-docs** / **notion** / **other**: one folder or parent page for the
  feature with an index doc holding the table, and one doc or page per task
  in it.

For a destination outside the repo:

- **Location:** if the user gave a parent path (a Confluence parent page or
  folder, a Jira project or epic, a Drive folder, a Notion parent), in the
  request or in the settings, create the items there. Otherwise ask, and check
  it exists.
- **Privacy:** use `destination.private`. If it is unset, ask whether the
  specs should be private (visible only to the user) or shared like other
  items in that location. If the user wants them private, take the steps the
  destination needs to keep every spec and the index private: a Confluence
  page restriction on the parent page and each child page, unshared Google
  Docs, private Notion pages. A Jira or GitHub issue usually cannot be made
  private to one person, so say so and offer a destination that can. Check it
  took effect after creating, and say if it could not.

Creating pages or issues outside the repo is a write others can see: show the
destination, who will be able to see the items, and the number of items to
create, and get the user's yes first.
Updating items this skill already created for the same feature also gets a
yes. After publishing, read back each item (or a sample when there are many)
and record its path, URL, or key.

### 6. Report

- Number of tasks and waves, with the table.
- Where the specs are, and any spec over its word or page limit.
- Requirements no task covers, and open questions carried into HITL tasks.
- Settings saved to `.agents/skills/pdlc-implementation-specs/config.yaml` this run.
- Next step: `pdlc-develop`, passing the architecture spec and the specs'
  one location (folder, parent page, epic, or tracking issue).

## Principles

- The dependency graph is a contract with `pdlc-develop`: get it right and
  confirmed before writing specs.
- A spec a subagent has to ask about is not finished.
- Link to the architecture spec; don't repeat or paraphrase it.
- Settings come from the repo's YAML or from the user, never from a guess.
