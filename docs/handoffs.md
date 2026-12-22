# Handoffs

How work flows between commands and agents.

## Between sessions and workers

Hand over a file, not a chat. Plans, ADRs and specs live in `./artifacts/`; name the exact path in the prompt, PR or issue.

## Worker Completion

Every worker or session MUST follow the "Landing the Plane" protocol in `AGENTS.md`. The critical requirement: work is NOT complete until `git push` succeeds.

## Session Handoffs

Leave context for the next session:

```bash
# Write handoff message
echo '{"message": "Completed API endpoints. Remaining: tests for /users route."}' > .claude/hooks/.state/handoff.json
```

The next session's `session-start-loader.sh` will display this message on startup.

## Task-Based Handoffs

Two-tier task tracking coordinates handoffs between agents:

1. **Durable record**: GitHub Issues (or a committed `ISSUES.md` for repos without a tracker) — the permanent record of what needs doing.
2. **In-flight work**: Claude Code's native task list (`TaskCreate`/`TaskUpdate`/`TaskList`), owned by the orchestrator. Workers receive focused prompts and return results; they do not share mutable state with each other.
3. **Handoffs**: Reference the relevant artifact under `./artifacts/` so the next agent can pick up where the previous one left off — for example:

```
Continue: implement pagination for /users
See artifacts/plan_users_api.md for the remaining task breakdown.
```

The orchestrator tracks dependencies between tasks directly in the native task list; workers take what they are assigned and do not poll shared state.

---

[← Back to README](../README.md)
