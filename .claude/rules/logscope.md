---
paths:
  - "logscope/**"
---

# logscope rules

## CLI contract (do not break)
- Usage: `logscope.sh [-n N] [-s STATUS] [FILE...]`, plus `-h`.
- `-n` takes a positive integer (default 10). `-s` takes a status 100-599.
- Input: files, `.gz` files (decompressed with gzip), and stdin when no file or `-` is given.
- Exit codes: 0 success, 1 usage error, 2 unreadable file (missing, a directory, or a corrupt `.gz`), 3 no matching requests.
- Malformed lines are skipped and counted; the warning goes to stderr.
- The output format is what `logscope/tests/logscope.bats` and the README example show. Changing it needs updated tests, README and report notes.

## Size and budget
- `logscope/logscope.sh` stays under 100 lines (now 93).
- The report appendix holds at most 200 lines: `examples/*.sh` + `examples/*.py` + `logscope/logscope.sh` (now 200, no headroom). Adding a line means removing one elsewhere. Report the new total after every change.
- Tests and benchmark helpers in `logscope/tests/` are not in the appendix count.

## Quality
- `bats logscope/tests/` must pass and `shellcheck logscope/logscope.sh logscope/tests/*.sh` must be clean before work is done.
- A bug gets a failing test first, then the fix.
- Test data uses documentation IP ranges only (192.0.2.0/24, 198.51.100.0/24, 203.0.113.0/24) or the 10.x range from gen_log.sh.

## Benchmark method
- Generate logs in `/tmp` with `gen_log.sh`, never in the repo (`*.log` is git-ignored except sample.log).
- logscope.sh sets `export LC_ALL=C` itself (identical output, faster sort and awk); do not remove it.
- Time with Bash's `time` keyword; report the mean real time of 3 runs.
- Record the environment: OS, bash version, awk implementation and version, CPU and core count.
- Compare against `naive_top_ips.sh` and report the speed-up. Note that logscope produces the full report and the baseline only one list.
- If timings change, list the report sections that quote them.
