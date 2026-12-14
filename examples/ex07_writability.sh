#!/usr/bin/env bash
# Ex 7: top 3 words in a file, written two ways
file=${1:?usage: ex07_writability.sh FILE}
# Way 1: one pipeline of existing tools
tr -cs '[:alpha:]' '\n' < "$file" | tr '[:upper:]' '[:lower:]' |
  sort | uniq -c | sort -rn | head -3
# Way 2: pure Bash with an associative array
declare -A freq
while read -r -a words; do
  for w in "${words[@],,}"; do
    w=${w//[^a-z]/}; [[ -n $w ]] && (( freq[$w]++ ))
  done
done < "$file"
for w in "${!freq[@]}"; do echo "${freq[$w]} $w"; done | sort -rn | head -3
