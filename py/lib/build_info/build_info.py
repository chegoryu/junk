from py.lib.build_info.git_describe import GIT_DESCRIBE
from py.lib.program_version.program_version import get_program_version

PROGRAM_VERSION: str = get_program_version(GIT_DESCRIBE)
