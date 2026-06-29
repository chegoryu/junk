#include "cpp/lib/program_version/program_version.h"

#include <string>
#include <string_view>

std::string get_program_version(std::string_view git_describe) {
  std::string program_version(git_describe);

  for (std::string_view prefix : {"heads/", "remotes/", "tags/"}) {
    if (program_version.starts_with(prefix)) {
      program_version = program_version.substr(prefix.size());
      break;
    }
  }

  constexpr std::string_view kDirtySuffix = "-dirty";
  if (program_version.ends_with(kDirtySuffix)) {
    program_version.resize(program_version.size() - kDirtySuffix.size());
    program_version += "-modified";
  }

  return program_version;
}
