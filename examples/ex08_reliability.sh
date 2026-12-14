#!/usr/bin/env bash
# Ex 8: error handling and its pitfalls
bash -c 'set -e; f() { false; echo "f continued after false"; }; f || true'
bash -c 'echo "unset var: [$undefined_var]"'
bash -c 'set -u; echo "$undefined_var"' 2>&1
bash -c 'false | true; echo "status without pipefail: $?"'
bash -c 'set -o pipefail; false | true; echo "status with pipefail: $?"'
