// /api/v1/competitions...

#include "api/http_util.h"
#include "api/route_groups.h"

namespace tempo::api {

void registerCompetitionRoutes(std::shared_ptr<storage::Store> store)
{
    auto& app = drogon::app();

    app.registerHandler(
        "/api/v1/competitions",
        [store](const HttpRequestPtr&, Callback&& callback) {
            respond(callback, [&] {
                v1::CompetitionList list;
                for (auto& competition : store->listCompetitions()) {
                    *list.add_competitions() = std::move(competition);
                }
                return jsonResponse(list);
            });
        },
        {drogon::Get});

    app.registerHandler(
        "/api/v1/competitions",
        [store](const HttpRequestPtr& request, Callback&& callback) {
            respondToBody<v1::CreateCompetitionRequest>(request, callback, [&](const auto& body) {
                return jsonResponse(store->createCompetition(body, changeContext(request)), drogon::k201Created);
            });
        },
        {drogon::Post});

    app.registerHandler(
        "/api/v1/competitions/{id}",
        [store](const HttpRequestPtr&, Callback&& callback, const std::string& idText) {
            respond(callback, [&] { return jsonResponse(store->getCompetitionDetails(parseId(idText))); });
        },
        {drogon::Get});

    app.registerHandler(
        "/api/v1/competitions/{id}",
        [store](const HttpRequestPtr& request, Callback&& callback, const std::string& idText) {
            respondToBody<v1::UpdateCompetitionRequest>(request, callback, [&](const auto& body) {
                return jsonResponse(store->updateCompetition(parseId(idText), body, changeContext(request)));
            });
        },
        {drogon::Put});

    app.registerHandler(
        "/api/v1/competitions/{id}",
        [store](const HttpRequestPtr& request, Callback&& callback, const std::string& idText) {
            respond(callback, [&] {
                store->deleteCompetition(parseId(idText), changeContext(request));
                return emptyResponse();
            });
        },
        {drogon::Delete});

    app.registerHandler(
        "/api/v1/competitions/{id}/age-groups",
        [store](const HttpRequestPtr& request, Callback&& callback, const std::string& idText) {
            respondToBody<v1::SetAgeGroupsRequest>(request, callback, [&](const auto& body) {
                return jsonResponse(store->setAgeGroups(parseId(idText), body, changeContext(request)));
            });
        },
        {drogon::Put});

    app.registerHandler(
        "/api/v1/competitions/{id}/started",
        [store](const HttpRequestPtr& request, Callback&& callback, const std::string& idText) {
            respondToBody<v1::SetStartedRequest>(request, callback, [&](const auto& body) {
                return jsonResponse(store->setStarted(parseId(idText), body, changeContext(request)));
            });
        },
        {drogon::Put});
}

}  // namespace tempo::api
