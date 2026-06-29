#pragma once

#include <string>
#include <utility>
#include <vector>

#include "Poco/Net/HTTPRequestHandlerFactory.h"

std::string format_headers(std::vector<std::pair<std::string, std::string>> headers);

Poco::Net::HTTPRequestHandlerFactory* new_echo_request_handler_factory();
