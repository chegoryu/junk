#include "cpp/bin/echo_server/handlers.h"

#include <algorithm>
#include <cctype>
#include <ostream>
#include <string>
#include <utility>
#include <vector>

#include "Poco/Net/HTTPRequestHandler.h"
#include "Poco/Net/HTTPResponse.h"
#include "Poco/Net/HTTPServerRequest.h"
#include "Poco/Net/HTTPServerResponse.h"
#include "cpp/lib/build_info/build_info.h"

namespace {

std::string to_lower(std::string value) {
  std::transform(value.begin(), value.end(), value.begin(), [](char c) {
    return static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
  });
  return value;
}

bool header_less(const std::pair<std::string, std::string>& lhs, const std::pair<std::string, std::string>& rhs) {
  const std::string lhs_name = to_lower(lhs.first);
  const std::string rhs_name = to_lower(rhs.first);
  if (lhs_name != rhs_name) {
    return lhs_name < rhs_name;
  }
  return lhs.second < rhs.second;
}

class EchoRequestHandler : public Poco::Net::HTTPRequestHandler {
public:
  void handleRequest(Poco::Net::HTTPServerRequest& request, Poco::Net::HTTPServerResponse& response) override {
    response.setContentType("text/plain");

    const std::string& path = request.getURI();
    if (path == "/ping") {
      response.send() << "pong\n";
    } else if (path == "/version") {
      response.send() << program_version() << "\n";
    } else if (path == "/headers") {
      std::vector<std::pair<std::string, std::string>> headers(request.begin(), request.end());
      response.send() << format_headers(std::move(headers));
    } else {
      response.setStatus(Poco::Net::HTTPResponse::HTTP_NOT_FOUND);
      response.send();
    }
  }
};

class EchoRequestHandlerFactory : public Poco::Net::HTTPRequestHandlerFactory {
public:
  Poco::Net::HTTPRequestHandler* createRequestHandler(const Poco::Net::HTTPServerRequest& /*request*/) override {
    return new EchoRequestHandler;
  }
};

}  // namespace

std::string format_headers(std::vector<std::pair<std::string, std::string>> headers) {
  std::sort(headers.begin(), headers.end(), header_less);

  std::string result;
  for (const auto& [name, value] : headers) {
    result += to_lower(name);
    result += ": ";
    result += value;
    result += "\n";
  }
  return result;
}

Poco::Net::HTTPRequestHandlerFactory* new_echo_request_handler_factory() {
  return new EchoRequestHandlerFactory;
}
