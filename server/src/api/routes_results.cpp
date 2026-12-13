// Results: listed per competition, entered and cleared per participant and
// discipline.

#include "api/http_util.h"
#include "api/route_groups.h"

namespace tempo::api {

void registerResultRoutes(std::shared_ptr<storage::Store> store)
{
    auto& app = drogon::app();

    app.registerHandler(
        "/api/v1/competitions/{id}/results",
        [store](const HttpRequestPtr&, Callback&& callback, const std::string& idText) {
            respond(callback, [&] { return jsonResponse(store->listResults(parseId(idText))); });
        },
        {drogon::Get});

    app.registerHandler(
        "/api/v1/disciplines/{id}/results/{participant}",
        [store](const HttpRequestPtr& request, Callback&& callback, const std::string& idText,
                const std::string& participantText) {
            auto body = parseBody<v1::SetResultRequest>(request, callback);
            if (!body) {
                return;
            }
            respond(callback, [&] {
                return jsonResponse(store->setResult(parseId(idText), parseId(participantText), *body,
                                                     changeContext(request)));
            });
        },
        {drogon::Put});

    app.registerHandler(
        "/api/v1/disciplines/{id}/results/{participant}",
        [store](const HttpRequestPtr& request, Callback&& callback, const std::string& idText,
                const std::string& participantText) {
            respond(callback, [&] {
                store->deleteResult(parseId(idText), parseId(participantText), changeContext(request));
                return emptyResponse();
            });
        },
        {drogon::Delete});
}

}  // namespace tempo::api
