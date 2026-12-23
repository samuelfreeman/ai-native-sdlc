#!/bin/bash
# PreToolUse hook: while SDLC_LOCK_TESTS=1, block edits to tests, .claude/ and .git/.
# Exit 2 blocks the action and sends the message to Claude. When unsure, it blocks.
[ "$SDLC_LOCK_TESTS" = "1" ] || exit 0
shopt -s nocasematch   # "Tests" and "tests" are the same folder on many computers

block() { printf '%s\n' "$1" >&2; exit 2; }

command -v jq >/dev/null || block "Blocked: jq is missing, so the test lock cannot check this edit."
path=$(jq -er '.tool_input.file_path // .tool_input.notebook_path' 2>/dev/null) \
  || block "Blocked: the test lock could not read the file path."
root=$(cd -P -- "${CLAUDE_PROJECT_DIR:-$PWD}" 2>/dev/null && pwd) \
  || block "Blocked: the test lock could not find the project folder."

case "/$path/" in */../*) block "Blocked: use a path without '..' while tests are locked." ;; esac
case "$path" in /*) full=$path ;; *) full="$root/$path" ;; esac
[ -L "$full" ] && block "Blocked: this is a link. Edit the real file instead."

# Follow links in the folders above the file, including when some do not exist yet
dir=$(dirname -- "$full"); rest=$(basename -- "$full")
while [ ! -d "$dir" ]; do rest="$(basename -- "$dir")/$rest"; dir=$(dirname -- "$dir"); done
dir=$(cd -P -- "$dir" 2>/dev/null && pwd) || block "Blocked: the test lock could not check this folder."
real="${dir%/}/$rest"

# Look only at the part inside the project, so a parent folder called "tests" does not match
case "/${real#"$root"/}" in
  */.claude/*|*/.git/*) block "Blocked: agent and git settings are locked during this bug fix." ;;
  */test/*|*/tests/*|*/__tests__/*|*/spec/*|*/test_*|*_test.*|*.test.*|*.spec.*)
    block "Blocked: tests are locked during this bug fix. Fix the code. If the test is wrong, ask the user." ;;
esac
exit 0
