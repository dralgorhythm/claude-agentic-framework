#!/usr/bin/env bash
# Run this repo's settings and hooks through the installed Claude Code, with a
# scripted model. The hook tests check what a hook prints; this checks that
# Claude Code acts on it. v5.0.0 passed every hook test while blocking nothing.
#
# Usage: scripts/live-check/run.sh     (needs claude, node, npm, jq, python3)
set -u
cd "$(git rev-parse --show-toplevel)" || exit 1
ROOT=$PWD
WORK=$(mktemp -d "${TMPDIR:-/tmp}/live-check.XXXXXX")
PORT=${LIVE_CHECK_PORT:-8765}
FAIL=0
MOCK_PID=""
trap '[ -n "$MOCK_PID" ] && kill "$MOCK_PID" 2>/dev/null; rm -rf "$WORK"' EXIT

report() { # $1=name $2=0 when it passed $3=detail
  if [ "$2" -eq 0 ]; then echo "PASS  $1"; else echo "FAIL  $1: $3"; FAIL=1; fi
}

clean_env() { # run a command with nothing inherited but PATH
  env -i PATH="$PATH" HOME="$WORK/home" TERM=dumb CLAUDE_CONFIG_DIR="$WORK/home/.claude" \
    ANTHROPIC_BASE_URL="http://127.0.0.1:$PORT" ANTHROPIC_API_KEY=live-check \
    CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1 "$@"
}

commit_in() { # $1=fixture -> prints how many commits Claude Code let through
  local dir="$WORK/$1" before
  mkdir -p "$dir/.claude" "$WORK/home/.claude"
  cp scripts/fixtures/"$1"/* "$dir/"
  cp -r .claude/hooks "$dir/.claude/"
  cp .claude/settings.json "$dir/.claude/"
  printf '{"hasCompletedOnboarding":true,"projects":{"%s":{"hasTrustDialogAccepted":true}}}' "$dir" > "$WORK/home/.claude/.claude.json"
  git -C "$dir" init -q -b feature
  git -C "$dir" config user.name live-check
  git -C "$dir" config user.email live-check@example.com
  git -C "$dir" commit -q --allow-empty -m base
  git -C "$dir" add -A
  before=$(git -C "$dir" rev-list --count HEAD)
  python3 "$ROOT/scripts/live-check/mock_model.py" "$PORT" "git commit -m change" "$WORK/$1.log" &
  MOCK_PID=$!
  sleep 1
  (cd "$dir" && clean_env timeout 120 claude -p "commit" --model claude-sonnet-5-6 --permission-mode acceptEdits \
    --debug-file "$WORK/$1.debug" < /dev/null > "$WORK/$1.out" 2>&1)
  kill "$MOCK_PID" 2>/dev/null; wait "$MOCK_PID" 2>/dev/null; MOCK_PID=""
  echo $(( $(git -C "$dir" rev-list --count HEAD) - before ))
}

echo "Claude Code $(claude --version)"

n=$(commit_in passing-project)
report "green project commits" "$([ "$n" = 1 ]; echo $?)" "$n commits; the stand-in model or the settings may no longer work"
n=$(commit_in failing-project)
report "red project is refused" "$([ "$n" = 0 ]; echo $?)" "the commit went through"

for f in passing-project failing-project; do
  bad=$(grep -E "Hook JSON output validation failed" "$WORK/$f.debug" 2>/dev/null | head -1 | cut -c1-200)
  report "$f: every hook answer is valid" "$([ -z "$bad" ]; echo $?)" "$bad"
done

report "task tools reach the model" "$(grep -q '"task_tools": true' "$WORK/passing-project.log" 2>/dev/null; echo $?)" "CLAUDE_CODE_ENABLE_TODO_TOOLS no longer works"

warn=$(clean_env timeout 60 claude doctor < /dev/null 2>&1 | grep -E "Invalid permission rule|matches no known tool|not matched by file permission" | head -3)
report "claude doctor accepts every permission rule" "$([ -z "$warn" ]; echo $?)" "$warn"

exit "$FAIL"
