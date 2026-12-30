#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
compiler=${1:-clang}
buck=(./buck2 --isolation-dir "$compiler")
"${buck[@]}" mod check
source_dir=$("${buck[@]}" build //:source --show-full-simple-output)
targets=$("${buck[@]}" uquery 'kind("^cxx_test$", //:)')
mapfile -t suite <<< "$targets"

# Compare with the pinned archive so an upstream addition cannot silently go untested.
expected=(testinstall)
for file in "$source_dir"/re2/testing/*_test.cc; do
    name=${file##*/}
    expected+=("${name%.cc}")
done
diff -u <(printf '%s\n' "${expected[@]}" | sort) \
        <(printf '%s\n' "${suite[@]##*:}" | sort)
"${buck[@]}" test "${suite[@]}" -c "cxx.compiler=$compiler" -j "${JOBS:-8}" --keep-going
