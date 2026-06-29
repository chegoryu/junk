#pragma once

#include <string>
#include <string_view>

std::string get_program_version(std::string_view git_describe);
