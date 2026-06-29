#include <csignal>
#include <iostream>
#include <string>

#include "Poco/Net/HTTPServer.h"
#include "Poco/Net/HTTPServerParams.h"
#include "Poco/Net/ServerSocket.h"
#include "absl/flags/flag.h"
#include "absl/flags/parse.h"
#include "cpp/bin/echo_server/config.h"
#include "cpp/bin/echo_server/handlers.h"

ABSL_FLAG(std::string, config, "config.json", "Config file");

namespace {

void wait_for_termination() {
  sigset_t signals;
  sigemptyset(&signals);
  sigaddset(&signals, SIGINT);
  sigaddset(&signals, SIGTERM);
  sigprocmask(SIG_BLOCK, &signals, nullptr);

  int received_signal = 0;
  sigwait(&signals, &received_signal);
}

}  // namespace

int main(int argc, char** argv) {
  absl::ParseCommandLine(argc, argv);

  const Config config = load_config(absl::GetFlag(FLAGS_config));

  const Poco::Net::ServerSocket socket(static_cast<Poco::UInt16>(config.port));
  Poco::Net::HTTPServer server(new_echo_request_handler_factory(), socket, new Poco::Net::HTTPServerParams);

  std::cout << "starting server on port " << config.port << "\n";
  server.start();

  wait_for_termination();

  server.stop();
  return 0;
}
