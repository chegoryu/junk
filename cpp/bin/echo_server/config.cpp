#include "cpp/bin/echo_server/config.h"

#include <fstream>
#include <stdexcept>
#include <string>

#include "nlohmann/json.hpp"

Config load_config(const std::string& config_path) {
  std::ifstream config_file(config_path);
  if (!config_file.is_open()) {
    throw std::runtime_error("Failed to open config file: " + config_path);
  }

  const nlohmann::json config_json = nlohmann::json::parse(config_file);

  Config config;
  config.port = config_json.at("port").get<int>();
  return config;
}
