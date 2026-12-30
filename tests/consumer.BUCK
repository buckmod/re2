[
    cxx_test(
        name = name + "-" + style,
        srcs = [name + ".cc"],
        deps = deps,
        link_style = style,
    )
    for name, deps in {
        "standalone": ["re2//:re2"],
        "diamond": ["app_absl//:strings", "re2//:re2"],
    }.items()
    for style in ["static", "shared"]
]
