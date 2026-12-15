---
name: report-audit
description: Audit the report draft in docs/ against the course specification, rubric and checklist, and verify its factual claims against the repo by running the code. Use on request and after any behaviour change; the report-auditor agent follows the same procedure.
---

# report-audit

Read-only. Never write or rewrite report prose; only point out problems. Run shell commands in WSL. Never execute `examples/ex13_bad_backup.sh`.

1. List `docs/`. Identify the specification, rubric, checklist and report draft. Say which are missing and continue.
2. Read them all (PDFs: `pdftotext -layout FILE -`).
3. Build the rubric checklist: every requirement, with its weight if given.
4. Extract every checkable claim from the draft: line counts, outputs, versions, timings and speed-ups, exit codes, test counts, ShellCheck results, example behaviours.
5. Verify each claim:
   - lines: `wc -l examples/*.sh examples/*.py logscope/logscope.sh`
   - output and exit codes: run `logscope/logscope.sh` on `logscope/tests/sample.log` with the relevant options
   - examples: run each (not ex13, and ex09 only if a timing claim needs it)
   - tests and lint: `bats logscope/tests/`, `shellcheck`
   - versions: `bash --version`, `shellcheck --version`, `bats --version`, awk version
   - timings: run the bench skill, flag differences over 25%
6. Compare the draft with each rubric item: covered, weak or missing.
7. Output:
   - Claims table: claim | location | actual value | status (OK, MISMATCH, UNVERIFIED)
   - Rubric table: item | where covered | status
   - Missing rubric items
   - Other problems (inconsistencies, unsupported claims, missing citations)
   - Summary counts
