---
name: pdlc-qa
description: Use when asked to QA a pull request or branch — e.g. "QA this PR", "pdlc-qa", "test this change and update the PR description". Derives a test plan from the diff, linked issue, and acceptance criteria, actually runs the relevant tests and exercises the changed behaviour, then records honest pass/fail/blocked/not-tested results in the PR body's QA section between pdlc-qa markers. Complements pdlc-pr-reviewer (code judgement) and pdlc-demo (visual evidence).
---

# Auto QA

QA means evidence. This skill turns a PR's diff and stated intent
into a test plan, runs what can be run, exercises the changed behaviour the
way a user or caller would, and writes the results — including the failures
and the things that could not be tested — into the PR description where
reviewers will actually see them.

## Inputs

- PR reference (URL, or number plus repo) or a branch with an open PR. QA
  results go in the PR body, so a PR must exist; if there is none, ask
  whether to create one or just report locally.
- Optional scope hints from the requester (areas of concern, environments,
  "skip the slow suite").

## Process

1. **Understand the change.** Read the PR title/body, the diff, and the
   linked issue with its acceptance criteria. Identify: what behaviour is
   supposed to change, for whom, and what must *not* change. Note the head
   SHA — that is the commit your results apply to, and it goes in the report.
2. **Compare before and after to decide what to QA.** Read the code on the
   PR's base branch to understand the behaviour before the change, and the
   PR diff to understand the behaviour after it. From the two, list what is
   impacted: changed behaviour, callers and features that share the changed
   code, and data or contracts it touches. If the PR comes from an
   implementation spec (linked in the PR body or the issue), read that
   spec's acceptance criteria and QA notes too. Together these decide what
   needs to be QAed.
3. **Derive the test plan before running anything.** List test cases from:
   - Each acceptance criterion → at least one case that would fail if it
     were unmet.
   - The diff's risk areas: error paths, boundary values, auth/permission
     branches, migrations, concurrency, empty/null/oversized inputs,
     backwards compatibility of APIs and stored data.
   - Regression surface: existing behaviour that shares code paths with the
     change.
   Keep the plan proportional: a copy tweak does not need a load test; a
   payment-path change needs more than the happy path.
4. **Set up safely.** Check out the PR head in a worktree or clean tree so
   you test the PR's code, not whatever was lying around. Use dev/test
   configuration and seeded or fixture data only — never production data,
   credentials, or endpoints. Record the environment (OS/runtime versions,
   how the app was run) for the report.
   **Untrusted code:** if the PR comes from a fork, or from an author
   without write access to the repo, running its tests, build scripts, or
   app executes code nobody trusted yet. Run it only in a disposable
   sandbox (container or VM with no secrets, tokens, SSH keys, or cloud
   credentials mounted, and no access to internal networks). If no such
   sandbox is available, stop and ask the requester before running
   anything; until they say yes, limit QA to reading the diff and mark
   execution-based cases as Blocked with that reason.
5. **Run the existing checks, scoped to the change.** The repo's unit/
   integration tests for touched modules, plus linters, type checks, and
   build if the change could affect them. Widen to the full suite when the
   change is cross-cutting or the suite is fast; say which you ran. A
   pre-existing failure is reported as such, with evidence it also fails on
   the base branch if you claim that.
6. **Exercise the changed behaviour directly.** Automated tests passing is
   necessary, not sufficient:
   - CLI/library: run the actual commands/functions with realistic and edge
     inputs; check exit codes, output, and side effects.
   - API: call the endpoints (locally running service or test harness);
     check status codes, response shape, error responses, and auth cases.
   - UI: drive the running app in a browser; walk the changed flow end to
     end, including empty/error/loading states. (Screenshots/video for the
     PR are `pdlc-demo`'s job; here, record what you observed.)
   - Data/migrations: run against a disposable database with representative
     fixture data, including rollback if one exists.
7. **Record each result honestly.** Every planned case ends in exactly one
   of: **Pass**, **Fail** (with repro steps and observed vs expected),
   **Blocked** (with what blocks it), or **Not tested** (with why). Never
   mark a case Pass because the code "looks right", and never quietly drop
   a planned case — move it to Not tested with a reason.
8. **Update the PR body's QA section.** Fetch the current body fresh
   immediately before writing (someone may have edited it while you tested).
   Replace only the region between the markers, preserving everything else
   byte-for-byte:

   ```markdown
   <!-- pdlc-qa:start -->
   ...generated QA section...
   <!-- pdlc-qa:end -->
   ```

   If the markers are absent, append the section (with markers) at the end
   of the body. If they appear more than once, stop and ask rather than
   guessing which region is yours. The update must be idempotent: re-running
   pdlc-qa replaces its own previous section and leaves the rest untouched.
   Use `gh pr view --json body` / `gh pr edit --body-file`, or the GitHub
   connector's PR update, whichever is available and authorised.
9. **Clean up.** Remove fixtures, seeded data, temp files, and any branches
   or processes you created for testing. Leave the working tree as you found
   it (or say what you left and why).
10. **Report back**: verdict (ready / failures found / blocked), counts per
   result, the head SHA tested, and a link to the PR. If the head moved
   during QA, say the results apply to the earlier SHA and offer a re-run.

## Output format

The QA section written into the PR body:

```markdown
<!-- pdlc-qa:start -->
## QA

Tested commit `<full or short SHA>` on <date> · Environment: <how it was
run, e.g. "local dev server, seeded fixtures, Node 22"> · Verdict:
**<Pass / Fail — N failing / Blocked>**

| # | Test | Method | Result | Evidence |
|---|------|--------|--------|----------|
| 1 | <acceptance criterion or case> | <unit test / CLI run / API call / browser flow> | Pass | <command + key output, or observation> |
| 2 | <edge case> | <method> | Fail | Expected <X>, got <Y>. Repro: <steps> |
| 3 | <case> | — | Not tested | <reason, e.g. "needs staging credentials"> |

Existing checks: `<test command>` — <N passed, M failed (pre-existing: …)>;
lint/typecheck/build: <result or "not run — reason">.

Regression checks: <what adjacent behaviour was re-verified>.

Notes: <anything a reviewer should know — flaky test seen, slow path,
follow-up suggested>.
<!-- pdlc-qa:end -->
```

Keep evidence concrete but short: the command and the decisive line of
output, not a full log dump. Link to CI runs or artefacts instead of pasting
them.

## Guardrails

- Honesty over green: a QA section that hides failures or inflates coverage
  is worse than none. Fail/Blocked/Not tested are first-class results.
- Never claim a test ran that did not run, and never extrapolate a Pass from
  a related case. Results bind to the exact head SHA recorded.
- No production data, credentials, or endpoints, ever. If a case can only be
  verified in production, it is Not tested with that reason.
- Never run code from a fork or an outside contributor on a machine that
  holds secrets. Sandbox it, or ask the requester first (see step 4).
- Preserve the PR body outside the markers exactly — including other tools'
  sections (e.g. `pdlc-demo`'s). Fetch fresh before writing; if the body
  changed under you, re-apply your section to the new body rather than
  overwriting.
- Do not fix bugs you find unless the requester asked you to; report them
  with repro steps so the author (or a follow-up task) can. If you do fix,
  re-run the affected cases and update the section.
- Do not merge, approve, or request changes as part of QA. QA reports;
  humans decide. (A failing QA verdict is information, not a veto.)
- Flaky results: re-run once to check, report both outcomes, and label the
  case accordingly — never silently retry until green.
- Cleanup is part of the job: fixtures, seeded rows, temp branches, and
  running processes you created get removed before you finish.
- If tooling/auth blocks updating the PR body, deliver the QA section in
  your reply verbatim and say it was not posted, and why.
