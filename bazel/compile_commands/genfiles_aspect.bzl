"""Aspect that collects generated C/C++ headers and sources so they are materialized on disk before compile_commands refresh.

We need this aspect to pull generated files from transitioned configurations.
"""

load("@rules_cc//cc/common:cc_info.bzl", "CcInfo")

_GeneratedCcFilesInfo = provider(
    "Transitive set of generated C/C++ header and source files.",
    fields = ["files"],
)

_SOURCE_EXTENSIONS = ["cc", "cpp", "cxx", "c++", "C", "c"]

def _is_generated_cc_source(f):
    return f.extension in _SOURCE_EXTENSIONS

def _generated_cc_files_aspect_impl(target, ctx):
    direct = []

    if CcInfo in target:
        cc = target[CcInfo].compilation_context
        for f in cc.direct_headers + cc.direct_textual_headers:
            if not f.is_source or f.owner.workspace_name != "":
                direct.append(f)

    seen = {}
    for action in target.actions:
        for f in action.outputs.to_list():
            if _is_generated_cc_source(f) and f.path not in seen:
                seen[f.path] = True
                direct.append(f)

    transitive = []

    def _collect(dep):
        if type(dep) == "Target" and _GeneratedCcFilesInfo in dep:
            transitive.append(dep[_GeneratedCcFilesInfo].files)

    for attr_name in dir(ctx.rule.attr):
        attr_val = getattr(ctx.rule.attr, attr_name, None)
        if type(attr_val) == "list":
            for dep in attr_val:
                _collect(dep)
        elif type(attr_val) == "Target":
            _collect(attr_val)

    files = depset(direct, transitive = transitive)
    return [
        _GeneratedCcFilesInfo(files = files),
        OutputGroupInfo(compile_commands_generated_files = files),
    ]

generated_cc_files_aspect = aspect(
    implementation = _generated_cc_files_aspect_impl,
    attr_aspects = ["*"],
)
