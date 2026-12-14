#!/usr/bin/env bash
# Ex 12: parameter expansion operators on a path
path="/home/student/reports/final.draft.txt"
echo "${path##*/}"
echo "${path%/*}"
echo "${path%.*}"
echo "${path%%.*}"
