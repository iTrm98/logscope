#!/usr/bin/env bash
# Ex 9: interpreter speed, 1,000,000 iterations summing integers
time { s=0; for ((i = 0; i < 1000000; i++)); do s=$((s + i)); done; echo "$s"; }
time python3 -c 's=0
for i in range(1000000): s+=i
print(s)'
time awk 'BEGIN { for (i = 0; i < 1000000; i++) s += i; print s }'
# Cost of forking: 1,000 additions with an external program vs a builtin
time { s=0; for ((i = 0; i < 1000; i++)); do s=$(expr "$s" + "$i"); done; }
time { s=0; for ((i = 0; i < 1000; i++)); do s=$((s + i)); done; }
