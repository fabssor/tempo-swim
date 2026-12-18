// The rules every write follows (see CLAUDE.md): one transaction, one new
// revision, exactly one event, and an audit log entry with the old and new
// value. A rejected write leaves no trace.

#include "common/proto_json.h"
#include "test_support.h"

#include <functional>
#include <thread>

using namespace tempo::test;
using tempo::NotFoundError;
using tempo::ValidationError;
using tempo::storage::Database;
using tempo::storage::DatabaseError;
using tempo::storage::Store;

namespace {

struct AuditEntry {
    std::int64_t revision = 0;
    std::string client;
    std::string entity;
    std::int64_t entityId = 0;
    std::string action;
    std::optional<std::string> oldValue;
    std::optional<std::string> newValue;
};

std::vector<AuditEntry> readAuditLog(Database& db)
{
    auto stmt = db.prepare(
        "SELECT revision, client, entity, entity_id, action, old_value, new_value FROM audit_log ORDER BY id");
    std::vector<AuditEntry> entries;
    while (stmt.step()) {
        AuditEntry e;
        e.revision = stmt.columnInt64(0);
        e.client = stmt.columnText(1);
        e.entity = stmt.columnText(2);
        e.entityId = stmt.columnInt64(3);
        e.action = stmt.columnText(4);
        if (!stmt.columnIsNull(5)) {
            e.oldValue = stmt.columnText(5);
        }
        if (!stmt.columnIsNull(6)) {
            e.newValue = stmt.columnText(6);
        }
        entries.push_back(std::move(e));
    }
    return entries;
}

std::int64_t countRows(Database& db, const std::string& table)
{
    auto stmt = db.prepare("SELECT COUNT(*) FROM " + table);
    stmt.step();
    return stmt.columnInt64(0);
}

// A store on a database file, a second connection that reads its audit log,
// and the events the store published.
struct Fixture {
    TempDatabase file;
    Store store{file.path()};
    Database reader{file.path()};
    EventLog log{store};
};

enum class Value { absent, present };

// Runs `write`, which returns the id of the entity it changed, and checks that
// it produced the next revision, one event with that revision and one audit
// entry for it.
void checkWrite(TestCase TEST_CTX, Fixture& f, std::string_view entity, std::string_view action, Value oldValue,
                Value newValue, const std::function<std::int64_t()>& write, std::size_t entries = 1)
{
    const auto revision = f.store.revision();
    const auto eventCount = f.log.events.size();
    const auto auditCount = readAuditLog(f.reader).size();

    const auto entityId = write();

    CHECK(f.store.revision() == revision + 1);
    REQUIRE(f.log.events.size() == eventCount + 1);
    CHECK(f.log.events.back().revision() == revision + 1);
    CHECK(f.log.events.back().payload_case() != tempo::v1::Event::PAYLOAD_NOT_SET);
    const auto audit = readAuditLog(f.reader);
    REQUIRE(audit.size() == auditCount + entries);
    // The change itself is logged last; what it did to other things before it.
    const auto& entry = audit.back();
    CHECK(entry.revision == revision + 1);
    CHECK(entry.client == "test");
    CHECK(entry.entity == entity);
    CHECK(entry.action == action);
    CHECK(entry.entityId == entityId);
    CHECK(entry.oldValue.has_value() == (oldValue == Value::present));
    CHECK(entry.newValue.has_value() == (newValue == Value::present));
}

// A rejected write changes nothing: same revision, no event, no audit entry.
template <typename Exception>
void checkRejected(TestCase TEST_CTX, Fixture& f, const std::function<void()>& write)
{
    const auto revision = f.store.revision();
    const auto eventCount = f.log.events.size();
    const auto auditCount = readAuditLog(f.reader).size();
    CHECK_THROWS_AS(write(), Exception);
    CHECK(f.store.revision() == revision);
    CHECK(f.log.events.size() == eventCount);
    CHECK(readAuditLog(f.reader).size() == auditCount);
}

}  // namespace

DROGON_TEST(EveryWriteHasOneRevisionOneEventAndOneAuditEntry)
{
    Fixture f;
    using enum Value;
    std::int64_t c = 0;
    std::int64_t free50 = 0;
    std::int64_t back50 = 0;
    std::int64_t club = 0;
    std::int64_t unusedClub = 0;
    std::int64_t anna = 0;
    std::int64_t ben = 0;

    // Competition and age groups.
    checkWrite(TEST_CTX, f, "competition", "create", absent, present, [&] {
        return c = f.store.createCompetition(competitionRequest("Meet", "2026-06-01"), kCtx).id();
    });
    v1::UpdateCompetitionRequest details;
    details.set_name("Summer meet");
    details.set_date("2026-06-02");
    checkWrite(TEST_CTX, f, "competition", "update", present, present, [&] {
        f.store.updateCompetition(c, details, kCtx);
        return c;
    });
    v1::SetAgeGroupsRequest groups;
    *groups.add_age_groups() = ageGroup(std::nullopt, 9);
    *groups.add_age_groups() = ageGroup(10, std::nullopt);
    checkWrite(TEST_CTX, f, "competition", "set_age_groups", present, present, [&] {
        f.store.setAgeGroups(c, groups, kCtx);
        return c;
    });

    // Disciplines.
    checkWrite(TEST_CTX, f, "discipline", "create", absent, present,
               [&] { return free50 = newDiscipline(f.store, c, 50); });
    checkWrite(TEST_CTX, f, "discipline", "create", absent, present,
               [&] { return back50 = newDiscipline(f.store, c, 50, v1::STROKE_BACKSTROKE); });
    v1::UpdateDisciplineRequest lanes;
    lanes.set_distance_m(50);
    lanes.set_stroke(v1::STROKE_FREESTYLE);
    lanes.set_lane_count(8);
    checkWrite(TEST_CTX, f, "discipline", "update", present, present, [&] {
        f.store.updateDiscipline(free50, lanes, kCtx);
        return free50;
    });
    v1::SetDisciplineOrderRequest order;
    order.add_discipline_ids(back50);
    order.add_discipline_ids(free50);
    checkWrite(TEST_CTX, f, "competition", "reorder_disciplines", present, present, [&] {
        f.store.setDisciplineOrder(c, order, kCtx);
        return c;
    });

    // Clubs and participants.
    checkWrite(TEST_CTX, f, "club", "create", absent, present, [&] { return club = newClub(f.store, c, "Sharks"); });
    checkWrite(TEST_CTX, f, "club", "create", absent, present,
               [&] { return unusedClub = newClub(f.store, c, "Unused"); });
    v1::UpdateClubRequest rename;
    rename.set_name("SC Sharks");
    checkWrite(TEST_CTX, f, "club", "update", present, present, [&] {
        f.store.updateClub(club, rename, kCtx);
        return club;
    });
    checkWrite(TEST_CTX, f, "participant", "create", absent, present, [&] {
        return anna = f.store
                          .createParticipant(c, personRequest("Anna", "Adler", 2018, v1::GENDER_FEMALE, club, {free50}),
                                             kCtx)
                          .id();
    });
    checkWrite(TEST_CTX, f, "participant", "create", absent, present, [&] {
        return ben = f.store.createParticipant(c, personRequest("Ben", "Berg", 2014, v1::GENDER_MALE), kCtx).id();
    });
    v1::UpdateParticipantRequest person;
    person.set_first_name("Benjamin");
    person.set_last_name("Berg");
    person.set_birth_year(2014);
    person.set_gender(v1::GENDER_MALE);
    checkWrite(TEST_CTX, f, "participant", "update", present, present, [&] {
        f.store.updateParticipant(ben, person, kCtx);
        return ben;
    });
    v1::SetRegistrationsRequest both;
    both.add_discipline_ids(free50);
    both.add_discipline_ids(back50);
    checkWrite(TEST_CTX, f, "participant", "set_registrations", present, present, [&] {
        f.store.setRegistrations(ben, both, kCtx);
        return ben;
    });

    // Heats (the entity id is the discipline).
    checkWrite(TEST_CTX, f, "heats", "seed", present, present, [&] {
        f.store.seedHeats(free50, kCtx);
        return free50;
    });
    v1::SetHeatsRequest manual;
    *manual.add_heats() = heat(0, v1::GENDER_FEMALE, {{1, anna}});
    *manual.add_heats() = heat(1, v1::GENDER_MALE, {{2, ben}});
    checkWrite(TEST_CTX, f, "heats", "set", present, present, [&] {
        f.store.setHeats(free50, manual, kCtx);
        return free50;
    });

    checkWrite(TEST_CTX, f, "heats", "clear", present, present, [&] {
        f.store.setHeats(free50, v1::SetHeatsRequest(), kCtx);
        return free50;
    });

    // Starting locks the setup; results are entered while running.
    v1::SetStartedRequest start;
    start.set_started(true);
    checkWrite(TEST_CTX, f, "competition", "start", present, present, [&] {
        f.store.setStarted(c, start, kCtx);
        return c;
    });

    // Results (the entity id is the participant).
    checkWrite(TEST_CTX, f, "result", "create", absent, present, [&] {
        f.store.setResult(free50, anna, resultRequest(v1::RESULT_STATUS_OK, 30000), kCtx);
        return anna;
    });
    checkWrite(TEST_CTX, f, "result", "update", present, present, [&] {
        f.store.setResult(free50, anna, resultRequest(v1::RESULT_STATUS_DSQ, 0, "early start"), kCtx);
        return anna;
    });
    checkWrite(TEST_CTX, f, "result", "delete", present, absent, [&] {
        f.store.deleteResult(free50, anna, kCtx);
        return anna;
    });

    start.set_started(false);
    checkWrite(TEST_CTX, f, "competition", "reopen_setup", present, present, [&] {
        f.store.setStarted(c, start, kCtx);
        return c;
    });
    // Back to setup: paused, not "not started".
    CHECK(!f.store.getCompetitionDetails(c).competition().started());
    CHECK(f.store.getCompetitionDetails(c).competition().was_started());

    // Import into another competition (the entity id is the target).
    const auto other = newCompetition(f.store, "Next year");
    v1::ImportParticipantsRequest import;
    import.set_source_competition_id(c);
    checkWrite(TEST_CTX, f, "competition", "import_participants", absent, present, [&] {
        f.store.importParticipants(other, import, kCtx);
        return other;
    });

    // Deletions.
    checkWrite(TEST_CTX, f, "participant", "delete", present, absent, [&] {
        f.store.deleteParticipant(ben, kCtx);
        return ben;
    });
    // The swimmers lose their registration for it: one entry each.
    checkWrite(TEST_CTX, f, "discipline", "delete", present, absent, [&] {
        f.store.deleteDiscipline(back50, kCtx);
        return back50;
    }, 1);
    checkWrite(TEST_CTX, f, "club", "delete", present, absent, [&] {
        f.store.deleteClub(unusedClub, kCtx);
        return unusedClub;
    });
    checkWrite(TEST_CTX, f, "competition", "delete", present, absent, [&] {
        f.store.deleteCompetition(c, kCtx);
        return c;
    });
}

DROGON_TEST(RejectedWritesLeaveNoTrace)
{
    Fixture f;
    const auto c = newCompetition(f.store, "Meet", "2026-06-01");
    const auto free50 = newDiscipline(f.store, c, 50);
    const auto anna =
        f.store.createParticipant(c, personRequest("Anna", "Adler", 2018, v1::GENDER_FEMALE, 0, {free50}), kCtx).id();
    // Not started: no results.
    checkRejected<ValidationError>(TEST_CTX, f, [&] {
        f.store.setResult(free50, anna, resultRequest(v1::RESULT_STATUS_OK, 30000), kCtx);
    });
    startCompetition(f.store, c);
    f.store.setResult(free50, anna, resultRequest(v1::RESULT_STATUS_OK, 30000), kCtx);
    // Started: the setup is locked.
    checkRejected<ValidationError>(TEST_CTX, f, [&] { newClub(f.store, c, "Sharks"); });

    // Invalid input, rejected before the transaction starts...
    checkRejected<ValidationError>(TEST_CTX, f,
                                   [&] { f.store.createCompetition(competitionRequest("  "), kCtx); });
    checkRejected<ValidationError>(TEST_CTX, f, [&] {
        f.store.setResult(free50, anna, resultRequest(v1::RESULT_STATUS_OK, 30005), kCtx);
    });
    // ...and rules that need the data, checked inside it.
    checkRejected<ValidationError>(TEST_CTX, f, [&] { newDiscipline(f.store, c, 50); });
    checkRejected<ValidationError>(TEST_CTX, f, [&] { f.store.deleteDiscipline(free50, kCtx); });
    checkRejected<ValidationError>(TEST_CTX, f, [&] { f.store.deleteParticipant(anna, kCtx); });
    checkRejected<ValidationError>(TEST_CTX, f,
                                   [&] { f.store.setRegistrations(anna, v1::SetRegistrationsRequest(), kCtx); });
    checkRejected<ValidationError>(TEST_CTX, f, [&] {
        v1::SetHeatsRequest outside;
        *outside.add_heats() = heat(0, v1::GENDER_FEMALE, {{7, anna}});
        f.store.setHeats(free50, outside, kCtx);
    });
    checkRejected<ValidationError>(TEST_CTX, f, [&] {
        v1::ImportParticipantsRequest self;
        self.set_source_competition_id(c);
        f.store.importParticipants(c, self, kCtx);
    });
    checkRejected<NotFoundError>(TEST_CTX, f, [&] {
        v1::UpdateCompetitionRequest update;
        update.set_name("Nobody");
        f.store.updateCompetition(999, update, kCtx);
    });
    checkRejected<NotFoundError>(TEST_CTX, f, [&] { f.store.seedHeats(999, kCtx); });
    checkRejected<NotFoundError>(TEST_CTX, f, [&] { f.store.deleteResult(free50, 999, kCtx); });
}

DROGON_TEST(AuditEntriesHoldOldAndNewValueAsJson)
{
    Fixture f;
    const auto c = f.store.createCompetition(competitionRequest("Old name"), kCtx).id();
    newDiscipline(f.store, c, 100, v1::STROKE_MEDLEY);
    v1::UpdateCompetitionRequest update;
    update.set_name("New name");
    f.store.updateCompetition(c, update, kCtx);

    auto entry = readAuditLog(f.reader).back();
    REQUIRE(entry.oldValue.has_value());
    REQUIRE(entry.newValue.has_value());
    v1::Competition before;
    v1::Competition after;
    REQUIRE(tempo::fromJson(*entry.oldValue, before));
    REQUIRE(tempo::fromJson(*entry.newValue, after));
    CHECK(before.name() == "Old name");
    CHECK(after.name() == "New name");
    CHECK(after.revision() == entry.revision);

    // The client that made the change is named; a deleted competition keeps
    // its disciplines in the audit log.
    f.store.deleteCompetition(c, {"Laptop (10.0.0.5)"});
    entry = readAuditLog(f.reader).back();
    CHECK(entry.client == "Laptop (10.0.0.5)");
    REQUIRE(entry.oldValue.has_value());
    v1::CompetitionDetails deleted;
    REQUIRE(tempo::fromJson(*entry.oldValue, deleted));
    CHECK(deleted.competition().name() == "New name");
    REQUIRE(deleted.disciplines_size() == 1);
    CHECK(deleted.disciplines(0).stroke() == v1::STROKE_MEDLEY);
}

DROGON_TEST(DataAndRevisionSurviveARestart)
{
    TempDatabase file;
    std::int64_t competition = 0;
    {
        Store store(file.path());
        competition = newCompetition(store, "Meet", "2026-06-01");
        newDiscipline(store, competition, 50);
        CHECK(store.revision() == 2);
    }
    Store reopened(file.path());
    CHECK(reopened.revision() == 2);
    const auto details = reopened.getCompetitionDetails(competition);
    CHECK(details.competition().name() == "Meet");
    CHECK(details.disciplines_size() == 1);
    // Revisions and ids continue where they were.
    CHECK(newCompetition(reopened, "Next") > competition);
    CHECK(reopened.revision() == 3);
}

DROGON_TEST(CompetitionsWithResultsCountAsStartedAfterAnUpgrade)
{
    TempDatabase file;
    std::int64_t running = 0;
    std::int64_t planned = 0;
    {
        Store store(file.path());
        running = newCompetition(store, "Running");
        planned = newCompetition(store, "Planned");
        const auto free50 = newDiscipline(store, running, 50);
        const auto anna =
            store.createParticipant(running, personRequest("Anna", "Adler", 2018, v1::GENDER_FEMALE, 0, {free50}), kCtx)
                .id();
        startCompetition(store, running);
        store.setResult(free50, anna, resultRequest(v1::RESULT_STATUS_OK, 30000), kCtx);
    }
    {
        // The database as the version before the flag left it.
        Database db(file.path());
        db.exec("ALTER TABLE competition DROP COLUMN was_started");
        db.exec("ALTER TABLE competition DROP COLUMN started");
        db.exec("PRAGMA user_version = 5");
    }
    Store upgraded(file.path());
    CHECK(upgraded.getCompetitionDetails(running).competition().started());
    CHECK(!upgraded.getCompetitionDetails(planned).competition().started());
    CHECK(upgraded.getCompetitionDetails(running).competition().was_started());
    CHECK(!upgraded.getCompetitionDetails(planned).competition().was_started());
}

DROGON_TEST(ADatabaseFromANewerServerIsRefused)
{
    TempDatabase file;
    {
        Database db(file.path());
        db.exec("PRAGMA user_version = 99");
    }
    CHECK_THROWS_AS([&] { Store store(file.path()); }(), DatabaseError);
}

DROGON_TEST(ConcurrentWritesGetConsecutiveRevisions)
{
    Store store(":memory:");
    const auto c = newCompetition(store);
    std::vector<std::int64_t> published;  // the listener runs under the store's lock
    store.setCommitListener([&](const v1::Event& e) { published.push_back(e.revision()); });

    constexpr int kThreads = 8;
    constexpr int kWritesPerThread = 25;
    std::vector<std::thread> threads;
    for (int t = 0; t < kThreads; ++t) {
        threads.emplace_back([&store, c, t] {
            for (int i = 0; i < kWritesPerThread; ++i) {
                newClub(store, c, "Club " + std::to_string(t) + "-" + std::to_string(i));
                store.listClubs(c);  // reads in between
            }
        });
    }
    for (auto& thread : threads) {
        thread.join();
    }

    REQUIRE(published.size() == kThreads * kWritesPerThread);
    bool consecutive = true;
    for (std::size_t i = 0; i < published.size(); ++i) {
        consecutive = consecutive && published[i] == static_cast<std::int64_t>(i + 2);
    }
    CHECK(consecutive);
    CHECK(store.revision() == 1 + kThreads * kWritesPerThread);
    CHECK(store.listClubs(c).size() == kThreads * kWritesPerThread);
}

DROGON_TEST(DeletingACompetitionLeavesNothingBehind)
{
    Fixture f;
    const std::vector<std::string> tables = {"age_group", "discipline",   "club", "participant",
                                             "registration", "heat", "heat_lane", "result"};
    // A complete competition of which nothing may remain...
    const auto populate = [&](const std::string& name) {
        const auto c = newCompetition(f.store, name, "2026-06-01");
        v1::SetAgeGroupsRequest groups;
        *groups.add_age_groups() = ageGroup(std::nullopt, 9);
        *groups.add_age_groups() = ageGroup(10, std::nullopt);
        f.store.setAgeGroups(c, groups, kCtx);
        const auto free50 = newDiscipline(f.store, c, 50);
        const auto club = newClub(f.store, c, "Sharks");
        const auto anna =
            f.store.createParticipant(c, personRequest("Anna", "Adler", 2018, v1::GENDER_FEMALE, club, {free50}), kCtx)
                .id();
        f.store.seedHeats(free50, kCtx);
        startCompetition(f.store, c);
        f.store.setResult(free50, anna, resultRequest(v1::RESULT_STATUS_OK, 30000), kCtx);
        return c;
    };
    // ...next to one that must stay as it is.
    populate("Kept");
    std::map<std::string, std::int64_t> before;
    for (const auto& table : tables) {
        before[table] = countRows(f.reader, table);
        CHECK(before[table] > 0);
    }

    f.store.deleteCompetition(populate("Deleted"), kCtx);
    for (const auto& table : tables) {
        CHECK(countRows(f.reader, table) == before[table]);
    }
}
