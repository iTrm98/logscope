#!/usr/bin/env bash
# Ex 4: parameter passing, return status, nameref
args() { echo "count=$# first=$1 all=[$*]"; }
args "a b" c
inc() { local -n ref=$1; ref=$((ref + 1)); }
v=41; inc v; echo "v=$v"
is_even() { (( $1 % 2 == 0 )); }
is_even 4 && echo "4 is even (status $?)"
