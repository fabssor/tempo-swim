#include "api/routes.h"

#include "api/http_util.h"
#include "api/route_groups.h"

namespace tempo::api {

void registerRoutes(const ServerOptions& options, std::shared_ptr<storage::Store> store,
                    std::shared_ptr<events::EventHub> hub)
{
    registerServerRoutes(options, store, hub);
    registerCompetitionRoutes(store);
    registerDisciplineRoutes(store);
    registerClubRoutes(store);
    registerParticipantRoutes(store);
    registerHeatRoutes(store);
    registerResultRoutes(store);

    // Clients recognize an outdated server by this exact message (see
    // ErrorResponse in api.proto); keep it unchanged.
    drogon::app().setCustom404Page(errorResponse(drogon::k404NotFound, "not_found", "unknown endpoint"));
}

}  // namespace tempo::api
