---
name: bench
description: Benchmark logscope.sh against the pure-Bash naive_top_ips.sh on 100,000- and 1,000,000-line generated logs, 3 runs each, and report mean times, speed-up and environment. Use when timings need refreshing or a change might affect speed.
---

# bench

Run in WSL. Generate logs only in `/tmp`, never in the repo. Do not change files or git state.

1. Record the environment:
   - `grep PRETTY_NAME /etc/os-release`
   - `bash --version | head -1`
   - awk: `awk -W version 2>&1 | head -1` (gawk) or `awk -W version` (mawk); name the implementation
   - CPU: `lscpu | grep -E 'Model name|^CPU\(s\)'`
2. Generate the logs:
   ```bash
   logscope/tests/gen_log.sh 100000  > /tmp/access_100k.log
   logscope/tests/gen_log.sh 1000000 > /tmp/access_1m.log
   ```
3. For each log, time each program 3 times with the `time` keyword and `TIMEFORMAT=%R`:
   ```bash
   TIMEFORMAT=%R
   for i in 1 2 3; do time logscope/logscope.sh /tmp/access_100k.log > /dev/null; done
   for i in 1 2 3; do time logscope/tests/naive_top_ips.sh /tmp/access_100k.log > /dev/null; done
   ```
   (`time` writes to stderr; capture it with `{ time cmd > /dev/null; } 2>&1`.) Repeat for the 1M log. Run one warm-up first.
4. Check that both programs agree on the top IP counts for the 100k log.
5. Compute the mean of the 3 runs per program and size, and the speed-up (naive mean / logscope mean).
6. Print a table: size, logscope mean (s), naive mean (s), speed-up, plus the environment lines.
7. Note that logscope builds the full report while the baseline computes one list.
8. Delete `/tmp/access_*.log` afterwards.
9. Compare with the numbers in `docs/logscope project guide.pdf` and say which report sections quote timings that now differ. Do not edit the report.
