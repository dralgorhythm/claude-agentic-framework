# Claude Agentic Framework

Drop-in framework for Claude Code: quality gates, safety hooks, permission rules and a small set of skills.

@AGENTS.md

## Quick Reference

```bash
# Add your project's key commands here
# npm run build | pytest | cargo test | go test ./...
```

Opinions live in `.claude/rules/house.md`, technology choices in `tech-strategy.md`, security in `security.md`. All three load every session.

## Artifacts

Planning docs go in `./artifacts/`. Sizes and when to skip them: the `planning-artifacts` skill.

| Type | Pattern |
|------|---------|
| Vision | `pr_faq_[feature].md` |
| Requirements | `prd_[feature].md` |
| Architecture | `adr_[topic].md` |
| System Design | `system_design_[component].md` |
| Design | `design_spec_[component].md` |
| Roadmap | `roadmap_[project].md` |
| Plan | `plan_[task].md` |
| Security Audit | `security_audit_[date].md` |
| Post-Mortem | `postmortem_[incident-id].md` |

## Corrections

When the user corrects a standing rule or skill ("no, we don't do X here"), append one line to `scratchpad/corrections.log`: `YYYY-MM-DD | <correction> | <rules/<file> | skill:<name> | none-yet>`. Not for ordinary task instructions. `/land-the-plane` promotes the entries.

## Commands

| Command | Use |
|---------|-----|
| `/land-the-plane` | Gates, commit, push, verified handoff |
| `/tailor` | Detect the stack, propose golden paths, review steering and prunes |

For planning, parallel work, review and research, use the built-ins: `/plan`, `/batch`, `/code-review`, `/security-review`, `/simplify`, `/deep-research`.

## MCP Tools

| Tool | Use For |
|------|---------|
| Chrome DevTools | Browser testing, performance profiling |
| Context7 | Library documentation lookup |
| Filesystem | File system operations beyond workspace |
