#!/usr/bin/env bash
# scripts/hook-tests.d/70-worktree-gate.sh: a commit made in a swarm worker's
# worktree is gated on that worktree. CLAUDE_PROJECT_DIR stays on the main
# checkout there; only the payload's `cwd` follows the worker.

_worktree_fixture() { # $1=main fixture $2=worktree fixture -> prints the main path; worktree is <main>-wt
    local dir
    dir=$(_gate_fixture_repo "$1")
    git -C "$dir" -c user.name=t -c user.email=t@example.com commit -qm base >/dev/null 2>&1
    git -C "$dir" worktree add -q "$dir-wt" -b wt >/dev/null 2>&1
    cp "$2"/* "$dir-wt/" 2>/dev/null
    git -C "$dir-wt" add -A >/dev/null 2>&1
    printf '%s' "$dir"
}

wt_red=$(_worktree_fixture scripts/fixtures/passing-project scripts/fixtures/failing-project)
run_case \
  "worktree gate: red worktree denies even though the main checkout is green" \
  ".claude/hooks/pre-commit-verification.sh" \
  "{\"tool_name\":\"Bash\",\"cwd\":\"$wt_red-wt\",\"tool_input\":{\"command\":\"git commit -m wip\"}}" \
  "CLAUDE_PROJECT_DIR=$wt_red" \
  "deny-json"

wt_green=$(_worktree_fixture scripts/fixtures/failing-project scripts/fixtures/passing-project)
run_case \
  "worktree gate: green worktree passes even though the main checkout is red" \
  ".claude/hooks/pre-commit-verification.sh" \
  "{\"tool_name\":\"Bash\",\"cwd\":\"$wt_green-wt\",\"tool_input\":{\"command\":\"git commit -m wip\"}}" \
  "CLAUDE_PROJECT_DIR=$wt_green" \
  "exit0-silent"

mkdir -p "$wt_green/sub"
run_case \
  "worktree gate: a cwd in a subfolder of the main checkout still gates the project root" \
  ".claude/hooks/pre-commit-verification.sh" \
  "{\"tool_name\":\"Bash\",\"cwd\":\"$wt_green/sub\",\"tool_input\":{\"command\":\"git commit -m wip\"}}" \
  "CLAUDE_PROJECT_DIR=$wt_green" \
  "deny-json"
