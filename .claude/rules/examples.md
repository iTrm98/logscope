---
paths:
  - "examples/**"
---

# Examples rules

Keep every example short. Each one is report evidence and counts toward the 200-line appendix budget (examples = 107 lines, with logscope.sh 200). Any change affects the report text and the appendix count: report the new total.

| File | Demonstrates | Notes |
| --- | --- | --- |
| ex01_grammar.sh | `&&` and `||` equal precedence; reserved words only special in command position | |
| ex02_expansion.sh | brace expansion before parameter expansion; word splitting | **Intentionally unquoted** `ls $f` |
| ex03_scope.sh / .py | dynamic scoping in Bash vs lexical scoping in Python | |
| ex04_params.sh | parameters, return status, namerefs | |
| ex05_types.sh | everything is a string; integer-only arithmetic | |
| ex06_subshell.sh | variables lost in pipeline subshells | |
| ex07_writability.sh | top 3 words, two ways | Uses `head` without pipefail; takes sample.txt |
| ex08_reliability.sh | set -e, set -u and pipefail pitfalls | |
| ex09_bench.sh | interpreter speed, cost of forking | Output varies per machine |
| ex10_security.sh | command injection through eval | **Intentionally uses eval** (harmless payload) |
| ex11_portable.sh | a bashism that fails under dash | Fails on purpose under `dash` |
| ex12_readability.sh | parameter expansion operators | |
| ex13_bad_backup.sh | ShellCheck target only | **Intentionally bad. Never execute. Keep non-executable.** |

- Do not fix the intentional flaws (ex02, ex10, ex13).
- Allowed ShellCheck findings (intentional demos): ex01 SC1010, ex02 SC2051 and SC2086, ex06 SC2030/SC2031,
  ex09 SC2003, ex10 SC2016, and every finding in ex13. Any other finding in the examples is a bug.
- Examples do not use `set -euo pipefail` unless the example is about it.
- Run each with `bash exNN_*.sh` from `examples/`. Skip ex13 and ex09 when only checking behaviour (ex09 is slow).
