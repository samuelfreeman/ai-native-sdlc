#!/bin/bash
# Usage: run-evals.sh [evals-folder] [minimum pass percentage]
# Runs each {"prompt","check","protect"} file on a clean copy of the last commit.
# Protected paths are restored before the check, so the agent cannot edit its own exam.
dir=$(cd "${1:-evals}" 2>/dev/null && pwd) || { echo "Evals folder not found" >&2; exit 1; }
min=${2:-80}
root=$(git rev-parse --show-toplevel) && base=$(git rev-parse HEAD) || exit 1
for tool in jq claude; do command -v "$tool" >/dev/null || { echo "$tool is missing" >&2; exit 1; }; done

run_one() { # file, parent folder; prints the reason on failure
  local f=$1 copy=$2/repo prompt check before p paths=()
  prompt=$(jq -er .prompt "$f") && check=$(jq -er .check "$f") && jq -e '.protect|type=="array"' "$f" >/dev/null \
    || { echo "needs prompt, check and protect"; return 1; }
  before=$(jq -r '.passes_before // false' "$f")
  while IFS= read -r p; do
    [ -n "$p" ] || continue
    case "/$p/" in *//*|*/../*|*/./*) echo "bad protect path: $p"; return 1;; esac
    git -C "$root" cat-file -e "$base:$p" 2>/dev/null || { echo "protect path is not committed: $p"; return 1; }
    paths+=("$p")
  done < <(jq -r '.protect[]' "$f")
  git -C "$root" worktree add -q --detach "$copy" "$base" || { echo "could not make a clean copy"; return 1; }
  if [ "$before" != true ]; then
    if (cd "$copy" && bash -c "$check") </dev/null >/dev/null 2>&1; then echo "check already passes before the agent starts"; return 1; fi
    git -C "$copy" reset -q --hard "$base" && git -C "$copy" clean -qfdx
  fi
  (cd "$copy" && claude -p "$prompt" --allowedTools "Read,Glob,Grep,Edit,Write") </dev/null >"$2/agent.log" 2>&1 \
    || { echo "agent run failed"; tail -n 5 "$2/agent.log"; return 1; }
  for p in "${paths[@]}"; do
    rm -rf "${copy:?}/$p" && git -C "$copy" checkout -q "$base" -- "$p" || { echo "could not restore $p"; return 1; }
  done
  (cd "$copy" && bash -c "$check") </dev/null >"$2/check.log" 2>&1 || { echo "check failed"; tail -n 5 "$2/check.log"; return 1; }
}

pass=0; total=0
shopt -s nullglob
for f in "$dir"/*.json; do
  total=$((total+1)); name=$(basename "$f" .json); parent=$(mktemp -d)
  if why=$(run_one "$f" "$parent"); then pass=$((pass+1)); echo "PASS $name"; else echo "FAIL $name: $why"; fi
  git -C "$root" worktree remove --force "$parent/repo" 2>/dev/null
  rm -rf "$parent"
done
[ "$total" -gt 0 ] || { echo "No evals found" >&2; exit 1; }
rate=$((pass*100/total)); echo "$pass/$total passed ($rate%, need $min%)"
[ "$rate" -ge "$min" ]
