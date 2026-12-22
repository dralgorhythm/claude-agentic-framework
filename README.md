# Claude Agentic Framework

A drop-in template for Claude Code projects. Adds quality gates that block bad commits, safety hooks and permission rules, tuned worker agents, and a small set of skills that each had to beat plain Claude or encode a house rule. One install command.

## Two ways to adopt

### (a) Raw drop-in — recommended, full-featured

Clone or copy the repo's files directly into your project. This is the only path that gives you everything: skills, agents, hooks, `.claude/settings.json` permission rules (including the `permissions.deny` secret-file guards), and `.claude/rules/` (tech strategy, security standards, core directives).

```bash
git clone https://github.com/dralgorhythm/claude-agentic-framework.git
cd your-project
../claude-agentic-framework/scripts/init-framework.sh .
```

To pin to a known-good release: `git checkout vX.Y.Z` before running the script.

(Clone-then-run, deliberately — this framework's own permission rules deny pipe-to-shell installs, and its docs tell you to review scripts before executing them. Practice what we ship.)

The script will:
- Copy `.claude/` (skills, rules, hooks, agents, templates)
- Copy `.mcp.json` (MCP server configuration)
- Copy `CLAUDE.md` and `AGENTS.md` (project instructions)
- Create an `artifacts/` directory for planning documents
- Set up `.gitignore` entries

The script prompts before overwriting any existing files. To pull in framework updates, cd into your clone, git pull, then re-run the script. The framework is zero-install — no dependencies to fetch. New versions are announced on the GitHub Releases page.

**After install:**

1. **Edit `CLAUDE.md`** — Add your build/test commands and project context
2. **Read `.claude/rules/house.md`** — It is opinionated on purpose. Delete the lines you disagree with
3. **Edit `.claude/rules/tech-strategy.md`** — Configure your tech stack (this is required — the framework enforces whatever you put here)
4. Start Claude Code and try: `/tailor detect`

### (b) Plugin install — skills, agents, and hooks only

Install directly inside a Claude Code session, no cloning required:

```
/plugin marketplace add dralgorhythm/claude-agentic-framework
/plugin install agentic-framework@agentic-framework
```

This gets you the skills, the four worker agents, and the guardrail hooks, wired up automatically. It does **not** replace cloning the repo — it's a lighter-weight path with real gaps:

- **Skills are namespaced.** Invoke them as `/agentic-framework:tailor` and so on, not the bare `/tailor` names used in the raw drop-in.
- **No `.claude/settings.json` permission rules ship with the plugin.** The `permissions.deny` guards for secrets, `.env*`, and other sensitive paths are repo-level configuration — a plugin install will not add them to your project. You get the hooks that warn/guard, but not the deny-layer enforcement described above.
- **No `.claude/rules/` ship with the plugin.** `house.md`, `tech-strategy.md` and `security.md` are repo-level files, not plugin content — they won't appear in your project via plugin install.
- **Plugin agents ignore `permissionMode` frontmatter.** Any per-agent permission mode set in an agent's frontmatter is not honored when the agent is loaded as a plugin agent.

If you need the full guardrail set (deny rules, rules directory, settings.json), use the raw drop-in instead — the plugin path trades completeness for a faster, in-session install.

Plugin content updates at each tagged release — run `/plugin update` to pull the latest; after updating, check `MIGRATION.md` for breaking changes.

For maintainers: validate packaging with `claude plugin validate --strict .` (marketplace) and `claude plugin validate .claude-plugin/plugin.json` (plugin — reports one expected warning that the repo-level `CLAUDE.md` is not loaded as plugin context; that is by design, per the caveats above).

This repo currently ships with no `LICENSE` file; nothing here should be read as a license grant.

### Works beyond Claude Code

`.claude/skills/` isn't a Claude-only format anymore. Agent Skills is an open standard now supported by 40+ Agent Skills clients (see [agentskills.io](https://agentskills.io)) — the GitHub Copilot agent family (cloud agent, code review, CLI, VS Code/JetBrains agent mode) and standalone VS Code all discover and read skills from `.claude/skills/` in place, no conversion step required. That means the catalog travels with the repo regardless of which client opens it. Claude Code-specific frontmatter (`model`, `argument-hint`, `disable-model-invocation`, and similar) sits outside the shared spec; non-Claude readers ignore fields they don't recognize rather than failing on them, so the same files degrade gracefully across tools.

## Why This Shape

Three findings anchor the design, dated because the evidence base moves:

- **Speed and stability correlate — they don't trade off.** Forsgren, Humble & Kim's *Accelerate* (2018) found this, and DORA's 2025 State of DevOps Report replicated it: teams that ship fast are also the teams whose systems stay stable. Under that model, quality gates (tests, linting, type checks, review) are throughput enablers, not a tax on speed — which is why this framework treats them as non-negotiable rather than optional.
- **AI amplifies whatever engineering discipline already exists.** DORA's 2025 report found AI adoption alone doesn't predict outcomes; it magnifies the discipline — or its absence — that was already there. This framework's rules, skills, and quality gates exist to give that amplification something good to amplify.
- **The anti-pattern this framework designs against**: big-batch, under-reviewed AI changesets. It's the mechanism DORA, GitClear, and the emerging agent-generated-PR research all converge on independently — large, unreviewed diffs are where speed and stability actually start trading off. The commit gate, one-owner-per-file workers and independently mergeable PRs exist to keep AI-authored changes out of that failure mode.

## What You Get

### Commands

| Command | Use |
|---------|-----|
| `/land-the-plane` | Gates, commit, push, verified handoff |
| `/tailor` | Detect the stack, propose golden paths, review steering and prunes |

For the rest, Claude Code now has its own, and this framework stays out of the way:

| For | Use |
|---|---|
| Planning before code | `/plan` |
| Splitting a large change across parallel workers | `/batch` |
| Finding bugs in a diff, branch or PR | `/code-review` |
| Security review of a branch | `/security-review` |
| Duplication, simplification, efficiency | `/simplify` |
| Seeing the change work in the running app | `/verify` |
| Multi-source research with citations | `/deep-research` |

v5 shipped eleven more commands and skills. Tested against plain Claude, none earned its place, so v6 removed them: [evidence](artifacts/evals_v6_retirement.md), [what to use instead](MIGRATION.md#migrating-to-v6).

### Workers

Four agent types tuned for cost and capability:

| Worker | Use |
|--------|-----|
| `worker-explorer` | Fast codebase search, web research, dependency mapping |
| `worker-builder` | Implementation, testing, refactoring |
| `worker-reviewer` | Code review, security analysis |
| `worker-architect` | Complex design decisions, ADRs |

Model tiers are pinned in each agent's frontmatter (`.claude/agents/`) — that is the single source of truth.

### Skills

8 library skills across 5 categories — discovered natively from each skill's description, no hook or registry required:

**Architecture** · **Core Engineering** · **Operations** · **Product** · **Security**

A deliberately lean catalog: high-value, single-responsibility skills that don't duplicate what the model already knows, such as `designing-systems`, `testing` and `threat-modeling`. Generic-knowledge skills (API textbook patterns, OWASP lists, WCAG tables) were retired in the 2026-07 rationalization after base-model evals showed current models produce that content unaided — evidence in [artifacts/evals_catalog_rationalization.md](artifacts/evals_catalog_rationalization.md). See [docs/skills.md](docs/skills.md) for the full list.

Catalog size is a defended design decision, not an oversight. Every skill's name and description loads into every session's context regardless of relevance, and the skill-listing context budget is shared across *everything* an adopter has installed — this framework's skills plus their own. Growing the catalog without discipline degrades discovery for every skill sharing that budget, including ones this repo didn't add. New skill proposals go through CONTRIBUTING.md's eval-first bar, not "this seems useful."

Run `/doctor` to check for dropped or truncated descriptions and `/context` to see what your own setup loads.

### Safety Hooks

Pre-configured hooks that run automatically:

- **Secret detection** — blocks commits containing API keys, tokens, private keys
- **Protected files** — prevents accidental modification of `.env`, `.mcp.json`
- **Commit gate** — runs your project's tests, linter and type checks before `git commit`, and refuses the commit if one fails
- **Push blocking** — stops direct pushes to `main`/`master`
- **Dangerous command guard** — warns on `rm -rf`, force push, `terraform destroy`

What ships enabled: format, warn, and guard hooks, all fail-soft (a missing `jq` or unparseable input skips the check rather than blocking). Secret-bearing paths and destructive commands are denied at the permission layer (`permissions.deny`), not just warned about by a hook. See [docs/hooks.md#security-model](docs/hooks.md#security-model) for what hooks can and cannot guarantee.

### MCP Servers

Three servers pre-configured in `.mcp.json`:

| Server | Purpose |
|--------|---------|
| Chrome DevTools | Browser testing, performance profiling |
| Context7 | Up-to-date library documentation |
| Filesystem | File operations beyond workspace |

## Customization

Everything is designed to be extended:

- Add command-style skills → `.claude/skills/your-skill/SKILL.md` (add `disable-model-invocation: true` for side-effecting workflows)
- Add skills → `.claude/skills/category/your-skill/SKILL.md`
- Add rules → `.claude/rules/your-rule.md`
- Add hooks → `.claude/hooks/your-hook.sh`
- Add workers → `.claude/agents/worker-yourtype.md`

Templates for each are in `.claude/templates/`.

See [docs/customization.md](docs/customization.md) for details.

## Docs

- [Getting started](docs/getting-started.md)
- [Parallel workers](docs/swarm.md)
- [Commands](docs/commands.md)
- [Skills reference](docs/skills.md)
- [MCP servers](docs/mcp-servers.md)
- [Hooks](docs/hooks.md)
- [Handoffs](docs/handoffs.md)
- [Task tracking](CLAUDE.md#task-tracking)
- [Customization](docs/customization.md)
- [Changelog](CHANGELOG.md)
- [Migration guide](MIGRATION.md)
- [Releasing](docs/releasing.md)
