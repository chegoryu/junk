"""
Force a CGO build for the gazelle binary.

The rules_python gazelle plugin depends on a tree-sitter binding that needs cgo,
but the repo builds Go with `--@rules_go//go/config:pure=true`. This transition
flips pure off for the gazelle binary only.
"""

def _cgo_transition_impl(settings, attr):  # @unused
    return {"@rules_go//go/config:pure": False}

_cgo_transition = transition(
    implementation = _cgo_transition_impl,
    inputs = [],
    outputs = ["@rules_go//go/config:pure"],
)

def _gazelle_cgo_binary_impl(ctx):
    out = ctx.outputs.executable
    ctx.actions.symlink(
        output = out,
        target_file = ctx.executable.bin,
    )

    default_info = ctx.attr.bin[0][DefaultInfo]
    return DefaultInfo(
        executable = out,
        runfiles = default_info.default_runfiles,
    )

gazelle_cgo_binary = rule(
    implementation = _gazelle_cgo_binary_impl,
    attrs = {
        "bin": attr.label(executable = True, cfg = _cgo_transition),
    },
    executable = True,
)
