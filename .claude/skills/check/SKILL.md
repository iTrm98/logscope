---
name: check
description: Run the full logscope quality gate: ShellCheck, bats, the 200-line appendix budget, the 100-line logscope.sh limit, and a CRLF scan, then print a pass/fail table. Use after any code change and before handing work back.
---

# check

Run everything in WSL from the repo root (`wsl -d Ubuntu bash -lc 'cd /mnt/c/dev1/logscope && ...'`). Never change files or git state.

1. **ShellCheck**: `shellcheck logscope/logscope.sh logscope/tests/*.sh`. Pass if it prints nothing. If shellcheck is not installed, mark SKIPPED and say so; do not mark it as passed.
2. **bats**: `bats logscope/tests/`. Pass if every test is ok. If bats is not installed, mark SKIPPED.
3. **Appendix total**: `wc -l examples/*.sh examples/*.py logscope/logscope.sh`. Pass if the total is 200 or less. Report the number.
4. **logscope.sh length**: `wc -l < logscope/logscope.sh`. Pass if under 100.
5. **CRLF scan**: `grep -rIl $'\r' --exclude-dir=.git --exclude-dir=docs . `. Pass if nothing is listed.
6. **ex13 not executable**: `test ! -x examples/ex13_bad_backup.sh`. Pass if true (informational on Windows mounts, where all files may appear executable; say so if it fails there).

Print a table:

| Check | Result | Detail |
| --- | --- | --- |
| ShellCheck | PASS/FAIL/SKIPPED | warnings or version |
| bats | PASS/FAIL/SKIPPED | n/n tests |
| Appendix total | PASS/FAIL | N / 200 |
| logscope.sh | PASS/FAIL | N / <100 |
| CRLF | PASS/FAIL | files |
| ex13 mode | PASS/FAIL | mode |

End with one line: overall PASS only if no row is FAIL, and name any SKIPPED rows.
