#!/usr/bin/env bash
# reproduce.sh - regenerate all evidence for the report into evidence/ (helper, not in the appendix).
# Usage: tools/reproduce.sh   Run from anywhere inside WSL/Linux; needs the tools listed in README.md.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
readonly ROOT=$PWD OUT=$PWD/evidence
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

run_in() {  # run_in OUTFILE DIR COMMAND... - append the command, its stdout+stderr and its exit status
  local out=$1 dir=$2 rc=0 shown
  shift 2
  shown=${SHOWN:-$*}
  [[ $dir == "$ROOT" ]] || shown="cd ${dir##*/} && $shown"
  { printf '$ %s\n' "$shown"; (cd "$dir" && "$@") 2>&1 || rc=$?; printf '[exit status %d]\n\n' "$rc"; } >> "$out"
}

ver() {  # ver COMMAND... - first line of its version output
  { "$@" 2>&1 || true; } | awk 'NR == 1'
}

environment() {  # write evidence/environment.txt
  {
    echo "date: $(date -u '+%Y-%m-%d %H:%M:%S UTC')"
    echo "os: $(awk -F'"' '/^PRETTY_NAME/ { print $2 }' /etc/os-release)"
    echo "kernel: $(uname -r)"
    echo "cpu: $(lscpu | awk -F': +' '/^Model name/ { print $2 }'), cores: $(nproc)"
    echo "ram: $(awk '/^MemTotal/ { printf "%.1f GiB", $2 / 1048576 }' /proc/meminfo)"
    echo "locale: LANG=${LANG:-unset} LC_ALL=${LC_ALL:-unset}"
    echo "bash: $(ver bash --version)"
    echo "awk (default): $(ver awk --version) -> $(readlink -f "$(command -v awk)")"
    echo "mawk: $(ver mawk -W version)"
    echo "python3: $(ver python3 --version)"
    echo "bc: $(ver bc --version)"
    echo "dash: $(dpkg-query -W -f='${Package} ${Version}' dash 2>/dev/null || echo present)"
    echo "shellcheck: $(shellcheck --version | awk '/^version:/ { print $2 }')"
    echo "bats: $(ver bats --version)"
    echo "sort: $(ver sort --version)"
    echo "gzip: $(ver gzip --version)"
    echo "git: $(ver git --version)"
  } > "$OUT/environment.txt"
}

bench_ex09() {  # run ex09 three times; keep every raw time and each mean
  local i out=$OUT/ex09_bench.txt raw=$work/ex09.raw
  : > "$raw"
  for i in 1 2 3; do
    echo "run $i" >> "$raw"
    (cd "$work/examples" && bash ex09_bench.sh 2>&1 >/dev/null) | awk '/^real/' >> "$raw"
  done
  cp "$raw" "$out"
  awk '/^real/ { split($2, a, "m"); sub("s", "", a[2]); t[++k] = a[1] * 60 + a[2] }
    END { split("bash-loop python awk expr-1000 builtin-1000", name, " ")
      printf "\nmean of 3 runs (seconds)\n"
      for (j = 1; j <= 5; j++) {
        s = 0; for (r = 0; r < 3; r++) s += t[j + 5 * r]
        printf "%-14s %.3f\n", name[j], s / 3 } }' "$raw" >> "$out"
}

main() {
  mkdir -p "$work/keep" "$OUT"   # bench.txt and facts.md are not generated here: keep them
  cp -p "$OUT"/bench.txt "$OUT"/facts.md "$work/keep/" 2>/dev/null || true
  rm -rf "$OUT"
  mkdir -p "$OUT"
  cp -p "$work"/keep/* "$OUT/" 2>/dev/null || true
  cp -r examples "$work/examples"   # examples run in a copy, so ex02 leaves nothing in the repo
  environment

  local f name
  for f in "$work"/examples/ex*.sh; do
    name=${f##*/}; name=${name%.sh}
    case $name in
      ex13_*|ex09_*|ex07_*|ex11_*) continue ;;
      ex03_*) run_in "$OUT/$name.txt" "$work/examples" bash "$name.sh"
              run_in "$OUT/$name.txt" "$work/examples" python3 ex03_scope.py ;;
      *) run_in "$OUT/$name.txt" "$work/examples" bash "$name.sh" ;;
    esac
  done
  sed -i "s/\\b$(id -un)\\b/<user>/g" "$OUT/ex10_security.txt"   # keep the real user name out of the evidence
  run_in "$OUT/ex07_writability.txt" "$work/examples" bash ex07_writability.sh sample.txt
  run_in "$OUT/ex11_portable.txt" "$work/examples" bash ex11_portable.sh
  run_in "$OUT/ex11_portable.txt" "$work/examples" dash ex11_portable.sh
  run_in "$OUT/ex13_shellcheck.txt" "$work/examples" shellcheck ex13_bad_backup.sh  # never executed
  bench_ex09

  local sample=logscope/tests/sample.log ls=logscope/logscope.sh o=$OUT/logscope_sample.txt
  run_in "$o" "$ROOT" "$ls" -n 3 "$sample"
  run_in "$o" "$ROOT" "$ls" -s 404 "$sample"
  run_in "$o" "$ROOT" "$ls" -n abc "$sample"
  run_in "$o" "$ROOT" "$ls" /no/such/file.log
  run_in "$o" "$ROOT" "$ls" -s 418 "$sample"

  run_in "$OUT/bats.txt" "$ROOT" bats logscope/tests/
  mkdir "$work/mawkbin"
  ln -s "$(command -v mawk)" "$work/mawkbin/awk"
  SHOWN="PATH=<dir with awk -> mawk>:\$PATH bash -c 'awk -W version | head -n 1; bats logscope/tests/'"     run_in "$OUT/bats_mawk.txt" "$ROOT" env "PATH=$work/mawkbin:$PATH" bash -c 'awk -W version 2>&1 | head -n 1; bats logscope/tests/'
  run_in "$OUT/shellcheck.txt" "$ROOT" shellcheck logscope/logscope.sh logscope/tests/gen_log.sh logscope/tests/naive_top_ips.sh
  [[ ! -e "$ROOT/my file.txt" && ! -e "$ROOT/examples/my file.txt" ]] || echo "stray file: my file.txt" >&2
  echo "evidence written to $OUT"
}

main "$@"
