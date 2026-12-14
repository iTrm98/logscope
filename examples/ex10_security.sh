#!/usr/bin/env bash
# Ex 10: command injection through eval (harmless payload)
input='world; echo INJECTED: $(whoami)'
eval "echo Hello $input"
echo "Hello $input"
