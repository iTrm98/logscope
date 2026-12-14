#!/usr/bin/env bash
# Ex 5: everything is a string; meaning comes from context
a=5; b=3
echo "$a+$b"
echo $((a + b))
declare -i n; n="2*3"; echo "$n"
echo $((7 / 2))
echo "scale=2; 7/2" | bc
