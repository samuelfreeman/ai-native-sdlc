#!/bin/bash
# approval.sh approve <file>   a person approves a file (needs a real terminal)
# approval.sh check <file>     exit 0 only if the file is unchanged since its last approval
# Records go in approvals.tsv next to the file.
cmd=$1; file=$2
{ [ "$cmd" = approve ] || [ "$cmd" = check ]; } && [ -f "$file" ] || { echo "Usage: approval.sh approve|check <file>" >&2; exit 2; }
hash() { if command -v sha256sum >/dev/null; then sha256sum < "$1"; else shasum -a 256 < "$1"; fi | cut -d' ' -f1; }
name=$(basename "$file"); record="$(dirname "$file")/approvals.tsv"
now=$(hash "$file"); [ -n "$now" ] || { echo "Could not read $file" >&2; exit 2; }

if [ "$cmd" = check ]; then
  last=$(awk -F'\t' -v n="$name" '$1==n {l=$0} END {print l}' "$record" 2>/dev/null)
  [ -n "$last" ] || { echo "NOT APPROVED: $name" >&2; exit 1; }
  IFS=$'\t' read -r _ was who when <<< "$last"
  [ "$was" = "$now" ] || { echo "CHANGED since $who approved it on $when: $name" >&2; exit 1; }
  echo "APPROVED by $who on $when: $name"; exit 0
fi

[ -t 0 ] && [ -t 1 ] || { echo "A person must run this in their own terminal." >&2; exit 1; }
echo "You are approving $file as it is now. Read it first."
read -r -p "Your name: " who; who=${who//$'\t'/ }
word=${now:0:6}
read -r -p "Type $word to approve: " typed
[ -n "$who" ] && [ "$typed" = "$word" ] || { echo "Not approved." >&2; exit 1; }
[ "$(hash "$file")" = "$now" ] || { echo "The file changed while you were approving. Not approved." >&2; exit 1; }
printf '%s\t%s\t%s\t%s\n' "$name" "$now" "$who" "$(date +%F)" >> "$record"
echo "Approved: $name"
