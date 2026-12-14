#!/usr/bin/env bash
# Ex 6: pipeline stages run in subshells
count=0
printf 'a\nb\nc\n' | while read -r _; do count=$((count + 1)); done
echo "after pipe: $count"
count=0
while read -r _; do count=$((count + 1)); done < <(printf 'a\nb\nc\n')
echo "after process substitution: $count"
