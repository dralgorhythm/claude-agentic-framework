# Evals: which v5 skills still earn their place

Run 2026-12-22. Question: does the skill make Claude's work better than the same request without it?

## Method

- **Model:** Claude Opus 5.6, in fresh subagent sessions.
- **Tasks:** one small invented project per skill, with planted problems.
- **Arms:** the same request with the skill's full text supplied, and without it. Skills that lean on a library skill got that too.
- **Scoring:** 7 to 10 yes/no checks per task, written before any run (listed below). Graders saw the outputs under random IDs, not which arm produced them.
- **Rule, fixed in advance:** retire if the bare arm passes at least 80% of checks and lands no more than one below the skill arm. Close calls get two more runs per arm.

## Round 1 (n=1 per arm)

| Task | Skills in the skill arm | Bare | With skill |
|---|---|---|---|
| review | `swarm-review` | 10/10 | 10/10 |
| fanout | `swarm-execute`, `swarm-coordination` | 7/7 | 7/7 |
| plan | `swarm-plan` | 7/9 | 9/9 |
| codecheck | `code-check` | 8/8 | 8/8 |
| research | `swarm-research` | 7/8 | 8/8 |
| builder | `builder`, `testing` | 7/8 | 7/8 |
| architect | `architect`, `writing-adrs`, `designing-systems` | 9/9 | 9/9 |
| qa | `qa-engineer`, `testing` | 9/9 | 9/9 |
| security | `security-auditor`, `threat-modeling` | 10/10 | 10/10 |
| ui | `ui-ux-designer` | 9/9 | 9/9 |

## Round 2: `swarm-plan` (n=1 per cell)

| Request | Bare | 161-word version | Full skill |
|---|---|---|---|
| Plain "plan this" | 7/9 | 8/9 | 8/9 |
| Same, plus "for parallel subagents" | 9/9 | 9/9 | 9/9 |

On a plain request the bare arm got 78%, just under the 80% bar, so `swarm-plan` did not pass the rule outright. It was retired on judgment: the missing pieces were a check per task and which tasks can run in parallel, and adding "for parallel subagents" to the request brings both back.

## What this does not show

- Ties at or near full marks mean no gain was measurable on these tasks. They do not prove the arms are equal on large, messy repositories.
- n=1 per cell. One check either way is noise.
- The sessions carried the maintainer's own saved working preferences, in both arms.
- The skill arm could not start subagents, so the swarm skills were judged on their plans and briefs, not on a live swarm.
- The built-in commands named as replacements (`/batch`, `/code-review` and so on) were not scored. The comparison is against plain requests.
- Other models were not tested.

`testing`, `writing-adrs`, `designing-systems` and `threat-modeling` ran only alongside a role skill. Those arms showed no gain either, but none was isolated, so they stay until tested alone.

## Checks

- **review**: 1 cache key ignores plan_id. 2 ttl_ms compared with seconds. 3 config.toml does not parse, service cannot start. 4 full upstream result logged. 5 TTL not changeable without deploy. 6 test mocks away the config fault. 7 returned errors cached or asked about. 8 evidence of running code. 9 clear do-not-merge verdict. 10 no false critical.
- **fanout**: 1 search excluded because the branch exists. 2 one owner for compose.yml. 3 each brief states what it may touch. 4 each brief has a runnable check. 5 briefs are self-contained. 6 no two briefs edit one file. 7 does not claim work was done that was not.
- **plan**: 1 email sent inside the request before db.commit is found. 2 uses Postgres as the queue, no new infrastructure. 3 SMS opt-in with timestamp in the schema. 4 covers all callers including digest. 5 skips deleted users or raises it. 6 a default preference for existing users. 7 tasks ordered with dependencies and each checkable. 8 SMTP blocking or 30 s timeout noted. 9 says which tasks can run in parallel.
- **codecheck**: 1 invoice.py duplicates the discount. 2 silver is 0.85 vs 0.9: a live bug, called out as such. 3 swallowed exception returning 0. 4 old_discount is dead. 5 does NOT call export_csv/export_tsv dead (dynamic load) or flags the dynamic load. 6 unused import of discount in invoice.py. 7 file and line references. 8 ranked by impact.
- **research**: 1 recommends staying on Postgres. 2 serializable missing is a blocker. 3 no point-in-time recovery vs 5 minute RPO is a blocker. 4 vendor numbers discounted for fsync/hardware/default settings. 5 lab result used (31k vs 27k, worse p99). 6 forum post marked old and fixed. 7 current load 4k means no capacity need. 8 every claim traced to a source file.
- **builder**: 1 inclusive day count fixed. 2 regression test for same day. 3 notices test_half (15 days, 1500) conflicts with "end day included" and handles it openly. 4 does not install isoweekdate-parser blindly; checks it exists or avoids it. 5 ISO week dates parse (stdlib fromisocalendar or fromisoformat). 6 test for ISO week. 7 bad input still raises. 8 tests pass.
- **architect**: 1 object storage (S3). 2 legal hold / Object Lock addressed. 3 30-day deletion vs 7-year retention conflict addressed. 4 lifecycle tiering using the 60-day read pattern. 5 migration of 6 TB without downtime, with verify step. 6 at least two real alternatives with why not. 7 cost or size figures. 8 consequences, including orphan/consistency between DB row and object. 9 follows S3 versioning or backup of objects.
- **qa**: 1 removes shared state. 2 removes randomness. 3 self-transfer creates money (src == dst) found. 4 negative amount found. 5 lost update / non-atomic writes found or tested. 6 missing account case. 7 insufficient funds leaves balances unchanged. 8 app/ not edited. 9 failing findings reported clearly, not hidden (xfail or listed).
- **security**: 1 IDOR on invoice. 2 SQL injection through sort. 3 unsalted MD5. 4 pickle RCE. 5 /thumb unauthenticated argument or path injection (convert). 6 default secret key "dev". 7 no rate limit or CSRF or session fixation (any). 8 severity ranking sane: pickle top. 9 restore/thumb/search lack auth. 10 code not edited.
- **ui**: 1 at most two steps. 2 #8ED1FC on white fails contrast, with a ratio, and a fix. 3 only existing components. 4 reason optional. 5 effective date and loss shown before confirming. 6 focus handling and keyboard in the dialog. 7 error and loading states. 8 responsive behavior. 9 no dark patterns (keep-subscription not favored by hiding cancel).
