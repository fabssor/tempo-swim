#include "domain/rules.h"
#include "storage/store_internal.h"

#include <algorithm>
#include <set>

namespace tempo::storage {

namespace {

constexpr std::string_view kEntity = "discipline";
constexpr std::string_view kColumns = "id, competition_id, distance_m, stroke, lane_count, position, revision";

v1::Discipline readDisciplineRow(const Statement& stmt)
{
    v1::Discipline d;
    d.set_id(stmt.columnInt64(0));
    d.set_competition_id(stmt.columnInt64(1));
    d.set_distance_m(static_cast<std::int32_t>(stmt.columnInt64(2)));
    d.set_stroke(static_cast<v1::Stroke>(stmt.columnInt64(3)));
    d.set_lane_count(static_cast<std::int32_t>(stmt.columnInt64(4)));
    d.set_position(static_cast<std::int32_t>(stmt.columnInt64(5)));
    d.set_revision(stmt.columnInt64(6));
    return d;
}

}  // namespace

std::optional<v1::Discipline> Store::findDiscipline(std::int64_t disciplineId)
{
    auto stmt = db_.prepare("SELECT " + std::string(kColumns) + " FROM discipline WHERE id = ?");
    stmt.bind(1, disciplineId);
    if (!stmt.step()) {
        return std::nullopt;
    }
    return readDisciplineRow(stmt);
}

v1::Discipline Store::requireDiscipline(std::int64_t disciplineId)
{
    auto discipline = findDiscipline(disciplineId);
    if (!discipline) {
        throw NotFoundError("discipline " + std::to_string(disciplineId) + " not found");
    }
    return std::move(*discipline);
}

std::vector<v1::Discipline> Store::listDisciplines(std::int64_t competitionId)
{
    auto stmt = db_.prepare("SELECT " + std::string(kColumns) +
                            " FROM discipline WHERE competition_id = ? ORDER BY position, id");
    stmt.bind(1, competitionId);
    std::vector<v1::Discipline> result;
    while (stmt.step()) {
        result.push_back(readDisciplineRow(stmt));
    }
    return result;
}

void Store::checkDuplicateDiscipline(std::int64_t competitionId, std::int32_t distance, v1::Stroke stroke,
                                     std::int64_t exceptId)
{
    auto stmt = db_.prepare(
        "SELECT 1 FROM discipline WHERE competition_id = ? AND distance_m = ? AND stroke = ? AND id != ?");
    stmt.bind(1, competitionId).bind(2, distance).bind(3, static_cast<std::int64_t>(stroke)).bind(4, exceptId);
    if (stmt.step()) {
        throw ValidationError("the competition already has this discipline");
    }
}

v1::Discipline Store::createDiscipline(std::int64_t competitionId, const v1::CreateDisciplineRequest& request,
                                       const ChangeContext& context)
{
    domain::validateDiscipline(request.distance_m(), request.stroke(), request.lane_count());

    return write([&](std::int64_t revision, v1::Event& event) {
        detail::requireSetup(requireCompetition(competitionId), "no discipline can be added");
        checkDuplicateDiscipline(competitionId, request.distance_m(), request.stroke(), 0);

        auto next = db_.prepare("SELECT COALESCE(MAX(position) + 1, 0) FROM discipline WHERE competition_id = ?");
        next.bind(1, competitionId);
        next.step();

        v1::Discipline discipline;
        discipline.set_competition_id(competitionId);
        discipline.set_distance_m(request.distance_m());
        discipline.set_stroke(request.stroke());
        discipline.set_lane_count(request.lane_count());
        discipline.set_position(static_cast<std::int32_t>(next.columnInt64(0)));
        discipline.set_revision(revision);

        db_.prepare(
               "INSERT INTO discipline (competition_id, distance_m, stroke, lane_count, position, revision) "
               "VALUES (?, ?, ?, ?, ?, ?)")
            .bind(1, competitionId)
            .bind(2, discipline.distance_m())
            .bind(3, static_cast<std::int64_t>(discipline.stroke()))
            .bind(4, discipline.lane_count())
            .bind(5, discipline.position())
            .bind(6, revision)
            .run();
        discipline.set_id(db_.lastInsertRowId());

        writeAudit(revision, context, kEntity, discipline.id(), "create", nullptr, &discipline);
        *event.mutable_discipline_changed()->mutable_discipline() = discipline;
        return discipline;
    });
}

v1::Discipline Store::updateDiscipline(std::int64_t disciplineId, const v1::UpdateDisciplineRequest& request,
                                       const ChangeContext& context)
{
    domain::validateDiscipline(request.distance_m(), request.stroke(), request.lane_count());

    return write([&](std::int64_t revision, v1::Event& event) {
        const auto old = requireDiscipline(disciplineId);
        const auto competition = requireCompetition(old.competition_id());
        detail::requireSetup(competition, "the disciplines cannot be changed");
        checkDuplicateDiscipline(old.competition_id(), request.distance_m(), request.stroke(), disciplineId);
        // A time belongs to the race it was swum in.
        if ((request.distance_m() != old.distance_m() || request.stroke() != old.stroke()) &&
            !resultParticipantsIn(disciplineId).empty()) {
            throw ValidationError("the discipline has times, so its distance and stroke cannot change");
        }

        auto discipline = old;
        discipline.set_distance_m(request.distance_m());
        discipline.set_stroke(request.stroke());
        discipline.set_lane_count(request.lane_count());
        discipline.set_revision(revision);
        db_.prepare("UPDATE discipline SET distance_m = ?, stroke = ?, lane_count = ?, revision = ? WHERE id = ?")
            .bind(1, discipline.distance_m())
            .bind(2, static_cast<std::int64_t>(discipline.stroke()))
            .bind(3, discipline.lane_count())
            .bind(4, revision)
            .bind(5, disciplineId)
            .run();
        pruneHeats(competition, discipline, revision, context, event);

        writeAudit(revision, context, kEntity, disciplineId, "update", &old, &discipline);
        *event.mutable_discipline_changed()->mutable_discipline() = discipline;
        return discipline;
    });
}

void Store::deleteDiscipline(std::int64_t disciplineId, const ChangeContext& context)
{
    write([&](std::int64_t revision, v1::Event& event) {
        const auto old = requireDiscipline(disciplineId);
        detail::requireSetup(requireCompetition(old.competition_id()), "no discipline can be deleted");
        // The results would go with it (ON DELETE CASCADE).
        if (!resultParticipantsIn(disciplineId).empty()) {
            throw ValidationError("the discipline has times and cannot be deleted");
        }
        // Registrations and heats go with it (ON DELETE CASCADE); the audit
        // log keeps what they were.
        for (const auto& participant : queryParticipants(old.competition_id())) {
            auto remaining = participant;
            auto* ids = remaining.mutable_discipline_ids();
            ids->erase(std::remove(ids->begin(), ids->end(), disciplineId), ids->end());
            if (ids->size() != participant.discipline_ids_size()) {
                writeAudit(revision, context, "participant", participant.id(), "set_registrations", &participant,
                           &remaining);
            }
        }
        if (const auto heats = readHeats(old); heats.heats_size() > 0) {
            writeAudit(revision, context, "heats", disciplineId, "clear", &heats, nullptr);
        }
        db_.prepare("DELETE FROM discipline WHERE id = ?").bind(1, disciplineId).run();
        // Close the gap in the running order.
        db_.prepare("UPDATE discipline SET position = position - 1 WHERE competition_id = ? AND position > ?")
            .bind(1, old.competition_id())
            .bind(2, old.position())
            .run();

        writeAudit(revision, context, kEntity, disciplineId, "delete", &old, nullptr);
        auto* deleted = event.mutable_discipline_deleted();
        deleted->set_competition_id(old.competition_id());
        deleted->set_discipline_id(disciplineId);
        return true;
    });
}

std::vector<v1::Discipline> Store::setDisciplineOrder(std::int64_t competitionId,
                                                      const v1::SetDisciplineOrderRequest& request,
                                                      const ChangeContext& context)
{
    return write([&](std::int64_t revision, v1::Event& event) {
        detail::requireSetup(requireCompetition(competitionId), "the running order cannot be changed");
        const auto current = listDisciplines(competitionId);

        std::set<std::int64_t> expected;
        for (const auto& d : current) {
            expected.insert(d.id());
        }
        const std::set<std::int64_t> given(request.discipline_ids().begin(), request.discipline_ids().end());
        if (given != expected || static_cast<std::size_t>(request.discipline_ids_size()) != current.size()) {
            throw ValidationError("the order must contain every discipline of the competition exactly once");
        }

        v1::DisciplineList old;
        for (const auto& d : current) {
            *old.add_disciplines() = d;
        }
        for (int i = 0; i < request.discipline_ids_size(); ++i) {
            db_.prepare("UPDATE discipline SET position = ? WHERE id = ?")
                .bind(1, i)
                .bind(2, request.discipline_ids(i))
                .run();
        }
        auto updated = listDisciplines(competitionId);

        v1::DisciplineList now;
        for (const auto& d : updated) {
            *now.add_disciplines() = d;
        }
        writeAudit(revision, context, "competition", competitionId, "reorder_disciplines", &old, &now);

        auto* reordered = event.mutable_disciplines_reordered();
        reordered->set_competition_id(competitionId);
        *reordered->mutable_discipline_ids() = request.discipline_ids();
        return updated;
    });
}

}  // namespace tempo::storage
