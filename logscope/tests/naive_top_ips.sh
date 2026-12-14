#!/usr/bin/env bash
# naive_top_ips.sh FILE - pure-Bash version of logscope's "top IPs" list, for timing only
declare -A count
while read -r ip _ _ _ _ _ _ _ status _; do
  [[ $status =~ ^[1-5][0-9][0-9]$ ]] || continue
  (( count[$ip]++ )) || true
done < "$1"
for ip in "${!count[@]}"; do printf '%d %s\n' "${count[$ip]}" "$ip"; done | sort -rn | head -n 10
