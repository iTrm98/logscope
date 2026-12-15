---
paths:
  - "**/*.sh"
  - "**/*.bats"
---

# Bash style

- Tools (logscope.sh, tests/*.sh) start with `#!/usr/bin/env bash`, a header comment, and `set -euo pipefail`. The examples do not use strict mode (some demonstrate its pitfalls).
- Quote every expansion: `"$var"`, `"$@"`, `"${arr[@]}"`.
- Use `[[ ]]` for tests, `$( )` for command substitution, `$(( ))` for arithmetic.
- Declare function variables with `local`. Constants are `readonly`.
- Write a comment above or beside every non-obvious function, in the form `name() {  # what it does`.
- Send errors to stderr through `die MESSAGE [CODE]`; never `echo` an error to stdout.
- Process data with awk/sort/uniq, not Bash `while read` loops (except the deliberate baseline `naive_top_ips.sh`).
- Under `pipefail`, never end a pipeline with `head` or another command that exits early (SIGPIPE, status 141). Use `awk 'NR <= n'`.
- Beware `set -e` traps: `(( x++ ))` returns 1 when x is 0; add `|| true` where needed.
- Indent with 2 spaces. LF line endings only.
- ShellCheck must be clean, except for the intentional flaws in examples/ex02, ex10 and ex13. Fix the code instead of silencing a warning.
