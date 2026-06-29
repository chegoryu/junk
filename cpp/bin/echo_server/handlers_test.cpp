#include "cpp/bin/echo_server/handlers.h"

#include <gtest/gtest.h>

TEST(FormatHeaders, Empty) {
  EXPECT_EQ(format_headers({}), "");
}

TEST(FormatHeaders, Single) {
  EXPECT_EQ(format_headers({{"Header", "Value"}}), "header: Value\n");
}

TEST(FormatHeaders, SameNameSortedByValue) {
  EXPECT_EQ(
      format_headers({{"Header", "Value2"}, {"Header", "Value1"}, {"Header", "Value3"}}),
      "header: Value1\nheader: Value2\nheader: Value3\n"
  );
}

TEST(FormatHeaders, NameCaseInsensitiveThenValue) {
  EXPECT_EQ(
      format_headers({
          {"Header2", "Header2Value2"},
          {"Header2", "Header2Value1"},
          {"Header2", "Header2Value3"},
          {"Header1", "Header1Value2"},
          {"Header1", "Header1Value1"},
          {"ZYXLastHeader", "AAFirstValue"},
          {"OtherHeader", "SomeValue"},
      }),
      "header1: Header1Value1\n"
      "header1: Header1Value2\n"
      "header2: Header2Value1\n"
      "header2: Header2Value2\n"
      "header2: Header2Value3\n"
      "otherheader: SomeValue\n"
      "zyxlastheader: AAFirstValue\n"
  );
}

TEST(FormatHeaders, Host) {
  EXPECT_EQ(format_headers({{"host", "somehost.com:1234"}}), "host: somehost.com:1234\n");
}

TEST(FormatHeaders, DifferentNames) {
  EXPECT_EQ(
      format_headers({
          {"aHeader", "aHeaderValue"},
          {"BHeader", "BHeaderValue"},
          {"cHeader", "cHeaderValue"},
          {"DHeader", "DHeaderValue"},
      }),
      "aheader: aHeaderValue\n"
      "bheader: BHeaderValue\n"
      "cheader: cHeaderValue\n"
      "dheader: DHeaderValue\n"
  );
}

TEST(FormatHeaders, SameNameValuesByteOrder) {
  EXPECT_EQ(
      format_headers({
          {"Header", "aHeaderValue"},
          {"Header", "BHeaderValue"},
          {"Header", "cHeaderValue"},
          {"Header", "DHeaderValue"},
      }),
      "header: BHeaderValue\n"
      "header: DHeaderValue\n"
      "header: aHeaderValue\n"
      "header: cHeaderValue\n"
  );
}
