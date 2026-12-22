# Migrating to v3

This guide covers the changes needed to move from the v2.x line to v3.
v3 is a breaking release. More entries will be appended here as further v3 changes land.

## Who is affected

Anyone using the framework's default clone/init flow, and anyone whose workflows or
automation invoked the `bd` CLI or relied on the `.beads/` merge driver configured by
this repo. If you never used Beads-based task tracking, the only change relevant to
you right now is the two-tier task tracking convention described below.

## What breaks

### Beads / `bd` CLI removal

The framework no longer depends on Beads for task tracking. Specifically:

- The init script no longer runs `bd init`.
- The `.gitattributes` merge driver entry for Beads has been removed.
- No command, skill, or rule in this repo shells out to `bd` anymore.

**If you were using `bd`:**

- Your existing `.beads/` data is unaffected and stays in your repo — nothing deletes
  or migrates it.
- The `bd` CLI still works standalone; it is an independent tool and this removal does
  not uninstall it or break it.
- The framework simply no longer wires it in automatically. If you want to keep using
  Beads, re-add it yourself as an optional extra:
  - Keep (or restore) your `.beads/` directory and `bd` binary/install step.
  - Re-add a merge driver entry to `.gitattributes` if you need conflict-safe merges
    on the Beads data file.
  - Call `bd init` / `bd sync` from your own init script or CI step.

## How to adopt the two-tier task tracking convention

v3 replaces the built-in Beads workflow with a two-tier convention:

1. **Ephemeral / in-session work** — track short-lived, single-session tasks with
   Claude Code's native task list. Use it for anything that doesn't need to survive
   past the current session or be visible to other collaborators.
2. **Durable / cross-session work** — track anything that needs to persist, be
   assigned, or be visible outside the session as a GitHub Issue in your project's
   repo. Use standard GitHub Issues workflows (labels, milestones, assignees) instead
   of a bespoke tracker.

No migration script is provided for existing `.beads/` data — export or reference it
manually when opening corresponding GitHub Issues, if desired.

## Skill discovery

v3 removes the skill-activation hook — the TypeScript hook script, its `node_modules`
toolchain, and `.claude/skills/skill-rules.json` are all gone. Skills are now
discovered **natively**: Claude Code loads every skill's name and description from its
`SKILL.md` frontmatter at startup and reads the full body automatically when the
description matches what you're doing. There's nothing to install and nothing to
register.

**If you relied on the hook's keyword matching:**

- Any custom entries you had in `skill-rules.json` no longer do anything — activation
  now depends entirely on the quality of each skill's `description` field. Make sure
  your custom skills describe, in the third person, what they do and when to use them,
  with trigger phrases up front.
- If you need deterministic, keyword-based activation instead of native model-driven
  discovery, a dependency-free opt-in example hook is documented in
  [docs/examples/skill-activation-hook.sh](docs/examples/skill-activation-hook.sh). It
  is disabled by default and not required for skills to work.

## Skill catalog

v3 cuts the skill catalog from 67 skills down to 14. The following categories of
skills were removed in full:

- **Languages & Frameworks** — `typescript`, `python`, `go`, `rust`, `swift`,
  `kotlin`, `bash`, `terraform`, `react-patterns`, `biome`, `hono`,
  `tailwind-css`, `framer-motion`, `radix-ui`, `vite`, `expo-router`,
  `expo-sdk`, `react-native-patterns`, `nativewind`, `reanimated`
- Everything else that duplicated general engineering knowledge rather than
  encoding a project-specific or otherwise non-obvious workflow — e.g.
  `domain-driven-design`, `cloud-native-patterns`, `capacity-planning`,
  `defense-in-depth`, `implementing-code`, `refactoring-code`,
  `optimizing-code`, `dependency-management`, `data-management`,
  `data-to-ui`, `decomposing-tasks`, `requirements-analysis`, `documentation`,
  `estimating-work`, `brainstorming`, `agile-methodology`,
  `context-management`, `reaching-consensus`, `security-review`,
  `compliance`, `identity-access`, `infrastructure`, `incident-management`,
  `deploy-railway`, `deploy-aws-ecs`, `deploy-cloudflare`,
  `chaos-engineering`, `design-systems`, `visual-assets`,
  `component-recipes`, `demo-design-tokens`

The kept 14 — `designing-systems`, `designing-apis`, `writing-adrs`,
`debugging`, `testing`, `accessibility`, `interface-design`,
`swarm-coordination`, `observability`, `writing-pr-faqs`, `writing-prds`,
`execution-roadmaps`, `application-security`, `threat-modeling` — were
reorganized under `architecture/`, `core-engineering/`, `design/`,
`operations/`, `product/`, and `security/`. See
[docs/skills.md](docs/skills.md) for the current catalog.

**Why:** every skill's `name` and `description` is loaded into context on
every session (~100 tokens each), and Claude Code caps the total listing at a
small budget of the context window. At 67 skills that budget was tight enough
that descriptions could be silently dropped or truncated, breaking discovery.
Most of the removed skills also just restated things the model already knows
from training — generic language and framework guidance goes stale and adds
no value as a skill; use Context7 or the official docs instead for
version-specific detail. Keeping only single-responsibility,
non-training-duplicating skills gets the catalog small enough that nothing
is ever dropped from the listing budget.

**If you relied on a removed skill:**

- Nothing is destroyed — deleted skills remain fully recoverable from git
  history. Restore any individual skill with:

  ```bash
  git checkout v2.0.2 -- .claude/skills/<category>/<skill-name>
  ```

  For example, to restore the old `terraform` skill:

  ```bash
  git checkout v2.0.2 -- .claude/skills/languages/terraform
  ```

- After restoring one or more skills, run `/doctor` to confirm none of your
  skill descriptions are being dropped or truncated from the listing budget —
  re-adding enough skills can push you back over it. `/context` shows how
  much of the context window the skill listing currently consumes.

## Commands → skills

v3 migrates every file under `.claude/commands/` to `.claude/skills/<name>/SKILL.md`.
The directory `.claude/commands/` no longer exists in the framework.

**What's unchanged:**

- Slash names are identical — `/architect`, `/builder`, `/qa-engineer`,
  `/security-auditor`, `/ui-ux-designer`, `/code-check`, `/swarm-plan`,
  `/swarm-execute`, `/swarm-review`, and `/swarm-research` all still work
  exactly as before.
- If you added your own custom files under `.claude/commands/`, they continue
  to work — this is legacy-supported. The recommended home for new and
  migrated commands is `.claude/skills/`, and you should move your custom
  commands there when convenient.

**What's new:**

- All ten workflow skills — `architect`, `builder`, `qa-engineer`,
  `security-auditor`, `ui-ux-designer`, `code-check`, `swarm-plan`,
  `swarm-execute`, `swarm-review`, and `swarm-research` — now carry
  `disable-model-invocation: true` in their frontmatter. This restricts them
  to explicit user invocation via `/name`; Claude will not trigger them on
  its own.
- The four previously-advisory role skills (`architect`, `qa-engineer`,
  `security-auditor`, `ui-ux-designer`) were rewritten as thin role entry
  points: role framing plus role-unique content, delegating methodology to
  the always-on library skills (`designing-systems`, `application-security`,
  `accessibility`, `interface-design`, and similar). This is a
  single-responsibility split — the library skills carry the reusable
  knowledge and auto-trigger on relevant work, while the role skills are
  user-invoked workflows layered on top. Gating them removes their
  now-overlapping descriptions from the always-loaded catalog listing, since
  the underlying knowledge is already discoverable through the library
  skills they delegate to.

**Action required:** the `disable-model-invocation` gating semantics require
Claude Code >= 2.1.x (this release was authored and validated against 2.1.181). After upgrading, run `/doctor` and confirm the
ten gated skills do not auto-fire — if your Claude Code version predates
support for this field, the field is ignored and those skills may still be
model-invocable, so update before relying on the gate.

## Permissions

v3 denies reads of `.env*`, secrets, and keys at the permission layer (`permissions.deny` in `.claude/settings.json`). Previously this was only a claim in the README backed by a warn-only hook; it is now actually enforced and cannot be overridden by an allow rule from any scope. The glob deliberately catches every `.env.*` variant (`.env.staging`, `.env.test`, ...) — including `.env.example`, since deny rules cannot carve out exceptions (an allow rule never overrides a deny). If Claude needs example-file contents, have it copy or `cat` the file via Bash, or remove the `Read(**/.env.*)` line in your fork as a deliberate choice.

If your workflow legitimately needs to read a path that's now denied, don't work around it ad hoc — fork the deny rule deliberately: remove or narrow the specific `permissions.deny` line in your own `.claude/settings.json` (or `settings.local.json` for a machine-local exception), understanding that doing so re-opens the exposure the rule existed to close.

## Plugin distribution

v3 adds an optional second install path: the repo can now be installed as a Claude Code plugin (`/plugin marketplace add dralgorhythm/claude-agentic-framework` then `/plugin install agentic-framework@agentic-framework`). This is purely additive — nothing about the existing raw drop-in (clone/init-script) path changes or breaks.

The plugin path is intentionally narrower: it ships skills, agents, and hooks only. It does not include `.claude/settings.json` permission rules (notably the `permissions.deny` secret-file guards) or `.claude/rules/`, and plugin agents ignore `permissionMode` frontmatter. If you want the full guardrail set, keep using the raw drop-in — see [README.md — Two ways to adopt](README.md#two-ways-to-adopt) for the complete comparison.

## v3.0.x → next release

Two behavior changes adopters can feel land in this release. Neither requires
code changes on your part, but both change what fires automatically.

### The four role skills no longer auto-invoke

`architect`, `qa-engineer`, `security-auditor`, and `ui-ux-designer` now carry
`disable-model-invocation: true`, joining the six workflow skills that were
already gated in v3.0.0. All ten workflow skills are gated as of this release
(version set at release time via scripts/release.sh).

**What this means for you:**

- Claude will no longer reach for these four role skills on its own mid-task.
  Invoke them explicitly: `/architect`, `/qa-engineer`, `/security-auditor`,
  `/ui-ux-designer`.
- This does **not** remove the underlying knowledge from auto-discovery. Each
  role skill was rewritten as a thin entry point that delegates its
  methodology to an always-on library skill — `designing-systems`,
  `application-security`, `accessibility`, `interface-design`, and similar.
  Those library skills remain ungated and continue to auto-trigger when the
  task matches, so architecture, security, and accessibility guidance still
  surfaces without you typing a slash command; only the role-specific
  workflow wrapper (PR-FAQ/ADR framing, audit checklists, handoff protocol)
  now requires explicit invocation.
- If you have automation or documentation that assumed these four would
  fire without an explicit `/name`, update it to invoke them directly.

### `worker-researcher` removed

The `worker-researcher` agent is gone. Its two use cases split across the
two agents that already existed alongside it:

| If you used `worker-researcher` for... | Use instead |
|---|---|
| Quick web lookups, API doc checks | `worker-explorer` |
| Deep, multi-source investigation | `worker-research` |

`worker-explorer`'s description was extended to name the quick-lookup case
explicitly (its existing WebFetch/WebSearch tool access already covered it).
Nothing else about `worker-explorer` or `worker-research` changed as part of
this removal. If your prompts or automation reference `worker-researcher` by
name, update them to one of the two agents above based on the depth of
investigation needed.

## What's next

Additional v3 changes will land in subsequent updates. Entries documenting
those changes, and any further migration steps they require, will be
appended below.

## v3.1.x → next release

### Six library skills retired, three consolidated (catalog 24 → 16)

Base-model evals ([artifacts/evals_catalog_rationalization.md](artifacts/evals_catalog_rationalization.md),
32/32 baseline assertion coverage at both haiku and sonnet tiers) confirmed six library skills restated
knowledge current models produce unaided. Where each one's guidance lives now:

| Removed skill | Where the guidance lives now |
|---|---|
| `designing-apis` | The model's own API-design competence (eval-verified); dropped from `worker-architect`'s preload |
| `application-security` | `.claude/rules/security.md` (always loaded) + `security-auditor`'s Grep data-flow tracing |
| `observability` | Model competence; the OTel golden path stays in `.claude/rules/tech-strategy.md` |
| `interface-design` | `ui-ux-designer` role skill — its design-framework template moved to that skill's `resources/` |
| `accessibility` | Inline "Accessibility Gate" sections in `qa-engineer` and `ui-ux-designer` |
| `debugging` | `.claude/rules/debugging-protocol.md` (always loaded, unchanged) |

`writing-pr-faqs`, `writing-prds`, and `execution-roadmaps` merged into a single `planning-artifacts`
skill carrying all three templates byte-identical — update any references to the old names.
`designing-systems`, `testing`, and `threat-modeling` were trimmed to their workflows (names, templates,
and triggers unchanged). If your own agents preloaded `designing-apis` or `application-security` via
`skills:` frontmatter, drop those entries — CI's `preload-ungated` check fails on unknown names.

## v4.0.x → next release

### Session start now surfaces hook-degradation and post-compaction re-orientation context

**Who is affected:** anyone whose environment is missing `jq`, and anyone whose session resumes or continues after a context-compaction event. Everyone else sees no change.

**What breaks:** nothing — both are new, additive `SessionStart` output, not a behavior change to any tool call.

**Action required:** none. A `[HOOK DEGRADATION]` block means `jq` isn't on `PATH` in that environment; install it to restore full hook coverage (`permissions.deny` enforcement is unaffected either way — it never depended on hooks or `jq`). A `[POST-COMPACTION RE-ORIENTATION]` block on `compact`/`resume` session starts is a reminder, not an error: check the native task list and any active plan artifact before continuing, and re-read files before editing them — per the Stale Context Check in `.claude/rules/debugging-protocol.md`.

### New `ask`-tier prompts: config-file edits and Bash secret-shaped writes

**Who is affected:** anyone (or any automation) that directly edits `.claude/settings.json`, any file under `.claude/rules/`, or the root `CLAUDE.md`; and anyone running a Bash command that redirects or heredocs secret-shaped content into a file (an AWS-key-shaped string, a JWT, a private-key block, etc.).

**What breaks:** nothing breaks outright — both cases now pause for an explicit confirmation (`ask`, not `deny`) instead of proceeding silently. Fully automated/unattended pipelines that do either will need to handle the prompt.

**Action required:** confirm the prompt to proceed as before. The config-file gate closes a mechanical-backing gap in `/tailor`'s "proposes only, never silently writes" contract (`.claude/skills/tailor/SKILL.md`); the Bash scan closes a blind spot where a heredoc'd `.env` write bypassed the existing Write/Edit secret detection entirely. Neither is a complete guarantee — see `docs/hooks.md`'s Secret Detection section for the standing limitation and the Trivy CI backstop.
### `stop-validator.sh` gains a correction-capture reminder
Session end now checks `scratchpad/corrections.log` (written when a user correction contradicts
standing rules/skills, per `core-directives.md`'s new Correction Capture convention). If the log is
non-empty, `stop-validator.sh` prints a one-line reminder naming the pending count and pointing at
`land-the-plane`'s new retro step — promote each entry to a rule/skill/hook/CI change, or file an
issue, before ending the session. The hook only reads the log; it never blocks the session or edits
the file itself.
**Action required:** none. The log only exists if you (or an agent) are already following the
Correction Capture convention; adopters who aren't will never see this reminder, and an absent or
empty log stays exactly as silent as before.

<!-- Future v3 migration notes appended here. -->

### Commits are newly blocking when a quality gate is detected

**Who is affected:** any project with a detectable stack — a `package.json` with a `test`/`lint`/`typecheck`/`biome` script, a `pyproject.toml` with `pytest`/`ruff`/`mypy`, a `go.mod`, or a `Cargo.toml`. Projects with none of these see no behavior change.

**What breaks:** `pre-commit-verification.sh` used to only print advisory text before a `git commit` — it never ran anything itself, and trusted a stamp the agent was instructed to write by hand after manually verifying (self-attestation). It now runs the project's detected quality gates itself (detection: `.claude/hooks/gate-lib.sh`) and blocks the commit if one fails:

- A failing gate denies the commit, naming the gate and its log (`.claude/hooks/.state/gate-<label>.log`), plus a reminder never to delete or weaken a test to force a pass.
- A passing run writes a hook-authored evidence stamp (`.claude/hooks/.state/commit-verified`) so an immediately-following commit doesn't always re-run the same gates — but the stamp is trusted only when BOTH ≤5 minutes old AND content-bound (its recorded tree-hash matches the current `git write-tree` output), so staging any change invalidates it even seconds after a fresh stamp.
- A gate that runs longer than its timeout produces an `ask` (an honest "exceeded budget, run manually" reason), never a silent kill or an indefinite hang, and writes no stamp.
- The hook's own registration in `.claude/settings.json` is raised from 5s to 300s to fit real gate runs; each individual gate still defaults to a 120s budget.

**Action required:**

- If a gate legitimately takes longer than the 120s default, set `CLAUDE_GATE_TIMEOUT_SECS` (seconds) in your environment before committing.
- To skip gate enforcement for one commit (e.g. mid-refactor, or a known-slow environment), set `CLAUDE_SKIP_GATE_HOOK=1`. The skip is always disclosed in the hook's own output, never silent.
- If you don't want this hook running gates at all, remove its entry from `.claude/settings.json`'s `hooks.PreToolUse` (`Bash` matcher) — see `docs/hooks.md`'s "How to disable a hook."
- If `jq` is unavailable in your environment, this hook's behavior is unchanged from before this release (silent no-op; no gates run, no advisory shown).

### A `TaskCompleted` quality gate is now registered by default

**Who is affected:** anyone using the framework's default `.claude/settings.json` — the `TaskCompleted` hook is a new entry, not something you had to opt into. Same detectable-stack scope as the commit gate above: a `package.json` with a `test`/`lint`/`typecheck`/`biome` script, a `pyproject.toml` with `pytest`/`ruff`/`mypy`, a `go.mod`, or a `Cargo.toml`. Projects with none of these see no behavior change.

**What breaks:** `.claude/hooks/task-quality-gate.sh` — previously documented in `docs/hooks.md` as an opt-in recipe you had to wire in yourself — now ships registered under `hooks.TaskCompleted` in `.claude/settings.json`. When a task completes, it runs the same detected gates the commit hook runs (`.claude/hooks/gate-lib.sh`) and:

- A failing gate blocks the task completion (exit code 2), naming the gate and its log (`.claude/hooks/.state/taskgate-<label>.log`), plus the same reminder never to delete or weaken a test to force a pass.
- A gate that exceeds its budget (`${CLAUDE_GATE_TIMEOUT_SECS:-90}` seconds, default lower than the commit gate's 120s since this hook's own registration is 120s total vs. 300s) does **not** block — it allows the completion and prints an honest stderr note that nothing was verified either way.
- No detectable stack, or `jq` unavailable, means silent allow — identical to having no hook registered at all.

This is a deliberate doctrine change, not an oversight — see `artifacts/adr_default_quality_gate.md` for the full reasoning (the audit's flagship finding: the framework's only true completion-time gate shipped disabled, and opt-in guardrails demonstrably don't get adopted).

**Action required:**

- If a gate legitimately takes longer than the 90s default, set `CLAUDE_GATE_TIMEOUT_SECS` (seconds) in your environment.
- To skip gate enforcement for one task completion, set `CLAUDE_SKIP_GATE_HOOK=1` — the same escape hatch the commit gate honors (one variable disables both).
- If you don't want this hook running at all, remove the `TaskCompleted` entry from `.claude/settings.json`'s `hooks` block — see `docs/hooks.md`'s "How to disable a hook."

### Dependency-audit step added to CI (repo Trivy scan + stack-pack `ci-gates.yml`)

**Who is affected:** anyone whose repo's CI workflow was built by pasting a stack-pack `ci-gates.yml` snippet (TypeScript/JavaScript, Python, Go, or Rust); at the framework-repo level, anyone who forks this repo and later adds a dependency manifest.

**What breaks:** nothing — purely additive. This repo's own `framework-invariants.yml` Trivy job now scans `secret,vuln` instead of `secret` only (trivially green today: this repo carries no dependency manifests, real for any fork that adds one). Each stack pack's `ci-gates.yml` gains one blocking audit step using that stack's native tool (`pnpm audit --audit-level high`, `uvx pip-audit`, `govulncheck ./...`, `cargo audit`) — see `.claude/rules/security.md`'s Dependency Safety section. Each pack's `golden-path.skill.md` "Gates Wiring" sentence is corrected to name this CI-only step, since it has no local pre-commit equivalent.

**Action required:** if you previously pasted a pack's `ci-gates.yml` block into your own workflow, re-paste it (or add the one new audit step by hand) to pick up the gate — these are exemplars, not live includes, so nothing updates automatically in an already-copied file.

<!-- Future migration notes appended here. -->

## Migrating to v6

v6 removes what Claude Code now does itself. The gates, permission rules, stack packs, `/land-the-plane` and `/tailor` stay.

### Use instead

| Removed | Use |
|---|---|
| `/swarm-plan` | `/plan`. If several agents will build it, say "for parallel subagents": in testing, those words were what brought back the per-task checks and parallel order |
| `/swarm-execute`, `swarm-coordination` | `/batch`, or "split this across parallel subagents". Merge rules live in `AGENTS.md`, worker rules in `docs/swarm.md` |
| `/swarm-review` | `/code-review`, plus `/security-review` for sensitive changes |
| `/code-check` | `/simplify`, or ask for a duplication and dead-code audit |
| `/swarm-research`, `worker-research` | `/deep-research` |
| `/architect` | Ask for the design. `designing-systems` and `writing-adrs` still load by themselves |
| `/builder` | Ask for the change. `worker-builder` is unchanged |
| `/qa-engineer` | Ask for the tests. `testing` still loads by itself |
| `/security-auditor` | `/security-review`. `threat-modeling` still loads by itself |
| `/ui-ux-designer` | Ask for the design |
| Sequential Thinking MCP server | Nothing. The model's own thinking covers it |
| File locks | One owner per file, and a worktree per builder |
| `post-tool-use-tracker.sh` | `git status`, `git diff` |
| Rules `code-quality.md`, `core-directives.md`, `debugging-protocol.md`, `agent-constraints.md` | `house.md`. Delete the lines you disagree with |

### Steps

**Plugin:** update it. Nothing else to do.

**Copied into your project:** commit first, then pick one.

- *You have not customized `.claude/`:* re-run the init script and answer yes to `.claude/`, `.mcp.json` and `AGENTS.md`. Yes **deletes and replaces the whole folder**, including your own additions and `settings.local.json`. Answering no leaves you on the old hooks, whose commit gate does not block before v5.0.1.
- *You have customized it:* copy `hooks/`, `skills/`, `agents/` and `templates/` from this repo's `.claude/` over yours, merge `.claude/rules/`, `.claude/settings.json`, `.mcp.json` and `AGENTS.md` by hand, then delete the retired pieces:

  ```bash
  cd .claude
  rm -rf skills/{architect,builder,qa-engineer,security-auditor,ui-ux-designer} \
    skills/{code-check,swarm-plan,swarm-execute,swarm-review,swarm-research} \
    skills/operations/swarm-coordination agents/worker-research.md \
    rules/{code-quality,core-directives,debugging-protocol,agent-constraints}.md \
    hooks/post-tool-use-tracker.sh hooks/.locks hooks/.file-tracker.log
  ```

  In `settings.json`, remove the `post-tool-use-tracker.sh` hook entry, or every edit reports a missing script.

  Copy `CLAUDE.md`'s `@AGENTS.md` line into yours. Without it Claude Code does not read `AGENTS.md`.

Either way, if you have a `REVIEW.md`, regenerate it: its `rules-hash` now covers `house.md` and `security.md`. Then search your own docs, prompts and CI for the removed names.

To keep a removed skill, copy its folder from the `v5.0.0` tag into your project.
