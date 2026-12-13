// Clubs: listed and created under their competition, edited by id.

#include "api/http_util.h"
#include "api/route_groups.h"

namespace tempo::api {

void registerClubRoutes(std::shared_ptr<storage::Store> store)
{
    auto& app = drogon::app();

    app.registerHandler(
        "/api/v1/competitions/{id}/clubs",
        [store](const HttpRequestPtr&, Callback&& callback, const std::string& idText) {
            respond(callback, [&] {
                v1::ClubList list;
                for (auto& club : store->listClubs(parseId(idText))) {
                    *list.add_clubs() = std::move(club);
                }
                return jsonResponse(list);
            });
        },
        {drogon::Get});

    app.registerHandler(
        "/api/v1/competitions/{id}/clubs",
        [store](const HttpRequestPtr& request, Callback&& callback, const std::string& idText) {
            auto body = parseBody<v1::CreateClubRequest>(request, callback);
            if (!body) {
                return;
            }
            respond(callback, [&] {
                return jsonResponse(store->createClub(parseId(idText), *body, changeContext(request)),
                                    drogon::k201Created);
            });
        },
        {drogon::Post});

    app.registerHandler(
        "/api/v1/clubs/{id}",
        [store](const HttpRequestPtr& request, Callback&& callback, const std::string& idText) {
            auto body = parseBody<v1::UpdateClubRequest>(request, callback);
            if (!body) {
                return;
            }
            respond(callback,
                    [&] { return jsonResponse(store->updateClub(parseId(idText), *body, changeContext(request))); });
        },
        {drogon::Put});

    app.registerHandler(
        "/api/v1/clubs/{id}",
        [store](const HttpRequestPtr& request, Callback&& callback, const std::string& idText) {
            respond(callback, [&] {
                store->deleteClub(parseId(idText), changeContext(request));
                return emptyResponse();
            });
        },
        {drogon::Delete});
}

}  // namespace tempo::api
