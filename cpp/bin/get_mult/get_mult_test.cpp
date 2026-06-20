#include "cpp/bin/get_mult/get_mult.h"

#include <gtest/gtest.h>

TEST(GetMult, Basic) {
  EXPECT_EQ(get_mult(0, 0), 0);
  EXPECT_EQ(get_mult(1, 2), 2);
  EXPECT_EQ(get_mult(-7, 11), -77);
  EXPECT_EQ(get_mult(-5, -1), 5);
  EXPECT_EQ(get_mult(234, 434), 101556);
}
