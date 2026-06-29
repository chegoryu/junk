def get_program_version(git_describe: str) -> str:
    program_version = git_describe

    for prefix in ("heads/", "remotes/", "tags/"):
        if program_version.startswith(prefix):
            program_version = program_version[len(prefix) :]
            break

    if program_version.endswith("-dirty"):
        program_version = program_version[: -len("-dirty")] + "-modified"

    return program_version
