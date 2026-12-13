#pragma once

// Implementation details shared by the store_*.cpp files. Not part of the
// Store's public interface.

#include "storage/store.h"

#include <string>
#include <string_view>

namespace tempo::storage {

template <typename Change>
auto Store::write(Change&& change)
{
    std::lock_guard lock(mutex_);
    Transaction tx(db_);

    db_.exec("UPDATE meta SET value = CAST(value AS INTEGER) + 1 WHERE key = 'revision'");
    auto stmt = db_.prepare("SELECT CAST(value AS INTEGER) FROM meta WHERE key = 'revision'");
    if (!stmt.step()) {
        throw DatabaseError("revision counter missing");
    }
    const std::int64_t revision = stmt.columnInt64(0);

    v1::Event event;
    event.set_revision(revision);
    auto result = change(revision, event);
    tx.commit();

    if (listener_) {
        listener_(event);
    }
    return result;
}

namespace detail {

inline std::string trimmed(std::string_view s)
{
    const auto begin = s.find_first_not_of(" \t\r\n");
    if (begin == std::string_view::npos) {
        return {};
    }
    const auto end = s.find_last_not_of(" \t\r\n");
    return std::string(s.substr(begin, end - begin + 1));
}

}  // namespace detail

}  // namespace tempo::storage
