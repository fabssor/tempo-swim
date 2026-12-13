// Heats and lanes: listed per competition, seeded and edited per discipline.

#include "api/http_util.h"
#include "api/route_groups.h"

namespace tempo::api {

void registerHeatRoutes(std::shared_ptr<storage::Store> store)
{
    auto& app = drogon::app();

    app.registerHandler(
        "/api/v1/competitions/{id}/heats",
        [store](const HttpRequestPtr&, Callback&& callback, const std::string& idText) {
            respond(callback, [&] { return jsonResponse(store->listHeats(parseId(idText))); });
        },
        {drogon::Get});

    app.registerHandler(
        "/api/v1/disciplines/{id}/heats/seed",
        [store](const HttpRequestPtr& request, Callback&& callback, const std::string& idText) {
            // SeedHeatsRequest has no fields yet; an empty body is fine.
            respond(callback, [&] { return jsonResponse(store->seedHeats(parseId(idText), changeContext(request))); });
        },
        {drogon::Post});

    app.registerHandler(
        "/api/v1/disciplines/{id}/heats",
        [store](const HttpRequestPtr& request, Callback&& callback, const std::string& idText) {
            auto body = parseBody<v1::SetHeatsRequest>(request, callback);
            if (!body) {
                return;
            }
            respond(callback, [&] {
                return jsonResponse(store->setHeats(parseId(idText), *body, changeContext(request)));
            });
        },
        {drogon::Put});
}

}  // namespace tempo::api
