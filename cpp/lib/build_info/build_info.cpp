#include "cpp/lib/build_info/build_info.h"

#include <string>

#include "cpp/lib/program_version/program_version.h"

#ifndef GIT_DESCRIBE
#define GIT_DESCRIBE "unknown"
#endif

const std::string& program_version() {
  static const std::string kProgramVersion = get_program_version(GIT_DESCRIBE);
  return kProgramVersion;
}
