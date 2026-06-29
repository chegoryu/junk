from py.lib.build_info.build_info import PROGRAM_VERSION


def test_program_version_not_empty() -> None:
    assert PROGRAM_VERSION != ""
