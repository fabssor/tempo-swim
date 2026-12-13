// The helpers the routes share: ids from the path, error mapping, request
// bodies and responses. No server is started.

#include "api/http_util.h"

#include <drogon/drogon_test.h>
#include <trantor/utils/Logger.h>

#include <cstdint>
#include <cstdio>
#include <limits>
#include <stdexcept>
#include <string>

using namespace tempo::api;
using tempo::NotFoundError;
using tempo::ValidationError;
namespace v1 = tempo::v1;

namespace {

// Collects the log while it lives; afterwards the log goes to stdout again.
class CapturedLog {
public:
    CapturedLog()
    {
        trantor::Logger::setOutputFunction([this](const char* msg, std::uint64_t len) { text.append(msg, len); },
                                           [] {});
    }
    ~CapturedLog()
    {
        trantor::Logger::setOutputFunction(
            [](const char* msg, std::uint64_t len) { std::fwrite(msg, 1, static_cast<std::size_t>(len), stdout); },
            [] { std::fflush(stdout); });
    }
    CapturedLog(const CapturedLog&) = delete;
    CapturedLog& operator=(const CapturedLog&) = delete;

    std::string text;
};

// The response respond() sends for `handler`.
template <typename Handler>
HttpResponsePtr responseOf(Handler&& handler)
{
    HttpResponsePtr response;
    respond([&](const HttpResponsePtr& r) { response = r; }, std::forward<Handler>(handler));
    return response;
}

v1::ErrorResponse errorOf(const HttpResponsePtr& response)
{
    v1::ErrorResponse error;
    tempo::fromJson(response->body(), error);
    return error;
}

}  // namespace

DROGON_TEST(PathIdsAreNonNegativeDecimalNumbers)
{
    CHECK(parseNonNegative("0") == 0);
    CHECK(parseNonNegative("42") == 42);
    CHECK(parseNonNegative("007") == 7);
    CHECK(parseNonNegative("9223372036854775807") == std::numeric_limits<std::int64_t>::max());
    for (const auto* invalid :
         {"", "-1", "+1", " 1", "1 ", "1a", "0x10", "1.0", "1e3", "9223372036854775808", "abc"}) {
        CHECK(parseNonNegative(invalid) == std::nullopt);
    }

    // No entity has an id that is not a number.
    CHECK(parseId("12") == 12);
    CHECK_THROWS_AS(parseId("abc"), NotFoundError);
    CHECK_THROWS_AS(parseId("-3"), NotFoundError);
}

DROGON_TEST(ExceptionsBecomeErrorResponses)
{
    const auto created = responseOf([] { return jsonResponse(v1::Club(), drogon::k201Created); });
    CHECK(created->statusCode() == drogon::k201Created);

    const auto invalid = responseOf([]() -> HttpResponsePtr { throw ValidationError("name must not be empty"); });
    CHECK(invalid->statusCode() == drogon::k400BadRequest);
    CHECK(errorOf(invalid).code() == "invalid_argument");
    CHECK(errorOf(invalid).message() == "name must not be empty");

    const auto missing = responseOf([]() -> HttpResponsePtr { throw NotFoundError("competition 9 not found"); });
    CHECK(missing->statusCode() == drogon::k404NotFound);
    CHECK(errorOf(missing).code() == "not_found");
    CHECK(errorOf(missing).message() == "competition 9 not found");

    // Anything else is a server error, and logged.
    CapturedLog log;
    const auto failed = responseOf([]() -> HttpResponsePtr { throw std::runtime_error("disk I/O error"); });
    CHECK(failed->statusCode() == drogon::k500InternalServerError);
    CHECK(errorOf(failed).code() == "internal");
    CHECK(log.text.find("disk I/O error") != std::string::npos);
}

DROGON_TEST(RequestBodiesAreProto3Json)
{
    HttpResponsePtr response;
    const Callback callback = [&](const HttpResponsePtr& r) { response = r; };
    auto request = drogon::HttpRequest::newHttpRequest();

    // Fields this server does not know are ignored (newer clients).
    request->setBody(R"({"name":"Sharks","colour":"blue"})");
    const auto club = parseBody<v1::CreateClubRequest>(request, callback);
    REQUIRE(club.has_value());
    CHECK(club->name() == "Sharks");
    CHECK(response == nullptr);

    for (const auto* invalid : {"", "{not json", "[]", R"({"name":["Sharks"]})"}) {
        response = nullptr;
        request->setBody(invalid);
        CHECK(!parseBody<v1::CreateClubRequest>(request, callback).has_value());
        REQUIRE(response != nullptr);
        CHECK(response->statusCode() == drogon::k400BadRequest);
        CHECK(errorOf(response).code() == "invalid_json");
        CHECK(!errorOf(response).message().empty());
    }
}

DROGON_TEST(ResponsesAreJson)
{
    v1::Club club;
    club.set_id(3);
    club.set_name("Sharks");
    const auto ok = jsonResponse(club);
    CHECK(ok->statusCode() == drogon::k200OK);
    CHECK(ok->contentType() == drogon::CT_APPLICATION_JSON);
    CHECK(std::string(ok->body()) == tempo::toJson(club));

    const auto error = errorResponse(drogon::k409Conflict, "conflict", "already there");
    CHECK(error->statusCode() == drogon::k409Conflict);
    CHECK(error->contentType() == drogon::CT_APPLICATION_JSON);
    CHECK(errorOf(error).code() == "conflict");
    CHECK(errorOf(error).message() == "already there");

    const auto empty = emptyResponse();
    CHECK(empty->statusCode() == drogon::k204NoContent);
    CHECK(empty->body().empty());
}

DROGON_TEST(TheAuditLogNamesTheClient)
{
    auto request = drogon::HttpRequest::newHttpRequest();
    const auto address = changeContext(request).client;
    CHECK(!address.empty());
    CHECK(address.find('(') == std::string::npos);

    request->addHeader("X-Client-Name", "Laptop");
    CHECK(changeContext(request).client == "Laptop (" + address + ")");
}
