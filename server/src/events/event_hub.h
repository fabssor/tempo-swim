#pragma once

#include "tempo/v1/events.pb.h"

#include <cstddef>
#include <cstdint>
#include <deque>
#include <memory>
#include <mutex>
#include <optional>
#include <string>
#include <vector>

namespace tempo::events {

// Destination for server-sent-event frames (one per connected client).
class EventSink {
public:
    virtual ~EventSink() = default;
    // Sends raw SSE text. Returns false if the client is gone.
    virtual bool send(const std::string& data) = 0;
    virtual void close() = 0;
};

// Distributes change events to all connected SSE clients.
//
// Keeps the most recent events in memory so that a client that reconnects
// with its last seen revision receives exactly the events it missed. If they
// are no longer available, the client gets a ResyncRequired event and has to
// reload everything.
class EventHub {
public:
    EventHub(std::string instanceId, std::int64_t currentRevision, std::size_t bufferCapacity = 1000);

    // Publishes a data change event; event.revision() must be increasing.
    void publish(const v1::Event& event);

    // Adds a client. Sends Hello, then replays missed events if lastSeenRevision is given.
    void subscribe(std::unique_ptr<EventSink> sink, std::optional<std::int64_t> lastSeenRevision);

    // Sends an SSE comment to keep connections alive and drops dead clients.
    void heartbeat();

    // Closes all client streams (server shutdown).
    void closeAll();

    std::size_t subscriberCount();
    const std::string& instanceId() const { return instanceId_; }

    // SSE wire format of one event. Data change events carry their revision as `id:`.
    static std::string frame(const v1::Event& event);

private:
    struct Buffered {
        std::int64_t revision;
        std::string frame;
    };

    void sendToAll(const std::string& data);

    std::mutex mutex_;
    const std::string instanceId_;
    const std::size_t capacity_;
    // The buffer holds every event after baseRevision_. A client that has
    // seen at least baseRevision_ can catch up from the buffer.
    std::int64_t baseRevision_;
    std::int64_t latestRevision_;
    std::deque<Buffered> buffer_;
    std::vector<std::unique_ptr<EventSink>> sinks_;
};

}  // namespace tempo::events
