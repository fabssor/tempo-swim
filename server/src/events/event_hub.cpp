#include "events/event_hub.h"

#include "common/proto_json.h"

#include <algorithm>

namespace tempo::events {

EventHub::EventHub(std::string instanceId, std::int64_t currentRevision, std::size_t bufferCapacity)
    : instanceId_(std::move(instanceId)),
      capacity_(std::max<std::size_t>(bufferCapacity, 1)),
      baseRevision_(currentRevision),
      latestRevision_(currentRevision)
{
}

std::string EventHub::frame(const v1::Event& event)
{
    std::string out;
    if (event.revision() > 0) {
        out += "id: " + std::to_string(event.revision()) + "\n";
    }
    // toJson never emits raw newlines, so a single data line is enough.
    out += "data: " + toJson(event) + "\n\n";
    return out;
}

void EventHub::publish(const v1::Event& event)
{
    auto data = frame(event);
    std::lock_guard lock(mutex_);
    latestRevision_ = event.revision();
    buffer_.push_back({event.revision(), data});
    while (buffer_.size() > capacity_) {
        baseRevision_ = buffer_.front().revision;
        buffer_.pop_front();
    }
    sendToAll(data);
}

void EventHub::subscribe(std::unique_ptr<EventSink> sink, std::optional<std::int64_t> lastSeenRevision)
{
    std::lock_guard lock(mutex_);

    v1::Event hello;
    hello.mutable_hello()->set_instance_id(instanceId_);
    hello.mutable_hello()->set_revision(latestRevision_);
    bool ok = sink->send(frame(hello));

    if (ok && lastSeenRevision) {
        if (*lastSeenRevision < baseRevision_ || *lastSeenRevision > latestRevision_) {
            v1::Event resync;
            resync.mutable_resync_required();
            ok = sink->send(frame(resync));
        } else {
            for (const auto& buffered : buffer_) {
                if (buffered.revision > *lastSeenRevision && !(ok = sink->send(buffered.frame))) {
                    break;
                }
            }
        }
    }

    if (ok) {
        sinks_.push_back(std::move(sink));
    } else {
        sink->close();
    }
}

void EventHub::heartbeat()
{
    std::lock_guard lock(mutex_);
    sendToAll(": ping\n\n");
}

void EventHub::closeAll()
{
    std::lock_guard lock(mutex_);
    for (auto& sink : sinks_) {
        sink->close();
    }
    sinks_.clear();
}

std::size_t EventHub::subscriberCount()
{
    std::lock_guard lock(mutex_);
    return sinks_.size();
}

void EventHub::sendToAll(const std::string& data)
{
    std::erase_if(sinks_, [&](const std::unique_ptr<EventSink>& sink) {
        if (sink->send(data)) {
            return false;
        }
        sink->close();
        return true;
    });
}

}  // namespace tempo::events
