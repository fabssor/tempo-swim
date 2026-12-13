// Disciplines: created and ordered under their competition, edited by id.

#include "api/http_util.h"
#include "api/route_groups.h"

namespace tempo::api {

void registerDisciplineRoutes(std::shared_ptr<storage::Store> store)
{
    auto& app = drogon::app();

    app.registerHandler(
        "/api/v1/competitions/{id}/disciplines",
        [store](const HttpRequestPtr& request, Callback&& callback, const std::string& idText) {
            auto body = parseBody<v1::CreateDisciplineRequest>(request, callback);
            if (!body) {
                return;
            }
            respond(callback, [&] {
                return jsonResponse(store->createDiscipline(parseId(idText), *body, changeContext(request)),
                                    drogon::k201Created);
            });
        },
        {drogon::Post});

    app.registerHandler(
        "/api/v1/competitions/{id}/discipline-order",
        [store](const HttpRequestPtr& request, Callback&& callback, const std::string& idText) {
            auto body = parseBody<v1::SetDisciplineOrderRequest>(request, callback);
            if (!body) {
                return;
            }
            respond(callback, [&] {
                v1::DisciplineList list;
                for (auto& d : store->setDisciplineOrder(parseId(idText), *body, changeContext(request))) {
                    *list.add_disciplines() = std::move(d);
                }
                return jsonResponse(list);
            });
        },
        {drogon::Put});

    app.registerHandler(
        "/api/v1/disciplines/{id}",
        [store](const HttpRequestPtr& request, Callback&& callback, const std::string& idText) {
            auto body = parseBody<v1::UpdateDisciplineRequest>(request, callback);
            if (!body) {
                return;
            }
            respond(callback, [&] { return jsonResponse(store->updateDiscipline(parseId(idText), *body, changeContext(request))); });
        },
        {drogon::Put});

    app.registerHandler(
        "/api/v1/disciplines/{id}",
        [store](const HttpRequestPtr& request, Callback&& callback, const std::string& idText) {
            respond(callback, [&] {
                store->deleteDiscipline(parseId(idText), changeContext(request));
                return emptyResponse();
            });
        },
        {drogon::Delete});
}

}  // namespace tempo::api
