<!--
PR body that pdlc-develop writes. pdlc-qa and pdlc-demo add their own
marker-delimited sections later; leave room for them and do not write inside
their markers.
-->

## <task ID>: <title>

Part of **<feature title>** (`<feature-slug>`).

- Architecture spec: <link>
- Implementation spec: <link>
- Depends on: <task IDs with PR links, or none>
- <stacked only> Stack (merge in this order):
  1. <PR link> <task ID> (mark this PR with "this PR")
  2. <PR link> <task ID>

## What changed

Short summary in plain words, then the main files or modules.

## Acceptance criteria

- [x] AC1: <criterion>, covered by <test or check>
- [ ] AC2: <criterion>, <why not yet, if not met>

## Verification

| Command | Result |
| --- | --- |
| `<command>` | pass / fail |

## Notes for reviewers

Risks, follow-ups, and anything the spec left open.
