"""Aspect that emits per-target compile_commands.json fragments for C/C++ targets."""

load("@rules_cc//cc:action_names.bzl", "ACTION_NAMES")
load("@rules_cc//cc:find_cc_toolchain.bzl", "find_cc_toolchain", "use_cc_toolchain")
load("@rules_cc//cc/common:cc_common.bzl", "cc_common")
load("@rules_cc//cc/common:cc_info.bzl", "CcInfo")

CompileCommandsFragmentInfo = provider(
    doc = "Per-target compile_commands.json fragment emitted by compile_commands_aspect.",
    fields = {
        "fragment": "File of the per-target JSON fragment, or None for targets without sources/headers.",
        "headers": "depset of all headers visible to the target's own sources, including implementation_deps.",
    },
)

_C_EXTENSIONS = ["c"]
_CPP_EXTENSIONS = ["cc", "cpp", "cxx", "c++", "C"]
_HEADER_EXTENSIONS = ["h", "hh", "hpp", "hxx", "h++", "H", "inc", "inl", "ipp", "tpp"]

def _action_name_for(file):
    if file.extension in _C_EXTENSIONS:
        return ACTION_NAMES.c_compile
    return ACTION_NAMES.cpp_compile

def _is_cc_source(file):
    return file.extension in _C_EXTENSIONS or file.extension in _CPP_EXTENSIONS

def _is_cc_header(file):
    return file.extension in _HEADER_EXTENSIONS

def _collect_sources_from_srcs(ctx):
    sources = []
    srcs_attr = getattr(ctx.rule.attr, "srcs", None)

    if srcs_attr == None:
        return sources

    for src_target in srcs_attr:
        for f in src_target.files.to_list():
            if _is_cc_source(f):
                sources.append(f)

    return sources

def _collect_sources_from_actions(target):
    sources = []
    seen = {}
    for action in target.actions:
        if action.mnemonic != ACTION_NAMES.cpp_compile:
            continue

        for f in action.inputs.to_list():
            if not _is_cc_source(f):
                continue
            if f.path in seen:
                break
            seen[f.path] = True
            sources.append(f)
            break

    return sources

def _collect_sources(ctx, target):
    sources = _collect_sources_from_srcs(ctx)
    if sources:
        return sources

    return _collect_sources_from_actions(target)

def _collect_headers(ctx):
    headers = []
    for attr_name in ("hdrs", "textual_hdrs"):
        attr_val = getattr(ctx.rule.attr, attr_name, None)
        if attr_val == None:
            continue

        for hdr_target in attr_val:
            for f in hdr_target.files.to_list():
                if _is_cc_header(f):
                    headers.append(f)

    return headers

def _build_argv_prefix(action_name, sample_path, feature_configuration, cc_toolchain, compilation_context, user_copts):
    external_include_paths = compilation_context.external_includes.to_list() if hasattr(compilation_context, "external_includes") else []

    compile_variables = cc_common.create_compile_variables(
        feature_configuration = feature_configuration,
        cc_toolchain = cc_toolchain,
        user_compile_flags = user_copts,
        source_file = sample_path,
        include_directories = compilation_context.includes,
        quote_include_directories = compilation_context.quote_includes,
        system_include_directories = compilation_context.system_includes,
        framework_include_directories = compilation_context.framework_includes,
        preprocessor_defines = compilation_context.defines,
        variables_extension = {
            "external_include_paths": external_include_paths,
        },
    )
    args = cc_common.get_memory_inefficient_command_line(
        feature_configuration = feature_configuration,
        action_name = action_name,
        variables = compile_variables,
    )
    compiler = cc_common.get_tool_for_action(
        feature_configuration = feature_configuration,
        action_name = action_name,
    )

    if len(args) >= 2 and args[-2] == "-c" and args[-1] == sample_path:
        args = args[:-2]

    return compiler, args

def _compile_time_compilation_context(target, ctx):
    """Like target[CcInfo].compilation_context but also includes implementation_deps."""
    contexts = [target[CcInfo].compilation_context]
    impl_deps = getattr(ctx.rule.attr, "implementation_deps", None)
    if impl_deps:
        for dep in impl_deps:
            if CcInfo in dep:
                contexts.append(dep[CcInfo].compilation_context)
    if len(contexts) == 1:
        return contexts[0]
    return cc_common.merge_compilation_contexts(compilation_contexts = contexts)

def _build_own_fragment(target, ctx):
    if CcInfo not in target:
        return None, None

    sources = _collect_sources(ctx, target)
    headers = _collect_headers(ctx)
    if not sources and not headers:
        return None, None

    cc_toolchain = find_cc_toolchain(ctx, mandatory = False)
    if cc_toolchain == None:
        return None, None

    feature_configuration = cc_common.configure_features(
        ctx = ctx,
        cc_toolchain = cc_toolchain,
        requested_features = ctx.features,
        unsupported_features = ctx.disabled_features,
    )

    compilation_context = _compile_time_compilation_context(target, ctx)
    target_copts = list(getattr(ctx.rule.attr, "copts", []))
    cpp_fragment = ctx.fragments.cpp
    global_copts = cpp_fragment.copts
    global_cxxopts = cpp_fragment.cxxopts
    global_conlyopts = cpp_fragment.conlyopts
    bazel_config = ctx.bin_dir.path

    def _user_flags_for(action_name):
        if action_name == ACTION_NAMES.c_compile:
            return target_copts + global_copts + global_conlyopts
        return target_copts + global_copts + global_cxxopts

    argv_cache = {}

    def _prefix_for(action_name, sample_path):
        cached = argv_cache.get(action_name)
        if cached != None:
            return cached
        result = _build_argv_prefix(
            action_name,
            sample_path,
            feature_configuration,
            cc_toolchain,
            compilation_context,
            _user_flags_for(action_name),
        )
        argv_cache[action_name] = result
        return result

    entries = []

    for src in sources:
        action_name = _action_name_for(src)
        compiler, prefix = _prefix_for(action_name, src.path)
        entries.append(struct(
            file = src.path,
            arguments = [compiler] + prefix + ["-c", src.path],
            directory = "__BAZEL_EXECROOT__",
            _bazel_config = bazel_config,
        ))

    for hdr in headers:
        compiler, prefix = _prefix_for(ACTION_NAMES.cpp_compile, hdr.path)
        entries.append(struct(
            file = hdr.path,
            arguments = [compiler] + prefix + ["-c", hdr.path],
            directory = "__BAZEL_EXECROOT__",
            _bazel_config = bazel_config,
        ))

    fragment = ctx.actions.declare_file(target.label.name + ".compile_commands.json")
    ctx.actions.write(
        output = fragment,
        content = json.encode(entries),
    )
    return fragment, compilation_context.headers

def _compile_commands_aspect_impl(target, ctx):
    own_fragment, headers = _build_own_fragment(target, ctx)
    if own_fragment == None:
        return [CompileCommandsFragmentInfo(fragment = None, headers = depset())]
    return [
        CompileCommandsFragmentInfo(fragment = own_fragment, headers = headers),
        OutputGroupInfo(compile_commands_fragments = depset([own_fragment])),
    ]

compile_commands_aspect = aspect(
    implementation = _compile_commands_aspect_impl,
    fragments = ["cpp"],
    toolchains = use_cc_toolchain(mandatory = False),
    provides = [CompileCommandsFragmentInfo],
)
