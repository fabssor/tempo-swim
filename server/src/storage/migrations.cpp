#include "storage/migrations.h"

#include "storage/database.h"

#include <array>
#include <string>
#include <string_view>

namespace tempo::storage {

namespace {

// Append new migrations at the end. Never change one that has been released.
constexpr std::array<std::string_view, 7> kMigrations = {
    // 1: initial schema
    R"sql(
        CREATE TABLE meta (
            key   TEXT PRIMARY KEY,
            value TEXT NOT NULL
        );
        INSERT INTO meta (key, value) VALUES ('revision', '0');

        CREATE TABLE competition (
            id       INTEGER PRIMARY KEY AUTOINCREMENT,
            name     TEXT    NOT NULL,
            date     TEXT    NOT NULL DEFAULT '',
            location TEXT    NOT NULL DEFAULT '',
            revision INTEGER NOT NULL
        );

        -- Every change, for "who changed what" and dispute handling.
        CREATE TABLE audit_log (
            id        INTEGER PRIMARY KEY AUTOINCREMENT,
            revision  INTEGER NOT NULL,
            timestamp TEXT    NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
            client    TEXT    NOT NULL,
            entity    TEXT    NOT NULL,
            entity_id INTEGER NOT NULL,
            action    TEXT    NOT NULL,
            old_value TEXT,
            new_value TEXT
        );
        CREATE INDEX audit_log_entity ON audit_log (entity, entity_id);
    )sql",

    // 2: age groups and disciplines
    R"sql(
        -- Value list of the competition, replaced as a whole.
        CREATE TABLE age_group (
            competition_id INTEGER NOT NULL REFERENCES competition (id) ON DELETE CASCADE,
            position       INTEGER NOT NULL,
            min_age        INTEGER,
            max_age        INTEGER,
            PRIMARY KEY (competition_id, position)
        );

        CREATE TABLE discipline (
            id             INTEGER PRIMARY KEY AUTOINCREMENT,
            competition_id INTEGER NOT NULL REFERENCES competition (id) ON DELETE CASCADE,
            distance_m     INTEGER NOT NULL,
            stroke         INTEGER NOT NULL,
            lane_count     INTEGER NOT NULL,
            position       INTEGER NOT NULL,
            revision       INTEGER NOT NULL,
            UNIQUE (competition_id, distance_m, stroke)
        );
        CREATE INDEX discipline_competition ON discipline (competition_id, position);
    )sql",

    // 3: clubs, participants, registrations
    R"sql(
        CREATE TABLE club (
            id             INTEGER PRIMARY KEY AUTOINCREMENT,
            competition_id INTEGER NOT NULL REFERENCES competition (id) ON DELETE CASCADE,
            name           TEXT    NOT NULL,
            revision       INTEGER NOT NULL
        );
        CREATE UNIQUE INDEX club_name ON club (competition_id, name COLLATE NOCASE);

        CREATE TABLE participant (
            id             INTEGER PRIMARY KEY AUTOINCREMENT,
            competition_id INTEGER NOT NULL REFERENCES competition (id) ON DELETE CASCADE,
            first_name     TEXT    NOT NULL,
            last_name      TEXT    NOT NULL,
            birth_year     INTEGER NOT NULL,
            gender         INTEGER NOT NULL,
            -- NULL: no club. The store refuses to delete a club in use; SET NULL
            -- only matters while a whole competition is deleted.
            club_id        INTEGER REFERENCES club (id) ON DELETE SET NULL,
            revision       INTEGER NOT NULL
        );
        CREATE INDEX participant_competition ON participant (competition_id);
        CREATE INDEX participant_club ON participant (club_id);

        -- A participant registered for a discipline. The store refuses to delete
        -- a discipline with registrations; CASCADE covers deleting a competition.
        CREATE TABLE registration (
            participant_id INTEGER NOT NULL REFERENCES participant (id) ON DELETE CASCADE,
            discipline_id  INTEGER NOT NULL REFERENCES discipline (id) ON DELETE CASCADE,
            PRIMARY KEY (participant_id, discipline_id)
        );
        CREATE INDEX registration_discipline ON registration (discipline_id);
    )sql",

    // 4: heats and lanes
    R"sql(
        -- Revision of the last change to the discipline's heats (0: never seeded).
        ALTER TABLE discipline ADD COLUMN heats_revision INTEGER NOT NULL DEFAULT 0;

        -- The heats of a discipline are a value list, replaced as a whole.
        CREATE TABLE heat (
            discipline_id   INTEGER NOT NULL REFERENCES discipline (id) ON DELETE CASCADE,
            number          INTEGER NOT NULL,
            age_group_index INTEGER NOT NULL,
            gender          INTEGER NOT NULL,
            PRIMARY KEY (discipline_id, number)
        );

        -- An occupied lane. The store refuses to delete a participant who has a
        -- lane; CASCADE covers deleting a competition.
        CREATE TABLE heat_lane (
            discipline_id  INTEGER NOT NULL,
            heat_number    INTEGER NOT NULL,
            lane           INTEGER NOT NULL,
            participant_id INTEGER NOT NULL REFERENCES participant (id) ON DELETE CASCADE,
            PRIMARY KEY (discipline_id, heat_number, lane),
            UNIQUE (discipline_id, participant_id),
            FOREIGN KEY (discipline_id, heat_number) REFERENCES heat (discipline_id, number) ON DELETE CASCADE
        );
        CREATE INDEX heat_lane_participant ON heat_lane (participant_id);
    )sql",

    // 5: results
    R"sql(
        -- One result per participant and discipline, independent of the heats.
        -- The store refuses to delete or unregister a participant who has one;
        -- CASCADE covers deleting a competition.
        CREATE TABLE result (
            participant_id INTEGER NOT NULL REFERENCES participant (id) ON DELETE CASCADE,
            discipline_id  INTEGER NOT NULL REFERENCES discipline (id) ON DELETE CASCADE,
            status         INTEGER NOT NULL,
            time_ms        INTEGER NOT NULL,
            dsq_reason     TEXT    NOT NULL,
            revision       INTEGER NOT NULL,
            PRIMARY KEY (participant_id, discipline_id)
        );
        CREATE INDEX result_discipline ON result (discipline_id);
    )sql",

    // 6: running a competition locks its setup
    R"sql(
        ALTER TABLE competition ADD COLUMN started INTEGER NOT NULL DEFAULT 0;

        -- Times are only entered while running.
        UPDATE competition SET started = 1
        WHERE id IN (SELECT d.competition_id FROM result r JOIN discipline d ON d.id = r.discipline_id);
    )sql",

    // 7: remember that a competition has been started once
    R"sql(
        ALTER TABLE competition ADD COLUMN was_started INTEGER NOT NULL DEFAULT 0;
        UPDATE competition SET was_started = started;
    )sql",
};

}  // namespace

void migrate(Database& db)
{
    std::int64_t version = 0;
    {
        auto stmt = db.prepare("PRAGMA user_version");
        if (stmt.step()) {
            version = stmt.columnInt64(0);
        }
    }

    if (version > static_cast<std::int64_t>(kMigrations.size())) {
        throw DatabaseError("database schema version " + std::to_string(version) +
                            " is newer than this server supports (" + std::to_string(kMigrations.size()) +
                            "). Please update the server.");
    }

    for (auto i = static_cast<std::size_t>(version); i < kMigrations.size(); ++i) {
        Transaction tx(db);
        db.exec(kMigrations[i]);
        db.exec("PRAGMA user_version = " + std::to_string(i + 1));
        tx.commit();
    }
}

}  // namespace tempo::storage
