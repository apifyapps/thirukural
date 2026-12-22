<!--
Implementation spec template, used by the pdlc-implementation-specs skill.
One spec per task. Written for an agent that will build this task alone:
it must not need to ask questions. Fill every section; if one does not apply,
say why in one line.
-->

# <Task ID>: <Task title>

| Field | Value |
| --- | --- |
| Feature | `<feature-slug>` |
| Task ID | `<T01>` |
| Type | AFK / HITL |
| Size | e.g. half-day |
| Depends on | `<T00>`, or none |
| Blocks | `<T02>`, or none |
| Architecture spec | <path or URL>, sections <7.3, 7.4> |
| Status | planned / in progress / in review / done |

## Objective

One or two sentences: what this task delivers and why it matters to the
feature.

## Context

Links to the architecture spec sections this task implements, and to the
decisions in its decision log that bear on it, using heading links. Do not
repeat text from the architecture spec.

## Scope

**In scope**

- 

**Out of scope** (and which task covers it, if any)

- 

## Design details

### Files and modules

| Path / module | Change (new / modify / delete) | Notes |
| --- | --- | --- |

Files this task must **not** change (owned by another task or public):

- 

### Contracts to honour

Heading links to the signatures, schemas, events, endpoints, or file formats
in the architecture spec that this task must honour exactly. Do not repeat
them here.

- 

### Data and migrations (if applicable)

Schema changes, migrations, backfills, and how to roll them back. "None" if
none.

### Configuration and flags (if applicable)

New config keys, environment variables, or feature flags, with their defaults.

## Implementation plan

Ordered steps. Each step small enough to commit on its own.

1. 
2. 

## Acceptance criteria

Each one checkable by a test or a clear manual step.

- [ ] AC1:
- [ ] AC2:

## Test plan

| Level | What to test | Where (file / suite) |
| --- | --- | --- |
| Unit | | |
| Integration | | |
| End to end / manual | | |

## Verification commands

Commands, as they exist in this repo, that must pass before the task is done.

```sh
# e.g.
# npm test -- path/to/area
# npm run lint
```

## QA notes (for pdlc-qa)

Cases `pdlc-qa` should run against the PR, mapped to the acceptance criteria,
including error paths and boundaries.

| Case | Steps | Expected | Covers |
| --- | --- | --- | --- |

## Demo notes (for pdlc-demo)

What `pdlc-demo` should capture: screens, flows, CLI commands, or API calls,
with any fixtures or seed data needed. "No demo" with a reason if the change
has nothing to show.

## Risks and rollback

- Risks specific to this task and how to reduce them.
- How to undo it if it goes wrong after merge.

## HITL gates

For HITL tasks: the decision or review needed, from whom, and at which step
the implementer must stop and ask. "None" for AFK tasks.

## Definition of done

- [ ] Acceptance criteria met
- [ ] Verification commands pass
- [ ] Tests added or updated
- [ ] No changes outside the files listed (or the change is explained)
- [ ] PR description links this spec and the architecture spec

## Open questions

| # | Question | Blocking? |
| --- | --- | --- |
