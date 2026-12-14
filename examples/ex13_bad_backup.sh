#!/bin/bash
# Ex 13: deliberately bad script for ShellCheck (do not run)
for f in $(ls *.txt); do
  cp $f /tmp/backup/$f
done
cd /tmp/backup
rm -rf $dir/*
