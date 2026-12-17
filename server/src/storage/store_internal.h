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

    std::int64_t revision = 0;
    {
        // Finished before the commit: a statement still active at COMMIT keeps
        // a read transaction open, and SQLite then cannot checkpoint the WAL.
        auto stmt = db_.prepare(
            "UPDATE meta SET value = CAST(value AS INTEGER) + 1 WHERE key = 'revision' "
            "RETURNING CAST(value AS INTEGER)");
        if (!stmt.step()) {
            throw DatabaseError("revision counter missing");
        }
        revision = stmt.columnInt64(0);
    }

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

// "First Last (2015)", for error messages.
inline std::string displayName(const v1::Participant& p)
{
    return p.first_name() + " " + p.last_name() + " (" + std::to_string(p.birth_year()) + ")";
}

// Rejects a change that is only allowed while the competition is set up.
inline void requireSetup(const v1::Competition& competition, std::string_view what)
{
    if (competition.started()) {
        throw ValidationError("the competition has started: " + std::string(what));
    }
}

}  // namespace detail

}  // namespace tempo::storage
