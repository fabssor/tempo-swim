#include "api/http_util.h"

#include <charconv>

namespace tempo::api {

std::optional<std::int64_t> parseNonNegative(const std::string& text)
{
    std::int64_t value = 0;
    const auto* end = text.data() + text.size();
    auto [ptr, ec] = std::from_chars(text.data(), end, value);
    if (text.empty() || ec != std::errc() || ptr != end || value < 0) {
        return std::nullopt;
    }
    return value;
}

std::int64_t parseId(const std::string& text)
{
    auto id = parseNonNegative(text);
    if (!id) {
        throw NotFoundError("no entity with id '" + text + "'");
    }
    return *id;
}

HttpResponsePtr jsonResponse(const google::protobuf::Message& message, drogon::HttpStatusCode status)
{
    auto response = drogon::HttpResponse::newHttpResponse();
    response->setStatusCode(status);
    response->setContentTypeCode(drogon::CT_APPLICATION_JSON);
    response->setBody(toJson(message));
    return response;
}

HttpResponsePtr emptyResponse(drogon::HttpStatusCode status)
{
    auto response = drogon::HttpResponse::newHttpResponse();
    response->setStatusCode(status);
    return response;
}

HttpResponsePtr errorResponse(drogon::HttpStatusCode status, std::string code, std::string message)
{
    v1::ErrorResponse error;
    error.set_code(std::move(code));
    error.set_message(std::move(message));
    return jsonResponse(error, status);
}

storage::ChangeContext changeContext(const HttpRequestPtr& request)
{
    const auto ip = request->peerAddr().toIp();
    const auto& name = request->getHeader("x-client-name");
    return {name.empty() ? ip : name + " (" + ip + ")"};
}

}  // namespace tempo::api
