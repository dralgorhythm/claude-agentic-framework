# Parallel Workers

Claude Code runs the swarm. This framework supplies the workers and the rules for landing their work.

To start one, use `/batch <change>`, or ask in plain words: "split this across parallel subagents". Saying that the plan is for parallel workers is enough to get per-task checks and a parallel order.

## Workers

| Worker | Model | For |
|---|---|---|
| `worker-explorer` | haiku | Codebase search, dependency mapping, quick lookups |
| `worker-builder` | sonnet, own worktree | Implementation, tests, refactoring |
| `worker-reviewer` | sonnet | Review: quality, security or performance |
| `worker-architect` | opus | Design decisions and ADRs |

Models and turn limits are set in each file under `.claude/agents/`, which is the source of truth.

## Rules

- One owner per file. Two workers never edit the same file at once.
- A worker gets a self-contained prompt: what it owns, what it must not touch, and the command that proves it is done.
- `worker-builder` works in its own git worktree, which starts from your current branch (`worktree.baseRef: head`). It commits there and stops. The orchestrator merges, reruns the gates and pushes. See "Landing the Plane" in [AGENTS.md](../AGENTS.md).
- The commit gate runs in the worktree, so install the project's dependencies there first.
- A worker's report is a claim. Check its diff and rerun its check.
- Every unit merges to `main` on its own. No stacked PRs.
- Workers do not start workers.
- There is no worker cap here. Claude Code's own limit is `CLAUDE_CODE_MAX_CONCURRENT_SUBAGENTS`.

---

[← Back to README](../README.md)
