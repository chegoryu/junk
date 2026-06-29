#include "cpp/lib/program_version/program_version.h"

#include <gtest/gtest.h>

TEST(GetProgramVersion, Basic) {
  EXPECT_EQ(get_program_version("unknown"), "unknown");
  EXPECT_EQ(get_program_version("random"), "random");

  EXPECT_EQ(get_program_version("heads/main/something"), "main/something");
  EXPECT_EQ(get_program_version("remotes/main/something"), "main/something");
  EXPECT_EQ(get_program_version("tags/v1.0.0/something"), "v1.0.0/something");

  EXPECT_EQ(
      get_program_version("heads/tags/remotes/tags/heads/v1.0.0/something"), "tags/remotes/tags/heads/v1.0.0/something"
  );
  EXPECT_EQ(
      get_program_version("tags/heads/remotes/heads/tags/v1.0.0/something"), "heads/remotes/heads/tags/v1.0.0/something"
  );
  EXPECT_EQ(
      get_program_version("remotes/heads/tags/heads/remotes/v1.0.0/something"),
      "heads/tags/heads/remotes/v1.0.0/something"
  );

  EXPECT_EQ(get_program_version("main-dirty"), "main-modified");
  EXPECT_EQ(get_program_version("main-dirty-x"), "main-dirty-x");
  EXPECT_EQ(get_program_version("heads/main-dirty"), "main-modified");
}
