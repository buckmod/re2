"""Build the upstream RE2 tests only in the package checkout."""

_TESTS = [
    "charclass_test",
    "compile_test",
    "dfa_test",
    "exhaustive1_test",
    "exhaustive2_test",
    "exhaustive3_test",
    "exhaustive_test",
    "filtered_re2_test",
    "mimics_pcre_test",
    "parse_test",
    "possible_match_test",
    "random_test",
    "re2_arg_test",
    "re2_test",
    "regexp_test",
    "required_prefix_test",
    "search_test",
    "set_test",
    "simplify_test",
    "string_generator_test",
]

def upstream_tests():
    """Declare each upstream test binary and return the archive paths it uses."""
    files = {
        "testing": [
            "re2/testing/backtrack.cc",
            "re2/testing/dump.cc",
            "re2/testing/exhaustive_tester.cc",
            "re2/testing/null_walker.cc",
            "re2/testing/regexp_generator.cc",
            "re2/testing/string_generator.cc",
            "re2/testing/tester.cc",
            "util/pcre.cc",
        ],
        "testinstall": ["testinstall.cc"],
    }
    native.cxx_library(
        name = "testing",
        srcs = [":source[testing]"],
        exported_deps = [
            ":internal_headers",
            ":re2",
            "abseil//:absl_check",
            "abseil//:absl_log",
            "abseil//:core_headers",
            "abseil//:flags",
            "abseil//:str_format",
            "abseil//:strings",
            "googletest//:gtest",
        ],
    )
    for name in _TESTS:
        files[name] = ["re2/testing/{}.cc".format(name)]
        native.cxx_test(
            name = name,
            srcs = [":source[{}]".format(name)],
            deps = [":testing", "googletest//:gtest_main"],
        )
    native.cxx_test(
        name = "testinstall",
        srcs = [":source[testinstall]"],
        deps = [":re2"],
    )
    return files
