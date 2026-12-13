#pragma once

#include <memory>
#include <string>

namespace tempo {
namespace storage {
class Store;
}
namespace events {
class EventHub;
}

namespace api {

struct ServerOptions {
    std::string serverName;
};

// Registers all REST and SSE endpoints (under /api/v1) with drogon::app().
void registerRoutes(const ServerOptions& options, std::shared_ptr<storage::Store> store,
                    std::shared_ptr<events::EventHub> hub);

}  // namespace api
}  // namespace tempo
