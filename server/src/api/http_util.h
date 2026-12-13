#pragma once

// Helpers shared by the route files.

#include "common/errors.h"
#include "common/proto_json.h"
#include "storage/store.h"

#include <drogon/drogon.h>

#include <functional>
#include <optional>
#include <string>

namespace tempo::api {

using drogon::HttpRequestPtr;
using drogon::HttpResponsePtr;
using Callback = std::function<void(const HttpResponsePtr&)>;

HttpResponsePtr jsonResponse(const google::protobuf::Message& message,
                             drogon::HttpStatusCode status = drogon::k200OK);
HttpResponsePtr emptyResponse(drogon::HttpStatusCode status = drogon::k204NoContent);
HttpResponsePtr errorResponse(drogon::HttpStatusCode status, std::string code, std::string message);

// Identifies the client in the audit log: "<X-Client-Name> (<ip>)".
storage::ChangeContext changeContext(const HttpRequestPtr& request);

// Parses a non-negative integer; nullopt if `text` is not exactly one.
std::optional<std::int64_t> parseNonNegative(const std::string& text);

// Parses an id from a URL path; throws NotFoundError if it is not a number
// (no entity can have such an id).
std::int64_t parseId(const std::string& text);

// Runs `handler` and passes the response it returns to `callback`.
// Exceptions become error responses:
// ValidationError -> 400, NotFoundError -> 404, others -> 500.
template <typename Handler>
void respond(const Callback& callback, Handler&& handler)
{
    try {
        callback(handler());
    } catch (const ValidationError& e) {
        callback(errorResponse(drogon::k400BadRequest, "invalid_argument", e.what()));
    } catch (const NotFoundError& e) {
        callback(errorResponse(drogon::k404NotFound, "not_found", e.what()));
    } catch (const std::exception& e) {
        LOG_ERROR << "request failed: " << e.what();
        callback(errorResponse(drogon::k500InternalServerError, "internal", e.what()));
    }
}

// Parses the request body; on failure sends a 400 response and returns nullopt.
template <typename Message>
std::optional<Message> parseBody(const HttpRequestPtr& request, const Callback& callback)
{
    Message message;
    std::string error;
    if (!fromJson(request->body(), message, &error)) {
        callback(errorResponse(drogon::k400BadRequest, "invalid_json", error));
        return std::nullopt;
    }
    return message;
}

// Parses the body (see parseBody), then responds with what `handler` makes of
// it (see respond).
template <typename Message, typename Handler>
void respondToBody(const HttpRequestPtr& request, const Callback& callback, Handler&& handler)
{
    if (const auto body = parseBody<Message>(request, callback)) {
        respond(callback, [&] { return handler(*body); });
    }
}

}  // namespace tempo::api
