#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
repo=$PWD
compiler=${1:-clang}
work=$(mktemp -d)
cleanup() {
    if [[ -d $work/app/buck-out ]]; then
        (cd "$work/app" && ./buck2 kill) || true
    fi
    rm -rf "$work"
}
trap cleanup EXIT

copier copy --trust --defaults --vcs-ref v0.7.3 gh:buckmod/buck2-cpp-starter "$work/app"
cd "$work/app"
mkdir -p vendor/re2/tests tests
cp -R "$repo"/{.buckconfig,.buckconfig.d,BUCK,MODULE.bzl} vendor/re2/
cp "$repo/tests/upstream.bzl" vendor/re2/tests/
./buckmod add buckmod/re2 --path vendor/re2 --yes
./buck2 mod check
./buck2 mod graph > "$work/modules"
grep -q 'buckmod/abseil@' "$work/modules"
./buck2 mod inspect buckmod/abseil --targets > "$work/abseil"
grep -Fxq 'buckmod.abseil//:strings' "$work/abseil"
if grep -q 'buckmod/googletest@' "$work/modules"; then
    echo "GoogleTest escaped the development dependency graph" >&2
    exit 1
fi

./buck2 uquery 'kind("^cxx_test$", re2//:)' > "$work/targets"
if [[ -s $work/targets ]]; then
    echo "The consumer loaded upstream RE2 tests" >&2
    exit 1
fi

# The root and RE2 can refer to the same package under different aliases.
./buckmod add buckmod/abseil@20260817.0.0.1 --as app_absl --yes
./buck2 mod check
cp "$repo/tests/consumer.BUCK" tests/BUCK
cp "$repo"/tests/*.cc tests/
./buck2 uquery 'deps(//tests:diamond-static)' > "$work/graph"
test "$(grep -c '//:strings$' "$work/graph")" = 1
./buck2 test //tests: -c "cxx.compiler=$compiler" -m no_symbols -j "${JOBS:-8}" --keep-going
