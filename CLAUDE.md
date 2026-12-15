# CLAUDE.md

## Project overview

logscope is my CS3713T Programming Languages project (Umm Al-Qura University).
The report evaluates GNU Bash with Sebesta's criteria. This repo holds its evidence:
13 short example scripts in `examples/`, and `logscope/logscope.sh`, a Bash CLI that
summarises web server access logs (combined log format) with bats tests and benchmark helpers.
Everything written here (files, comments, docs) must be in English.

## Repository layout

```
CLAUDE.md, README.md, .gitignore, .gitattributes
examples/ex01..ex13_*.sh, ex03_scope.py, sample.txt   evidence for the report
logscope/logscope.sh                                   the CLI (93 lines)
logscope/tests/logscope.bats                           bats tests (21)
logscope/tests/sample.log                              10 valid lines + 1 malformed
logscope/tests/gen_log.sh                              seeded log generator
logscope/tests/naive_top_ips.sh                        pure-Bash timing baseline
.claude/agents/  .claude/rules/  .claude/skills/       Claude Code setup
docs/                                                  local only, git-ignored
```

## Environment

- Windows 11. The repo is at `C:\dev1\logscope`, which is `/mnt/c/dev1/logscope` in WSL
  (the original plan said `C:\dev`; check with `pwd` if the clone moves).
- Run all shell commands in WSL Ubuntu: `wsl -d Ubuntu bash -lc 'cd /mnt/c/dev1/logscope && <command>'`
- Needed tools: bash 4+, awk, sort, uniq, cut, gzip, mktemp, bc, dash, python3,
  shellcheck, bats. The WSL awk may be gawk or mawk; record which one when timing.
- LF line endings only. `.gitattributes` enforces them. Never write CRLF.

## Commands

Run from the repo root, inside WSL:

```bash
# Examples (see rules/examples.md; never run ex13)
cd examples && ./ex01_grammar.sh          # likewise ex02 to ex12
python3 ex03_scope.py
./ex07_writability.sh sample.txt
bash ex11_portable.sh; dash ex11_portable.sh   # dash fails on purpose

# logscope
logscope/logscope.sh -n 5 logscope/tests/sample.log
bats logscope/tests/
shellcheck logscope/logscope.sh logscope/tests/*.sh

# Line budget (always report the new total)
wc -l examples/*.sh examples/*.py logscope/logscope.sh

# Benchmark (logs go in /tmp, never in the repo)
logscope/tests/gen_log.sh 1000000 > /tmp/access_1m.log
time logscope/logscope.sh /tmp/access_1m.log > /dev/null
time logscope/tests/naive_top_ips.sh /tmp/access_1m.log > /dev/null
```

The skills `/check`, `/bench` and `/report-audit` wrap these.

## Hard constraints

1. **Git.** Never run a git command that changes state: no add, commit, push, reset,
   rebase, merge, checkout, restore, stash or tag. Read-only git (status, diff, log) is fine.
   I stage, commit and push myself. `.claude/settings.json` denies these commands.
2. **Appendix line budget.** The report's code appendix holds at most 200 lines.
   Today `examples/*.sh` + `examples/*.py` = 107 lines and `logscope/logscope.sh` = 93 lines,
   200 in total (no headroom left). Any change that adds lines must remove lines elsewhere.
   Always report the new total from: `wc -l examples/*.sh examples/*.py logscope/logscope.sh`
3. **logscope.sh stays under 100 lines.** The report cites Google's shell style guide for this.
4. **Keep the logscope CLI contract:**
   - options `-n N`, `-s STATUS`, `-h`
   - input: files, `.gz` files, and stdin (no file, or `-`)
   - exit codes: 0 success, 1 usage error, 2 unreadable file (missing, a directory, or a corrupt .gz), 3 no matching requests
   - `export LC_ALL=C` stays in logscope.sh (same output, faster)
   - the output format that `logscope/tests/logscope.bats` checks
5. **No early-exit command at the end of a pipeline under `set -o pipefail`.** Never end a
   pipeline with `head` or any command that exits before reading all its input. Use
   `awk 'NR <= n'`. Otherwise sort gets SIGPIPE and the pipeline fails with status 141,
   a bug the report documents. (`naive_top_ips.sh` and `ex07` use `head` but have no pipefail.)
6. **Intentionally bad examples.** Unquoted variables in ex02, `eval` in ex10 and all of
   ex13 break good practice on purpose. Do not fix them. Never execute
   `examples/ex13_bad_backup.sh`; keep it non-executable. Only ShellCheck may read it.
   Allowed ShellCheck findings (intentional demos): ex01 SC1010, ex02 SC2051 and SC2086,
   ex06 SC2030/SC2031, ex09 SC2003, ex10 SC2016, and every finding in ex13. Any other is a bug.
7. **Report consistency.** If behaviour, output, line counts or timings change, list which
   report sections and README parts no longer match. I update the report myself.
8. **The report is my own writing.** Agents may audit it and point out problems, but must
   never write or rewrite report prose.
9. **docs/ is local only.** It holds the instructor's material and my draft. Never copy
   it into tracked files.

## Agent workflow

For any non-trivial change:

1. `architect` plans (read-only). I approve the plan.
2. `implementer` builds exactly the approved plan, then runs the check skill.
3. `tester` adds or extends bats tests (bug first as a failing test).
4. `reviewer` reviews `git diff` (read-only).
5. `report-auditor` runs on request and after any behaviour change.

Call an agent by name in a prompt, or with an @-mention:

```
use the architect subagent to plan adding a -t HH option
@agent-implementer carry out the approved plan
use the tester subagent to write a failing test for exit code 3 with -s 999
@agent-reviewer review the current diff
use the report-auditor subagent to check the report draft against the repo
```

Agents never touch git. Rules in `.claude/rules/` load only for matching paths.

## Docs index

Paths are in backticks on purpose, so they are not @-imported. Read them only when needed.

- `docs/logscope project guide.pdf`: the logscope guide (design decisions, code walkthrough,
  tests, benchmark method and numbers, SIGPIPE reproduction, build steps, demo script).
- `docs/CS3713T-specification.md`, `-rubric.md`, `-checklist.md`: the course requirements.
- `docs/CS3713T-report-draft.md`: my report draft (read and audit only, never edit).
- `docs/baseline.md`: phase 1 results (environment, checks, SIGPIPE test with uutils sort).

## Course requirements that affect this repo

- Code appendix: at most 200 lines in total (hard constraint 2).
- Examples are short, self-contained and actually run by me; the report says exactly how.
- Reproducibility notes need OS, tool versions, exact commands and environment variables.
- Benchmarks need method, hardware, versions, flags and data size (also the awk and sort flavour).
- The report quotes outputs and numbers from this repo, so they must stay reproducible.
- Case study (logscope): design choices, run instructions, performance and reliability notes.
- Sebesta criteria are shown with code I ran, compared with Python, with cited facts.
- Report: 2,500 to 3,500 words, PDF, APA or IEEE; unedited AI text is penalised.
