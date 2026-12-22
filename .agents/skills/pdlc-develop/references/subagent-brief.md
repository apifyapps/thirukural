<!--
Brief that pdlc-develop gives each subagent. Fill every <placeholder>.
The subagent sees only this brief and the files it reads, so be complete.
-->

You are implementing one task of a larger feature. Other agents are working on
other tasks at the same time; you are not alone in the repo.

**Task:** <task ID>: <title>
**Implementation spec:** <path, or the spec text pasted below if it lives outside the repo>
**Architecture spec:** <path or URL>, sections <list>. Read these sections for context.

**Where to work:** <branch name> <in worktree at path | in the current checkout>
**Started from:** <base branch or dependency branch, and commit>

**You own these files/modules:** <list>
**Do not change:** <files owned by other tasks, public contracts> If you find you must, stop and report why instead.

**Contracts to honour exactly:** <heading links into the architecture spec, as listed in the implementation spec> Read them before you start.

**Rules:**
- Implement only this task, following the spec's implementation plan.
- Add or update tests for every acceptance criterion.
- Commit in small steps. Start each commit message with `<task ID>:`.
- Run these verification commands and make them pass: <commands>
- Do not push, open PRs, merge, or change git remotes. The coordinator does that.
- Do not revert or overwrite changes you did not make.
- <HITL only> Stop at this gate and report the question: <gate>

**Return exactly this report:**
- Branch and worktree path
- Commits (hash and message)
- Files changed
- Acceptance criteria: each one, with the test or check that covers it
- Verification commands run, and their results
- Anything you could not do, and why
- Questions for the user, if any
