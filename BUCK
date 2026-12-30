load("//tests:upstream.bzl", "upstream_tests")

_PUBLIC = ["filtered_re2.h", "re2.h", "set.h", "stringpiece.h"]
_TEST_FILES = upstream_tests() if get_cell_name() == get_root_cell_name() else {}

http_archive(
    name = "source",
    urls = ["https://codeload.github.com/google/re2/tar.gz/2026-12-08"],
    sha256 = "d1f900f69d85bf46f5c3245b447d19f1830cc0d965bc8a5554545489d5244e0e",
    strip_prefix = "re2-2026-12-08",
    sub_targets = {
        "library": [
            "re2/bitmap256.cc",
            "re2/bitstate.cc",
            "re2/compile.cc",
            "re2/dfa.cc",
            "re2/filtered_re2.cc",
            "re2/mimics_pcre.cc",
            "re2/nfa.cc",
            "re2/onepass.cc",
            "re2/parse.cc",
            "re2/perl_groups.cc",
            "re2/prefilter.cc",
            "re2/prefilter_tree.cc",
            "re2/prog.cc",
            "re2/re2.cc",
            "re2/regexp.cc",
            "re2/set.cc",
            "re2/simplify.cc",
            "re2/tostring.cc",
            "re2/unicode_casefold.cc",
            "re2/unicode_groups.cc",
            "util/rune.cc",
            "util/strutil.cc",
        ],
    } | {header: ["re2/" + header] for header in _PUBLIC} | _TEST_FILES,
)

# RE2 and its tests refer to private headers relative to the source root.
prebuilt_cxx_library(
    name = "internal_headers",
    header_only = True,
    header_dirs = [":source"],
)

cxx_library(
    name = "re2",
    srcs = [":source[library]"],
    exported_headers = {"re2/" + header: ":source[{}]".format(header) for header in _PUBLIC},
    deps = [":internal_headers"],
    # Keep Abseil on the executable's link line so its RUNPATH resolves
    # the shared objects required by RE2.
    exported_deps = [
        "abseil//:absl_check",
        "abseil//:absl_log",
        "abseil//:base",
        "abseil//:core_headers",
        "abseil//:fixed_array",
        "abseil//:flat_hash_map",
        "abseil//:flat_hash_set",
        "abseil//:hash",
        "abseil//:inlined_vector",
        "abseil//:optional",
        "abseil//:span",
        "abseil//:str_format",
        "abseil//:string_view",
        "abseil//:strings",
        "abseil//:synchronization",
    ],
    exported_linker_flags = ["-pthread"],
    visibility = ["PUBLIC"],
)
