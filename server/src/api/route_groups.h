#pragma once

// Registration functions of the individual route files (internal to api/).

#include <memory>

namespace tempo {
namespace storage {
class Store;
}
namespace events {
class EventHub;
}

namespace api {

struct ServerOptions;

void registerServerRoutes(const ServerOptions& options, std::shared_ptr<storage::Store> store,
                          std::shared_ptr<events::EventHub> hub);
void registerCompetitionRoutes(std::shared_ptr<storage::Store> store);
void registerDisciplineRoutes(std::shared_ptr<storage::Store> store);
void registerClubRoutes(std::shared_ptr<storage::Store> store);
void registerParticipantRoutes(std::shared_ptr<storage::Store> store);
void registerHeatRoutes(std::shared_ptr<storage::Store> store);
void registerResultRoutes(std::shared_ptr<storage::Store> store);

}  // namespace api
}  // namespace tempo
