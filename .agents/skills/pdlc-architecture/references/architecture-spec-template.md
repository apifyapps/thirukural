<!--
Architecture spec template, used by the pdlc-architecture skill.
Fill every section. If a section does not apply, say why in one line instead
of deleting it. Record anything unresolved under "Open questions".
-->

# <Feature title>: Architecture Spec

| Field | Value |
| --- | --- |
| Feature slug | `<feature-slug>` |
| Status | draft / in review / approved |
| Author(s) | |
| Reviewers | |
| Created | YYYY-MM-DD |
| Last updated | YYYY-MM-DD |
| Template | pdlc-architecture / architecture-spec-template.md |
| Related | PRD, issues, earlier specs, links |

## 1. Summary

Two or three sentences: what is being built, for whom, and the shape of the
solution.

## 2. Context and problem

- What exists today, and what is wrong with it or missing.
- Who is affected and how often.
- Why now.

## 3. Goals and non-goals

**Goals** (each one checkable):

- G1:
- G2:

**Non-goals** (things a reader might expect but which are out of scope):

- NG1:

## 4. Requirements

### 4.1 Functional requirements

| ID | Requirement | Priority (must / should / could) |
| --- | --- | --- |
| FR1 | | |

### 4.2 Non-functional requirements

Give numbers, not adjectives.

| ID | Area | Requirement |
| --- | --- | --- |
| NFR1 | Latency | e.g. p95 < 200 ms for X at Y requests/s |
| NFR2 | Availability | |
| NFR3 | Data volume / growth | |
| NFR4 | Security / compliance | |
| NFR5 | Cost | |

## 5. Constraints and assumptions

- Constraints (stack, platforms, deadlines, teams, budgets, regulations).
- Assumptions, each marked so a reviewer can challenge it.

## 6. Current architecture

What the relevant part of the system looks like today (skip for greenfield,
and say so). Include a diagram if it helps.

```mermaid
flowchart LR
  A[Client] --> B[Service]
```

## 7. Proposed architecture

### 7.1 Overview

The solution in a paragraph and a diagram.

```mermaid
flowchart LR
  A[Client] --> B[New component]
```

### 7.2 Components and responsibilities

| Component | Responsibility | Owner / team | New or changed |
| --- | --- | --- | --- |

### 7.3 Data model

Entities, fields, relationships, ownership, retention. Schema changes and how
existing data is migrated.

### 7.4 Interfaces and contracts

APIs, events, CLI commands, file formats. Exact request/response shapes,
error codes, versioning, idempotency.

### 7.5 Key flows

Sequence diagrams for the main flows, including at least one failure path.

```mermaid
sequenceDiagram
  participant U as User
  participant S as Service
  U->>S: request
  S-->>U: response
```

### 7.6 State and concurrency

Where state lives, who can change it, how races and retries are handled.

## 8. Cross-cutting concerns

| Concern | Approach |
| --- | --- |
| Security and auth | |
| Privacy and data protection | |
| Performance and scalability | |
| Reliability and failure modes | |
| Observability (logs, metrics, traces, alerts) | |
| Configuration and feature flags | |
| Backward compatibility | |
| Accessibility / i18n (if user facing) | |

## 9. Rollout and migration

Phases, feature flags, data migration and backfill, rollback plan, how to know
it is working.

## 10. Testing strategy

Unit, integration, end-to-end, load, and manual checks. What proves each goal
and requirement.

## 11. Alternatives considered

| Option | Pros | Cons | Why not chosen |
| --- | --- | --- | --- |

## 12. Decision log

Decisions made during the interview.

| # | Decision | Options considered | Choice | Reason |
| --- | --- | --- | --- | --- |

## 13. Risks

| Risk | Likelihood | Impact | Mitigation |
| --- | --- | --- | --- |

## 14. Implementation hints

For `pdlc-implementation-specs`: natural work boundaries, things that must
happen first, risky parts worth isolating, parts that can run in parallel,
and anything that needs a human decision during the build.

## 15. Open questions

| # | Question | Owner | Blocking? |
| --- | --- | --- | --- |

## 16. Glossary and references

Terms a new reader would not know, and links.
