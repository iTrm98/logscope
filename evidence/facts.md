# Facts check: report draft vs this machine

Measured on 2026-12-14/15 (bench re-run 2026-12-15) in WSL Ubuntu with `tools/reproduce.sh` and the bench run (see `environment.txt`, `bench.txt`, `ex*.txt`).
Timings change by a few percent from run to run (ex09 values below are from one run; the latest run is in `ex09_bench.txt`), so re-measure before quoting them.
"Draft" is what the report draft states. Environment differences are expected and marked "no". This file is written by hand; `tools/reproduce.sh` keeps it.

| # | Fact | Report location | Value in the draft | Value measured here | Match |
| --- | --- | --- | --- | --- | --- |
| 1 | Operating system | Table 5 | Ubuntu 24.04.5 LTS | Ubuntu 26.04.1 LTS (WSL2, kernel 6.18.58.1) | no |
| 2 | Hardware | Table 5 | 2-core Xeon 2.1 GHz VM | i7-12700H, 20 logical CPUs, 7.6 GiB RAM | no |
| 3 | Bash version | title block, Table 5 | 5.2.21 | 5.3.9(1)-release | no |
| 4 | awk implementation and version | Table 5 (mawk 1.3.4) | mawk 1.3.4 | default awk is gawk 5.3.2; mawk 1.3.4 20260129 also installed (bats pass with both) | no |
| 5 | sort implementation | Table 5 | GNU coreutils 9.4 | uutils coreutils 0.10.0 | no |
| 6 | gzip version | Table 5 | 1.12 | 1.14 | no |
| 7 | Python version | Table 5 | 3.13.18 | 3.14.4 | no |
| 8 | dash / bc | Table 5 | dash 0.5.12; bc 1.07.1 | dash 0.5.12-12ubuntu3; bc 1.07.1 | yes |
| 9 | ShellCheck / bats-core | Table 5 | 0.11.0 / 1.13.0 | 0.11.0 / 1.13.0 | yes |
| 10 | Reserved words (`compgen -k`) | section 3 | 22 | 22 | yes |
| 11 | Builtins (`compgen -b`) | section 5 | 61 | 61 | yes |
| 12 | Table 2: Bash loop, 1,000,000 additions | 6.5 | 2.06 s | 1.703 s (mean of 3) | no |
| 13 | Table 2: Python loop | 6.5 | 0.073 s (28x faster) | 0.052 s (32.8x faster) | no |
| 14 | Table 2: awk loop | 6.5 | 0.028 s (74x faster) | 0.038 s (44.8x faster) | no |
| 15 | Table 2: 1,000 additions with `expr` | 6.5 | 1.56 s | 1.709 s | no |
| 16 | Table 2: 1,000 additions with `$(( ))` | 6.5 | 0.002 s (about 780x faster) | 0.002 s (about 850x faster; the 0.002 s resolution makes the ratio coarse) | no |
| 17 | Cost of one external call | 6.5 text | about 1.5 ms | about 1.7 ms (1.709 s / 1000) | no |
| 18 | Table 4: logscope, 100,000 lines | 7.4 | 0.29 s | 0.398 s (gawk, mean of 3) | no |
| 19 | Table 4: naive loop, 100,000 lines | 7.4 | 2.70 s | 2.747 s | yes (within 2%) |
| 20 | Table 4: logscope, 1,000,000 lines | 7.4 | 2.45 s | 3.431 s (gawk) | no |
| 21 | Table 4: naive loop, 1,000,000 lines | 7.4 | 16.79 s | 21.136 s | no |
| 22 | Table 4 speed-up | 7.4 text | 7 to 9 times | 6.9x (100k) and 6.2x (1M) with gawk | no |
| 23 | Table 4 input sizes | 7.4 | 12 MB and 111 MB | 11,584,308 and 115,841,497 bytes (11.6 MB / 110.5 MiB; the draft mixes units) | no |
| 24 | SIGPIPE with `head` | 7.3 | exit 141, only the first list printed | exit 141, only "Top 10 client IPs" printed, empty stderr (uutils sort); reproduces from about 10,000 lines | yes |
| 25 | Appendix line total | Appendix A | 199 | 200 (examples 107 + logscope.sh 93) | no |
| 26 | logscope.sh length | 1, 7 | 92 lines | 93 lines | no |
| 27 | Examples line total | Appendix A | 107 | 107 | yes |
| 28 | ShellCheck on ex13 | 6.8 | 8 problems | 8 findings (SC2045, SC2035, SC2086 x3, SC2164, SC2115, SC2154) | yes |
| 29 | ShellCheck on logscope | 7.4 | no warnings | no output (logscope.sh and the tests/*.sh helpers) | yes |
| 30 | bats test count | 7.4 | eight | 21 (21/21 pass with gawk and with mawk) | no |
| 31 | sample.log request count | 7.1 | 10 | 10 (11 lines, 1 malformed) | yes |
| 32 | sample.log unique IPs | 7.1 | 4 | 4 | yes |
| 33 | sample.log data sent | 7.1 | 13.6 KB | 13.6 KB | yes |
| 34 | ex01 output | 2 | `B` | `B` and `if then fi` | yes |
| 35 | ex11 under dash | 6.6 | syntax error | `Syntax error: "(" unexpected`, exit 2 | yes |
| 36 | Locale effect (new in Phase 2) | not in the draft | not mentioned | `export LC_ALL=C` makes logscope 27.6-28.4% faster with gawk, 0.4% with mawk, output identical | no |
