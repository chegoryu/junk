#pragma once

#include <string>

struct Config {
  int port = 0;
};

Config load_config(const std::string& config_path);
