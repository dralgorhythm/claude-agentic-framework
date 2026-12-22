# Agent Instructions

For any coding agent working in this repo. Claude Code reads it through the import in `CLAUDE.md`.

## Where Things Live

- `.claude/`: skills, rules, hooks and worker definitions
- `./artifacts/`: durable planning documents, committed
- `./scratchpad/`: working notes, gitignored and disposable
- GitHub Issues (or a committed `ISSUES.md`): the durable record of work. Your own task list is only for work in flight

## Landing the Plane

**A worker in its own worktree** (`isolation: worktree`) commits on its branch, reports the commit SHA, files changed and follow-ups, and stops. It does not push, merge or switch branches.

**Everyone else** finishes by pushing the working branch: `git pull --no-rebase`, `git push`, then confirm `git status` shows it up to date. Work that is not pushed is not done. Never push to `main`; open a PR. Propose follow-ups in the handoff and create issues only when asked.

**The orchestrator** merges each worker branch into the feature branch, runs the gates on the result, pushes, and removes the worktree. When that goes wrong:

1. **A worker stopped without a report.** Read its worktree (`git -C <path> status`, `log`), then resume the same worker. Its context is intact.
2. **The session died before the merge.** `git branch --list 'worktree-agent-*'` finds the branches; `git log <branch> --not <feature-branch>` shows unlanded commits. Merge or discard each deliberately.
3. **`git merge --ff-only` is refused.** Rebase the worker's unpushed branch onto the feature branch, rerun the gates, merge again.
