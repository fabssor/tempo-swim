// Participants and their registrations: listed, created and imported under
// their competition, edited by id.

#include "api/http_util.h"
#include "api/route_groups.h"

namespace tempo::api {

void registerParticipantRoutes(std::shared_ptr<storage::Store> store)
{
    auto& app = drogon::app();

    app.registerHandler(
        "/api/v1/competitions/{id}/participants",
        [store](const HttpRequestPtr&, Callback&& callback, const std::string& idText) {
            respond(callback, [&] {
                v1::ParticipantList list;
                for (auto& participant : store->listParticipants(parseId(idText))) {
                    *list.add_participants() = std::move(participant);
                }
                return jsonResponse(list);
            });
        },
        {drogon::Get});

    app.registerHandler(
        "/api/v1/competitions/{id}/participants",
        [store](const HttpRequestPtr& request, Callback&& callback, const std::string& idText) {
            respondToBody<v1::CreateParticipantRequest>(request, callback, [&](const auto& body) {
                return jsonResponse(store->createParticipant(parseId(idText), body, changeContext(request)),
                                    drogon::k201Created);
            });
        },
        {drogon::Post});

    app.registerHandler(
        "/api/v1/competitions/{id}/participant-import",
        [store](const HttpRequestPtr& request, Callback&& callback, const std::string& idText) {
            respondToBody<v1::ImportParticipantsRequest>(request, callback, [&](const auto& body) {
                return jsonResponse(store->importParticipants(parseId(idText), body, changeContext(request)));
            });
        },
        {drogon::Post});

    app.registerHandler(
        "/api/v1/participants/{id}",
        [store](const HttpRequestPtr& request, Callback&& callback, const std::string& idText) {
            respondToBody<v1::UpdateParticipantRequest>(request, callback, [&](const auto& body) {
                return jsonResponse(store->updateParticipant(parseId(idText), body, changeContext(request)));
            });
        },
        {drogon::Put});

    app.registerHandler(
        "/api/v1/participants/{id}",
        [store](const HttpRequestPtr& request, Callback&& callback, const std::string& idText) {
            respond(callback, [&] {
                store->deleteParticipant(parseId(idText), changeContext(request));
                return emptyResponse();
            });
        },
        {drogon::Delete});

    app.registerHandler(
        "/api/v1/participants/{id}/disciplines",
        [store](const HttpRequestPtr& request, Callback&& callback, const std::string& idText) {
            respondToBody<v1::SetRegistrationsRequest>(request, callback, [&](const auto& body) {
                return jsonResponse(store->setRegistrations(parseId(idText), body, changeContext(request)));
            });
        },
        {drogon::Put});
}

}  // namespace tempo::api
