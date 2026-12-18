#include "domain/heats.h"
#include "domain/rules.h"
#include "storage/store_internal.h"

#include <google/protobuf/util/message_differencer.h>

namespace tempo::storage {

namespace {

using google::protobuf::util::MessageDifferencer;

constexpr std::string_view kEntity = "competition";

void readAgeGroups(Database& db, v1::Competition& competition)
{
    auto stmt = db.prepare("SELECT min_age, max_age FROM age_group WHERE competition_id = ? ORDER BY position");
    stmt.bind(1, competition.id());
    while (stmt.step()) {
        auto* group = competition.add_age_groups();
        if (!stmt.columnIsNull(0)) {
            group->set_min_age(static_cast<std::int32_t>(stmt.columnInt64(0)));
        }
        if (!stmt.columnIsNull(1)) {
            group->set_max_age(static_cast<std::int32_t>(stmt.columnInt64(1)));
        }
    }
}

v1::Competition readCompetitionRow(Database& db, const Statement& stmt)
{
    v1::Competition c;
    c.set_id(stmt.columnInt64(0));
    c.set_name(stmt.columnText(1));
    c.set_date(stmt.columnText(2));
    c.set_location(stmt.columnText(3));
    c.set_revision(stmt.columnInt64(4));
    c.set_started(stmt.columnInt64(5) != 0);
    c.set_was_started(stmt.columnInt64(6) != 0);
    readAgeGroups(db, c);
    return c;
}

// Normalizes and validates the editable fields shared by create and update.
template <typename Request>
void applyFields(const Request& request, v1::Competition& competition)
{
    competition.set_name(detail::trimmed(request.name()));
    competition.set_date(detail::trimmed(request.date()));
    competition.set_location(detail::trimmed(request.location()));
    if (competition.name().empty()) {
        throw ValidationError("name must not be empty");
    }
    domain::validateDate(competition.date());
}

}  // namespace

std::optional<v1::Competition> Store::findCompetition(std::int64_t competitionId)
{
    auto stmt = db_.prepare("SELECT id, name, date, location, revision, started, was_started FROM competition WHERE id = ?");
    stmt.bind(1, competitionId);
    if (!stmt.step()) {
        return std::nullopt;
    }
    return readCompetitionRow(db_, stmt);
}

v1::Competition Store::requireCompetition(std::int64_t competitionId)
{
    auto competition = findCompetition(competitionId);
    if (!competition) {
        throw NotFoundError("competition " + std::to_string(competitionId) + " not found");
    }
    return std::move(*competition);
}

std::vector<v1::Competition> Store::listCompetitions()
{
    std::lock_guard lock(mutex_);
    auto stmt = db_.prepare("SELECT id, name, date, location, revision, started, was_started FROM competition ORDER BY date DESC, id DESC");
    std::vector<v1::Competition> result;
    while (stmt.step()) {
        result.push_back(readCompetitionRow(db_, stmt));
    }
    return result;
}

v1::CompetitionDetails Store::getCompetitionDetails(std::int64_t competitionId)
{
    std::lock_guard lock(mutex_);
    v1::CompetitionDetails details;
    *details.mutable_competition() = requireCompetition(competitionId);
    for (auto& discipline : listDisciplines(competitionId)) {
        *details.add_disciplines() = std::move(discipline);
    }
    return details;
}

v1::Competition Store::createCompetition(const v1::CreateCompetitionRequest& request, const ChangeContext& context)
{
    v1::Competition competition;
    applyFields(request, competition);

    return write([&](std::int64_t revision, v1::Event& event) {
        db_.prepare("INSERT INTO competition (name, date, location, revision) VALUES (?, ?, ?, ?)")
            .bind(1, competition.name())
            .bind(2, competition.date())
            .bind(3, competition.location())
            .bind(4, revision)
            .run();
        competition.set_id(db_.lastInsertRowId());
        competition.set_revision(revision);
        writeAudit(revision, context, kEntity, competition.id(), "create", nullptr, &competition);
        *event.mutable_competition_changed()->mutable_competition() = competition;
        return competition;
    });
}

v1::Competition Store::updateCompetition(std::int64_t competitionId, const v1::UpdateCompetitionRequest& request,
                                         const ChangeContext& context)
{
    return write([&](std::int64_t revision, v1::Event& event) {
        const auto old = requireCompetition(competitionId);
        auto competition = old;
        applyFields(request, competition);
        competition.set_revision(revision);
        // Ages, and so the categories, depend on the year.
        const auto year = domain::currentYear();
        const bool newYear =
            domain::referenceYear(competition.date(), year) != domain::referenceYear(old.date(), year);
        if (newYear) {
            detail::requireSetup(old, "the year of the date cannot change (ages would change)");
            requireTimedCategoriesKept(old, competition);
        }
        db_.prepare("UPDATE competition SET name = ?, date = ?, location = ?, revision = ? WHERE id = ?")
            .bind(1, competition.name())
            .bind(2, competition.date())
            .bind(3, competition.location())
            .bind(4, revision)
            .bind(5, competitionId)
            .run();
        if (newYear) {
            for (const auto& discipline : listDisciplines(competitionId)) {
                pruneHeats(competition, discipline, revision, context, event);
            }
        }
        writeAudit(revision, context, kEntity, competitionId, "update", &old, &competition);
        *event.mutable_competition_changed()->mutable_competition() = competition;
        return competition;
    });
}

void Store::deleteCompetition(std::int64_t competitionId, const ChangeContext& context)
{
    write([&](std::int64_t revision, v1::Event& event) {
        // The audit entry keeps the full competition including disciplines.
        v1::CompetitionDetails old;
        *old.mutable_competition() = requireCompetition(competitionId);
        for (auto& discipline : listDisciplines(competitionId)) {
            *old.add_disciplines() = std::move(discipline);
        }
        db_.prepare("DELETE FROM competition WHERE id = ?").bind(1, competitionId).run();
        writeAudit(revision, context, kEntity, competitionId, "delete", &old, nullptr);
        event.mutable_competition_deleted()->set_competition_id(competitionId);
        return true;
    });
}

v1::Competition Store::setAgeGroups(std::int64_t competitionId, const v1::SetAgeGroupsRequest& request,
                                    const ChangeContext& context)
{
    domain::validateAgeGroups(request.age_groups());

    return write([&](std::int64_t revision, v1::Event& event) {
        const auto old = requireCompetition(competitionId);
        v1::SetAgeGroupsRequest current;
        *current.mutable_age_groups() = old.age_groups();
        if (!MessageDifferencer::Equals(request, current)) {
            detail::requireSetup(old, "the age groups cannot be changed");
            auto changed = old;
            *changed.mutable_age_groups() = request.age_groups();
            requireTimedCategoriesKept(old, changed);
        }
        db_.prepare("DELETE FROM age_group WHERE competition_id = ?").bind(1, competitionId).run();
        for (int i = 0; i < request.age_groups_size(); ++i) {
            const auto& group = request.age_groups(i);
            auto stmt =
                db_.prepare("INSERT INTO age_group (competition_id, position, min_age, max_age) VALUES (?, ?, ?, ?)");
            stmt.bind(1, competitionId).bind(2, i);
            group.has_min_age() ? stmt.bind(3, group.min_age()) : stmt.bindNull(3);
            group.has_max_age() ? stmt.bind(4, group.max_age()) : stmt.bindNull(4);
            stmt.run();
        }
        db_.prepare("UPDATE competition SET revision = ? WHERE id = ?").bind(1, revision).bind(2, competitionId).run();

        auto competition = old;
        competition.set_revision(revision);
        *competition.mutable_age_groups() = request.age_groups();
        for (const auto& discipline : listDisciplines(competitionId)) {
            pruneHeats(competition, discipline, revision, context, event);
        }
        writeAudit(revision, context, kEntity, competitionId, "set_age_groups", &old, &competition);
        *event.mutable_competition_changed()->mutable_competition() = competition;
        return competition;
    });
}

v1::Competition Store::setStarted(std::int64_t competitionId, const v1::SetStartedRequest& request,
                                  const ChangeContext& context)
{
    return write([&](std::int64_t revision, v1::Event& event) {
        // Back to setup keeps the times; the setup then cannot remove them.
        const auto old = requireCompetition(competitionId);
        db_.prepare("UPDATE competition SET started = ?, was_started = was_started OR ?, revision = ? WHERE id = ?")
            .bind(1, request.started() ? 1 : 0)
            .bind(2, request.started() ? 1 : 0)
            .bind(3, revision)
            .bind(4, competitionId)
            .run();
        auto competition = old;
        competition.set_started(request.started());
        competition.set_was_started(old.was_started() || request.started());
        competition.set_revision(revision);
        writeAudit(revision, context, kEntity, competitionId, request.started() ? "start" : "reopen_setup", &old,
                   &competition);
        *event.mutable_competition_changed()->mutable_competition() = competition;
        return competition;
    });
}

}  // namespace tempo::storage
