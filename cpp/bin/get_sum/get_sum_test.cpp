#include "cpp/bin/get_sum/get_sum.h"

#include <gtest/gtest.h>

TEST(GetSum, Basic) {
  EXPECT_EQ(get_sum(0, 0), 0);
  EXPECT_EQ(get_sum(1, 2), 3);
  EXPECT_EQ(get_sum(-7, 11), 4);
  EXPECT_EQ(get_sum(-5, -1), -6);
  EXPECT_EQ(get_sum(234, 434), 668);
}
