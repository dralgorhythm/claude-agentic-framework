#!/usr/bin/env bash
# Does a line in .claude/rules/house.md change what Claude picks?
#
# Each case is a choice between two defensible answers. Claude Code's built-in
# `claude plugin eval` runs it with house.md and without, in a clean session.
#   without already picks ours -> Claude does this anyway: delete the line
#   with does not pick ours    -> the line does not work: reword or delete it
#   without no, with yes       -> the line earns its place
#
# Uses your Claude login and costs tokens: 5 cases x 10 runs x 2 arms.
# Usage: scripts/house-eval/run.sh [any `claude plugin eval` option, e.g. --runs 3]
set -eu
cd "$(git rev-parse --show-toplevel)"
P=$(mktemp -d "${TMPDIR:-/tmp}/house-eval.XXXXXX")
trap 'rm -rf "$P"' EXIT
mkdir -p "$P/.claude-plugin" "$P/hooks" scratchpad
cp .claude/rules/house.md "$P/"
cp -r scripts/house-eval/cases "$P/evals"
echo '{"name":"house-style","version":"0.0.0","description":"house.md, loaded at session start"}' > "$P/.claude-plugin/plugin.json"
# shellcheck disable=SC2016  # Claude Code expands the variable, not this script
echo '{"hooks":{"SessionStart":[{"hooks":[{"type":"command","command":"cat \"${CLAUDE_PLUGIN_ROOT}/house.md\""}]}]}}' > "$P/hooks/hooks.json"
claude plugin eval "$P" --trust-plugin --no-publish --threshold 0 --concurrency 4 \
  --output-dir "$PWD/scratchpad/house-eval" "$@"
