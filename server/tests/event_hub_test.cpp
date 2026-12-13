#include "events/event_hub.h"

#include <drogon/drogon_test.h>

#include <algorithm>
#include <cstddef>
#include <limits>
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
    // The client goes away after this many frames.
    std::size_t limit = std::numeric_limits<std::size_t>::max();
};

class FakeSink : public EventSink {
public:
    explicit FakeSink(std::shared_ptr<Recorded> r) : r_(std::move(r)) {}
    bool send(const std::string& data) override
    {
        if (!r_->alive || r_->frames.size() >= r_->limit) {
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

DROGON_TEST(EventHubReplaysFromTheOldestBufferedRevision)
{
    EventHub hub("abc", 10);
    for (int rev = 11; rev <= 13; ++rev) {
        hub.publish(change(rev));
    }

    // Seen up to the revision the hub started with: everything since.
    auto fromStart = std::make_shared<Recorded>();
    hub.subscribe(std::make_unique<FakeSink>(fromStart), 10);
    REQUIRE(fromStart->frames.size() == 4);
    CHECK(contains(fromStart->frames[1], "id: 11\n"));
    CHECK(contains(fromStart->frames[3], "id: 13\n"));

    // Up to date: only the hello, which names the latest revision.
    auto upToDate = std::make_shared<Recorded>();
    hub.subscribe(std::make_unique<FakeSink>(upToDate), 13);
    REQUIRE(upToDate->frames.size() == 1);
    CHECK(contains(upToDate->frames[0], "\"revision\":\"13\""));

    // Both receive what comes next.
    hub.publish(change(14));
    CHECK(fromStart->frames.size() == 5);
    CHECK(upToDate->frames.size() == 2);
    CHECK(hub.subscriberCount() == 2);
}

DROGON_TEST(EventHubKeepsAtLeastOneEvent)
{
    EventHub hub("abc", 0, /*bufferCapacity=*/0);
    for (int rev = 1; rev <= 3; ++rev) {
        hub.publish(change(rev));
    }
    auto recent = std::make_shared<Recorded>();
    hub.subscribe(std::make_unique<FakeSink>(recent), 2);
    REQUIRE(recent->frames.size() == 2);
    CHECK(contains(recent->frames[1], "id: 3\n"));

    auto older = std::make_shared<Recorded>();
    hub.subscribe(std::make_unique<FakeSink>(older), 1);
    REQUIRE(older->frames.size() == 2);
    CHECK(contains(older->frames[1], "resyncRequired"));
}

DROGON_TEST(EventHubClosesClientsThatFailWhileSubscribing)
{
    EventHub hub("abc", 0);
    for (int rev = 1; rev <= 3; ++rev) {
        hub.publish(change(rev));
    }

    // Gone during the replay: closed, not kept.
    auto duringReplay = std::make_shared<Recorded>();
    duringReplay->limit = 2;
    hub.subscribe(std::make_unique<FakeSink>(duringReplay), 0);
    CHECK(duringReplay->frames.size() == 2);
    CHECK(duringReplay->closed);

    // Gone before the hello.
    auto dead = std::make_shared<Recorded>();
    dead->alive = false;
    hub.subscribe(std::make_unique<FakeSink>(dead), std::nullopt);
    CHECK(dead->closed);
    CHECK(hub.subscriberCount() == 0);
}

DROGON_TEST(EventHubDropsClientsThatFailOnPublish)
{
    EventHub hub("abc", 0);
    auto staying = std::make_shared<Recorded>();
    auto leaving = std::make_shared<Recorded>();
    hub.subscribe(std::make_unique<FakeSink>(staying), std::nullopt);
    hub.subscribe(std::make_unique<FakeSink>(leaving), std::nullopt);

    leaving->alive = false;
    hub.publish(change(1));
    CHECK(hub.subscriberCount() == 1);
    CHECK(leaving->closed);
    CHECK(!staying->closed);
    CHECK(staying->frames.size() == 2);
}

DROGON_TEST(EventHubClosesEveryClient)
{
    EventHub hub("abc", 0);
    auto first = std::make_shared<Recorded>();
    auto second = std::make_shared<Recorded>();
    hub.subscribe(std::make_unique<FakeSink>(first), std::nullopt);
    hub.subscribe(std::make_unique<FakeSink>(second), std::nullopt);

    hub.closeAll();
    CHECK(first->closed);
    CHECK(second->closed);
    CHECK(hub.subscriberCount() == 0);
    hub.publish(change(1));
    CHECK(first->frames.size() == 1);  // only the hello
}

DROGON_TEST(EventHubFrames)
{
    // Heartbeats are SSE comments.
    EventHub hub("abc", 0);
    auto rec = std::make_shared<Recorded>();
    hub.subscribe(std::make_unique<FakeSink>(rec), std::nullopt);
    hub.heartbeat();
    REQUIRE(rec->frames.size() == 2);
    CHECK(rec->frames[1] == ": ping\n\n");

    // Events without a revision have no id.
    tempo::v1::Event resync;
    resync.mutable_resync_required();
    const auto resyncFrame = EventHub::frame(resync);
    CHECK(resyncFrame.starts_with("data: {"));
    CHECK(contains(resyncFrame, "\"resyncRequired\":{}"));

    // The JSON stays on one data line, also with line breaks in the data.
    auto e = change(7);
    e.mutable_competition_changed()->mutable_competition()->set_name("two\nlines");
    const auto frame = EventHub::frame(e);
    CHECK(frame.starts_with("id: 7\ndata: {"));
    CHECK(frame.ends_with("}\n\n"));
    CHECK(std::count(frame.begin(), frame.end(), '\n') == 3);
}
