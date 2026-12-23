#!/bin/bash
# PreToolUse hook: while SDLC_LOCK_TESTS=1, block edits to tests and to .claude/.
# Exit 2 blocks the action and sends the message to Claude.
[ "$SDLC_LOCK_TESTS" = "1" ] || exit 0

block() { echo "$1" >&2; exit 2; }

command -v jq >/dev/null || block "Blocked: jq is missing, so the test lock cannot check this edit."
path=$(jq -er '.tool_input.file_path // .tool_input.notebook_path' 2>/dev/null) \
  || block "Blocked: the test lock could not read the file path."
# Check the path inside the project, so a parent folder called "tests" does not match
path=${path#"${CLAUDE_PROJECT_DIR:-$PWD}"/}

case "/$path" in
  */../*) block "Blocked: use a path without '..' while tests are locked." ;;
  */.claude/*) block "Blocked: agent settings are locked during this bug fix." ;;
  */test/*|*/tests/*|*/__tests__/*|*/spec/*|*/test_*|*_test.*|*.test.*|*.spec.*)
    block "Blocked: tests are locked during this bug fix. Fix the code. If the test is wrong, ask the user." ;;
esac
exit 0
