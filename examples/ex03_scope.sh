#!/usr/bin/env bash
# Ex 3: dynamic scoping of local variables
x="global"
show()   { echo "show sees x=$x"; }
caller() { local x="caller's local"; show; }
caller
show
