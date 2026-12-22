# Commands

This framework adds two commands. Everything else it used to provide is now built into Claude Code.

## Ours

| Command | Use |
|---------|-----|
| `/land-the-plane` | Gates, commit, push, verified handoff |
| `/tailor` | Detect the stack, propose golden paths, review steering and prunes |

Plugin installs prefix them: `/agentic-framework:land-the-plane`.

## Built in

| For | Use |
|---|---|
| Planning before code | `/plan` |
| Splitting a large change across parallel workers | `/batch` |
| Finding bugs in a diff, branch or PR | `/code-review` |
| Security review of a branch | `/security-review` |
| Duplication, simplification, efficiency | `/simplify` |
| Seeing the change work in the running app | `/verify` |
| Multi-source research with citations | `/deep-research` |

Claude Code's own list is authoritative: type `/` in a session.

## Why so few

v5 shipped eleven more. In a with-and-without comparison none earned its place, so v6 removed them. Method and scores: [evals_v6_retirement.md](../artifacts/evals_v6_retirement.md). What to use instead: [MIGRATION.md](../MIGRATION.md#migrating-to-v6).

## Creating your own

See [customization.md](customization.md#adding-a-command-style-skill).

---

[← Back to README](../README.md)
