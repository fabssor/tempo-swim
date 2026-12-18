// GET /api/v1/info, GET /api/v1/connections and the live event stream GET /api/v1/events.

#include "api/http_util.h"
#include "api/route_groups.h"
#include "api/routes.h"
#include "events/event_hub.h"

namespace tempo::api {

namespace {

class StreamSink : public events::EventSink {
public:
    explicit StreamSink(drogon::ResponseStreamPtr stream) : stream_(std::move(stream)) {}
    bool send(const std::string& data) override { return stream_ && stream_->send(data); }
    void close() override
    {
        if (stream_) {
            stream_->close();
        }
    }

private:
    drogon::ResponseStreamPtr stream_;
};

}  // namespace

void registerServerRoutes(const ServerOptions& options, std::shared_ptr<storage::Store> store,
                          std::shared_ptr<events::EventHub> hub)
{
    auto& app = drogon::app();

    app.registerHandler(
        "/api/v1/info",
        [options, store, hub](const HttpRequestPtr&, Callback&& callback) {
            respond(callback, [&] {
                v1::ServerInfo info;
                info.set_server_name(options.serverName);
                info.set_version(TEMPO_SERVER_VERSION);
                info.set_instance_id(hub->instanceId());
                info.set_revision(store->revision());
                return jsonResponse(info);
            });
        },
        {drogon::Get});

    app.registerHandler(
        "/api/v1/connections",
        [hub](const HttpRequestPtr&, Callback&& callback) {
            respond(callback, [&] {
                v1::ConnectionCount count;
                count.set_count(static_cast<int>(hub->subscriberCount()));
                return jsonResponse(count);
            });
        },
        {drogon::Get});

    // Server-sent events. Resume with the Last-Event-ID header or ?since=<revision>.
    app.registerHandler(
        "/api/v1/events",
        [hub](const HttpRequestPtr& request, Callback&& callback) {
            auto since = request->getHeader("last-event-id");
            if (since.empty()) {
                since = request->getParameter("since");
            }
            std::optional<std::int64_t> lastSeen;
            if (!since.empty()) {
                lastSeen = parseNonNegative(since);
                if (!lastSeen) {
                    callback(errorResponse(drogon::k400BadRequest, "invalid_argument", "invalid revision: " + since));
                    return;
                }
            }

            auto response = drogon::HttpResponse::newAsyncStreamResponse(
                [hub, lastSeen](drogon::ResponseStreamPtr stream) {
                    hub->subscribe(std::make_unique<StreamSink>(std::move(stream)), lastSeen);
                },
                /*disableKickoffTimeout=*/true);
            response->setContentTypeString("text/event-stream");
            response->addHeader("Cache-Control", "no-cache");
            callback(response);
        },
        {drogon::Get});
}

}  // namespace tempo::api
