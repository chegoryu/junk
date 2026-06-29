from py.lib.program_version.program_version import get_program_version


def test_get_program_version() -> None:
    assert get_program_version("unknown") == "unknown"
    assert get_program_version("random") == "random"

    assert get_program_version("heads/main/something") == "main/something"
    assert get_program_version("remotes/main/something") == "main/something"
    assert get_program_version("tags/v1.0.0/something") == "v1.0.0/something"

    assert (
        get_program_version("heads/tags/remotes/tags/heads/v1.0.0/something")
        == "tags/remotes/tags/heads/v1.0.0/something"
    )
    assert (
        get_program_version("tags/heads/remotes/heads/tags/v1.0.0/something")
        == "heads/remotes/heads/tags/v1.0.0/something"
    )
    assert (
        get_program_version("remotes/heads/tags/heads/remotes/v1.0.0/something")
        == "heads/tags/heads/remotes/v1.0.0/something"
    )

    assert get_program_version("main-dirty") == "main-modified"
    assert get_program_version("main-dirty-x") == "main-dirty-x"
    assert get_program_version("heads/main-dirty") == "main-modified"
