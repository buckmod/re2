# RE2 for Buckmod

Use [Google RE2 2026-12-08](https://github.com/google/re2/releases/tag/2026-12-08)
in a Linux Buck2 project. The public target `re2//:re2` builds the upstream
sources with your project's toolchain. Buck2 checks the source archive
against its SHA-256 digest. Buckmod resolves Abseil from the official
Registry.

## Add the dependency

Add RE2 from the official Registry in a
[Buck2 C++ Starter](https://github.com/buckmod/buck2-cpp-starter) workspace.

```sh
./buckmod add buckmod/re2@2026.12.8.1 --yes
./buck2 mod check
```

Run `./buck2 mod inspect re2 --targets` to list public targets using the
root alias. A query for the transitive dependency `buckmod/abseil` shows
canonical labels such as `buckmod.abseil//:strings`.

To try a local checkout in `vendor/re2`, use
`./buckmod add buckmod/re2 --path vendor/re2 --yes` instead.

Copy [standalone.cc](tests/standalone.cc) to `tests/` and add this target
to `tests/BUCK`. Run it with `./buck2 test //tests:match`.

```python
cxx_test(
    name = "match",
    srcs = ["standalone.cc"],
    deps = ["re2//:re2"],
)
```

The target exports `<re2/re2.h>`, `<re2/set.h>`, `<re2/filtered_re2.h>`
and `<re2/stringpiece.h>`. It uses RE2's built-in Unicode tables. Use a
C++17 or newer toolchain with POSIX threads enabled. The Starter supplies
these settings and supports both static and shared links.

## Share Abseil with the application

RE2's public headers use Abseil. The [package manifest](MODULE.bzl) pins
`buckmod/abseil@20260817.0.0.1`. When application code calls Abseil directly,
add that same package to the application and declare the components it uses.

```sh
./buckmod add buckmod/abseil@20260817.0.0.1 --as app_absl --yes
./buck2 mod graph
```

For example, [diamond.cc](tests/diamond.cc) uses
`deps = ["app_absl//:strings", "re2//:re2"]`. Buckmod resolves the application's
`app_absl` alias and RE2's `abseil` alias to one cell. The selected configuration
and link style determine which objects Buck2 builds.

## Verify the adapter

The root checkout uses Linux, DotSlash, Python 3, GNU ar and either Clang
with libc++ or GCC with libstdc++. The standalone test toolchain uses
C++23 and `-O2` to keep the DFA and randomized tests practical. It leaves
debug assertions enabled. A consuming project supplies its own build flags.
The [upstream test runner](tests/upstream.sh) checks the registered targets
against `re2/testing/*_test.cc` in the pinned archive and runs them with
the upstream defaults. RE2 reduces the search space of its generated cases
in builds with debug assertions. The upstream `testinstall.cc` links against
the public target alone.

```sh
tests/upstream.sh clang
tests/upstream.sh gcc
```

The consumer checks also use Git and Copier 9.19.3. They verify that GoogleTest
stays in RE2's development workspace. Both examples run with static and shared
linking. Set `JOBS` to limit concurrent build actions.

```sh
tests/consumer.sh clang
tests/consumer.sh gcc
```

## Update RE2

Convert the upstream tag `YYYY-MM-DD` to numeric year, month and day, then
append a packaging revision starting at 1. For example, `2026-12-08` becomes
`2026.12.8.1`. Update [MODULE.bzl](MODULE.bzl), the archive pin, public headers
and library sources in [BUCK](BUCK). Compare [the test rules](tests/upstream.bzl)
with upstream's build files. When updating Abseil, align the consumer fixture
with the new version. Run `./buckmod sync` and `./buck2 mod check` and commit
the manifest together with the regenerated lock.
