#!/usr/bin/env bash
# logscope - summarise web server access logs in combined log format.
# Exit status: 0 ok, 1 usage error, 2 unreadable file, 3 no matching requests.
set -euo pipefail
export LC_ALL=C  # byte-wise sort and awk: same output, faster with gawk

readonly PROG=${0##*/}
top_n=10
status_filter=""

usage() {
  cat <<EOF2
Usage: $PROG [-n N] [-s STATUS] [FILE...]
  -n N       show the top N entries in each list (default 10)
  -s STATUS  count only requests with this HTTP status, e.g. 404
  -h         show this help
Reads Apache/Nginx combined logs; .gz files are decompressed; no FILE or - reads stdin.
EOF2
}

die() {  # die MESSAGE [EXIT_CODE]
  printf '%s: %s\n' "$PROG" "$1" >&2
  exit "${2:-1}"
}

parse_args() {
  local opt
  while getopts ':n:s:h' opt; do
    case $opt in
      n) [[ $OPTARG =~ ^[1-9][0-9]*$ ]] || die "-n needs a positive integer"
         top_n=$OPTARG ;;
      s) [[ $OPTARG =~ ^[1-5][0-9]{2}$ ]] || die "-s needs an HTTP status (100-599)"
         status_filter=$OPTARG ;;
      h) usage; exit 0 ;;
      :) die "option -$OPTARG needs a value" ;;
      \?) die "unknown option -$OPTARG (try -h)" ;;
    esac
  done
}

read_logs() {  # print every input file, decompressing .gz files
  local f
  for f in "$@"; do
    case $f in *.gz) gzip -dc -- "$f" ;; *) cat -- "$f" ;; esac || die "cannot read '$f'" 2
  done
}

normalise() {  # combined log line -> ip<TAB>status<TAB>bytes<TAB>path
  awk -F'"' -v want="$status_filter" -v prog="$PROG" -v OFS='\t' '
    { split($1, h, " "); split($2, r, " "); split($3, s, " ") }
    NF < 3 || s[1] !~ /^[1-5][0-9][0-9]$/ { bad++; next }
    want != "" && s[1] != want { next }
    { print h[1], s[1], (s[2] ~ /^[0-9]+$/ ? s[2] : 0), r[2] }
    END { if (bad) printf "%s: skipped %d malformed line(s)\n", prog, bad > "/dev/stderr" }'
}

summary() {  # request count, unique clients, data sent, status classes
  awk -F'\t' '
    { n++; kb += $3 / 1024; if (!($1 in seen)) { seen[$1]; ips++ }; cls[substr($2, 1, 1)]++ }
    END {
      printf "Requests: %d   Unique IPs: %d   Data sent: %.1f %s\n", n, ips,
        (kb >= 1024 ? kb / 1024 : kb), (kb >= 1024 ? "MB" : "KB")
      for (c = 1; c <= 5; c++)
        if (c in cls) printf "  %dxx %9d  %5.1f%%\n", c, cls[c], 100 * cls[c] / n
    }' "$tsv"
}

top() {  # top COLUMN TITLE - most frequent values in one column
  printf '\nTop %s %s\n' "$top_n" "$2"
  cut -f "$1" "$tsv" | sort | uniq -c | sort -rn |
    awk -v n="$top_n" 'NR <= n { printf "  %8d  %s\n", $1, $2 }'  # not head: SIGPIPE
}

main() {
  parse_args "$@"
  shift $((OPTIND - 1))
  (( $# > 0 )) || set -- -
  local f
  for f in "$@"; do
    [[ $f == - || -r $f ]] || die "cannot read '$f'" 2
  done
  tsv=$(mktemp)
  trap 'rm -f "$tsv"' EXIT
  read_logs "$@" | normalise > "$tsv"
  [[ -s $tsv ]] || die "no matching requests found" 3
  printf 'logscope report: %s%s\n' "$*" "${status_filter:+ (status $status_filter only)}"
  summary
  top 1 "client IPs"
  top 4 "paths"
  [[ -n $status_filter ]] || top 2 "status codes"
}

main "$@"
