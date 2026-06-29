#include "cpp/lib/build_info/build_info.h"

#include <gtest/gtest.h>

TEST(BuildInfo, ProgramVersionNotEmpty) {
  EXPECT_FALSE(program_version().empty());
}
