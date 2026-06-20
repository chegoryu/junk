#include <iostream>

#include "absl/flags/flag.h"
#include "absl/flags/parse.h"
#include "cpp/bin/get_mult/get_mult.h"

ABSL_FLAG(int, a, 0, "First operand.");
ABSL_FLAG(int, b, 0, "Second operand.");

int main(int argc, char** argv) {
  absl::ParseCommandLine(argc, argv);
  std::cout << "Mult: " << get_mult(absl::GetFlag(FLAGS_a), absl::GetFlag(FLAGS_b)) << "\n";
  return 0;
}
