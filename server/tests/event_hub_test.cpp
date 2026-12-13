#include "events/event_hub.h"

#include <drogon/drogon_test.h>

#include <memory>
#include <string>
#include <vector>

using tempo::events::EventHub;
using tempo::events::EventSink;

namespace {

struct Recorded {
    std::vector<std::string> frames;
    bool alive = true;
    bool closed = false;
};

class FakeSink : public EventSink {
public:
    explicit FakeSink(std::shared_ptr<Recorded> r) : r_(std::move(r)) {}
    bool send(const std::string& data) override
    {
        if (!r_->alive) {
            return false;
        }
        r_->frames.push_back(data);
        return true;
    }
    void close() override { r_->closed = true; }

private:
    std::shared_ptr<Recorded> r_;
};

tempo::v1::Event change(std::int64_t revision)
{
    tempo::v1::Event e;
    e.set_revision(revision);
    e.mutable_competition_changed()->mutable_competition()->set_id(revision);
    return e;
}

bool contains(const std::string& haystack, const std::string& needle)
{
    return haystack.find(needle) != std::string::npos;
}

}  // namespace

DROGON_TEST(EventHubSendsHelloAndLiveEvents)
{
    EventHub hub("abc", 5);
    auto rec = std::make_shared<Recorded>();
    hub.subscribe(std::make_unique<FakeSink>(rec), std::nullopt);
    hub.publish(change(6));

    REQUIRE(rec->frames.size() == 2);
    CHECK(contains(rec->frames[0], "\"hello\""));
    CHECK(contains(rec->frames[0], "\"instanceId\":\"abc\""));
    CHECK(!contains(rec->frames[0], "id: "));
    CHECK(contains(rec->frames[1], "id: 6\n"));
    CHECK(contains(rec->frames[1], "competitionChanged"));
}

DROGON_TEST(EventHubReplaysMissedEvents)
{
    EventHub hub("abc", 0);
    for (int rev = 1; rev <= 4; ++rev) {
        hub.publish(change(rev));
    }
    auto rec = std::make_shared<Recorded>();
    hub.subscribe(std::make_unique<FakeSink>(rec), 2);

    REQUIRE(rec->frames.size() == 3);  // hello + revisions 3 and 4
    CHECK(contains(rec->frames[1], "id: 3\n"));
    CHECK(contains(rec->frames[2], "id: 4\n"));
}

DROGON_TEST(EventHubRequestsResyncWhenTooOld)
{
    EventHub hub("abc", 0, /*bufferCapacity=*/2);
    for (int rev = 1; rev <= 5; ++rev) {
        hub.publish(change(rev));
    }

    auto tooOld = std::make_shared<Recorded>();
    hub.subscribe(std::make_unique<FakeSink>(tooOld), 1);
    REQUIRE(tooOld->frames.size() == 2);
    CHECK(contains(tooOld->frames[1], "resyncRequired"));

    auto fromOtherServer = std::make_shared<Recorded>();
    hub.subscribe(std::make_unique<FakeSink>(fromOtherServer), 99);
    REQUIRE(fromOtherServer->frames.size() == 2);
    CHECK(contains(fromOtherServer->frames[1], "resyncRequired"));

    auto recent = std::make_shared<Recorded>();
    hub.subscribe(std::make_unique<FakeSink>(recent), 3);
    REQUIRE(recent->frames.size() == 3);  // hello + 4 + 5
}

DROGON_TEST(EventHubDropsDeadClients)
{
    EventHub hub("abc", 0);
    auto rec = std::make_shared<Recorded>();
    hub.subscribe(std::make_unique<FakeSink>(rec), std::nullopt);
    CHECK(hub.subscriberCount() == 1);

    rec->alive = false;
    hub.heartbeat();
    CHECK(hub.subscriberCount() == 0);
    CHECK(rec->closed);
}
