#!/usr/bin/env bash
# Ex 11: a "bashism" (associative array) is not POSIX sh
declare -A colour=([sky]=blue)
echo "sky is ${colour[sky]}"
