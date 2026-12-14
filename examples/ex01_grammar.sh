#!/usr/bin/env bash
# Ex 1: && and || have equal precedence, left-associative
true || echo "A" && echo "B"
# Reserved words are only special in command position
echo if then fi
