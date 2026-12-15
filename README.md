# CS3713T Bash Project

Code for a language evaluation of GNU Bash for CS3713T Programming Languages (Umm Al-Qura University), by Turki Al-sufyani.

The repository has two parts:

- **`examples/`**: 13 short, runnable examples used as evidence in the report (grammar, semantics and Sebesta's evaluation criteria).
- **`logscope/`**: the case-study mini project, a command-line tool that summarises web server access logs.

## Repository layout

```
.
├── README.md
├── examples/
│   ├── ex01_grammar.sh        # && and || have equal precedence
│   ├── ex02_expansion.sh      # expansion order and word splitting
│   ├── ex03_scope.sh          # dynamic scoping
│   ├── ex03_scope.py          # the same program in Python (lexical scoping)
│   ├── ex04_params.sh         # parameter passing, return status, namerefs
│   ├── ex05_types.sh          # everything is a string; integer-only arithmetic
│   ├── ex06_subshell.sh       # variables lost in pipeline subshells
│   ├── ex07_writability.sh    # top 3 words, written two ways
│   ├── ex08_reliability.sh    # set -e, set -u and pipefail pitfalls
│   ├── ex09_bench.sh          # interpreter speed and the cost of forking
│   ├── ex10_security.sh       # command injection through eval
│   ├── ex11_portable.sh       # a bashism that fails under dash
│   ├── ex12_readability.sh    # parameter expansion operators
│   ├── ex13_bad_backup.sh     # deliberately bad script, for ShellCheck only
│   └── sample.txt             # input for ex07
└── logscope/
    ├── logscope.sh
    └── tests/
        ├── logscope.bats      # bats-core test suite
        ├── sample.log         # 10 valid lines + 1 malformed line
        ├── gen_log.sh         # generates large reproducible test logs
        └── naive_top_ips.sh   # pure-Bash version, used for timing comparison
```

## Requirements

- Bash 4.0 or later (associative arrays), on Linux or WSL
- Standard tools: `awk`, `sort`, `uniq`, `cut`, `gzip`, `mktemp`
- For the examples: `python3`, `bc`, `dash`
- For checks: `shellcheck`, `bats`

On Ubuntu or WSL:

```bash
sudo apt update
sudo apt install -y shellcheck bats bc dash python3
```

## Running the examples

```bash
cd examples
./ex01_grammar.sh                 # likewise ex02 to ex12
python3 ex03_scope.py
./ex07_writability.sh sample.txt
bash ex11_portable.sh             # works
dash ex11_portable.sh             # fails on purpose: Syntax error
shellcheck ex13_bad_backup.sh     # never run this file; it is only for ShellCheck
```

Several examples break good practice on purpose (for example, unquoted variables in `ex02` and `eval` in `ex10`), so ShellCheck warns about them. `ex13_bad_backup.sh` is intentionally not executable.

## logscope

logscope reads web server access logs in the combined log format (the Apache format, and the Nginx default) and prints:

- the number of requests, unique client IPs and data sent
- the share of 2xx, 3xx, 4xx and 5xx responses
- the top client IPs, paths and status codes

### Usage

```
logscope.sh [-n N] [-s STATUS] [FILE...]
  -n N       show the top N entries in each list (default 10)
  -s STATUS  count only requests with this HTTP status, e.g. 404
  -h         show this help
```

Files ending in `.gz` are decompressed automatically. With no file, or with `-`, it reads standard input.

```bash
cd logscope
./logscope.sh -n 5 /var/log/nginx/access.log
./logscope.sh -s 404 access.log.1.gz
cat access.log | ./logscope.sh -n 3
```

### Exit status

| Code | Meaning |
| --- | --- |
| 0 | Success |
| 1 | Usage error (bad or missing option value, unknown option) |
| 2 | A file cannot be read (missing, a directory, or a corrupt `.gz`) |
| 3 | No matching requests found |

### Example output

```
$ ./logscope.sh -n 3 tests/sample.log
logscope.sh: skipped 1 malformed line(s)
logscope report: tests/sample.log
Requests: 10   Unique IPs: 4   Data sent: 13.6 KB
  2xx         4   40.0%
  3xx         1   10.0%
  4xx         4   40.0%
  5xx         1   10.0%

Top 3 client IPs
         3  203.0.113.5
         3  198.51.100.7
         2  203.0.113.9

Top 3 paths
         3  /login
         2  /index.html
         2  /api/data

Top 3 status codes
         4  200
         2  404
         2  401
```

The IP addresses in the test data come from the ranges reserved for documentation (192.0.2.0/24, 198.51.100.0/24 and 203.0.113.0/24).

### Design notes

- Bash coordinates and `awk`/`sort` do the data work. No log line is processed in a Bash loop.
- Each line is split on double quotes rather than spaces, because the user-agent field contains spaces.
- Every list ends with `awk 'NR <= n'` instead of `head -n`. Under `set -o pipefail`, `head` exits early, the `sort` before it is killed by SIGPIPE, and the pipeline fails with status 141 on large inputs.
- The script sets `LC_ALL=C`, so `sort` and `awk` compare bytes. The output is the same as in a UTF-8 locale, and it is faster with gawk.
- A temporary file from `mktemp` is removed by `trap ... EXIT` on every exit path.

### Tests

The suite has 21 tests and needs bats-core 1.5 or later. It covers options and usage errors, stdin, `.gz` and multiple files, malformed lines, every exit code, and a SIGPIPE regression test on a 100,000-line generated log.

```bash
bats logscope/tests/
shellcheck logscope/logscope.sh logscope/tests/*.sh

# run the suite against another copy of the script
LOGSCOPE=/path/to/other.sh bats logscope/tests/

# run the suite with mawk instead of the default awk
mkdir -p /tmp/mawkbin && ln -sf /usr/bin/mawk /tmp/mawkbin/awk
PATH=/tmp/mawkbin:$PATH bats logscope/tests/
```

### Benchmark

```bash
logscope/tests/gen_log.sh 1000000 > /tmp/access_1m.log
time logscope/logscope.sh /tmp/access_1m.log > /dev/null
time logscope/tests/naive_top_ips.sh /tmp/access_1m.log > /dev/null
```

`gen_log.sh` uses a fixed random seed, so the same awk version always produces the same log.

### Reproducing the results

`tools/reproduce.sh` rebuilds the `evidence/` folder: the environment, the output and exit status of every example (ex13 is only checked with ShellCheck, never run), the three ex09 timing runs with their means, logscope on `tests/sample.log` including the exit codes 1, 2 and 3, and the bats and ShellCheck results (bats also runs once with mawk). `evidence/bench.txt` holds the logscope and `naive_top_ips.sh` timings plus the SIGPIPE demonstration, and `evidence/facts.md` compares the measured values with the report.

```bash
tools/reproduce.sh              # run it again to confirm: only dates and timings differ
tools/demo.sh                   # paced demo for a screen recording (waits for Enter)
```

The examples run in a temporary copy, so no stray files appear in the repository.
