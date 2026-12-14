#!/usr/bin/env bash
# Ex 2: brace expansion happens before parameter expansion
n=3
echo {1..$n}
# Word splitting on unquoted variables
f="my file.txt"; touch "$f"
ls $f
ls "$f"
rm -f "$f"
