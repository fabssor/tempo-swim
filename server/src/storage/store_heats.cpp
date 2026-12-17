#include "domain/heats.h"
#include "storage/store_internal.h"

#include <algorithm>
#include <map>
#include <random>
#include <set>

namespace tempo::storage {

namespace {

constexpr std::string_view kEntity = "heats";  // entity id: the discipline

// Every participant registered for the discipline with their category
// (nullopt: age in a gap).
std::map<std::int64_t, std::optional<domain::Category>> registeredCategories(Database& db,
                                                                             const v1::Competition& competition,
                                                                             std::int64_t disciplineId)
{
    const auto year = domain::referenceYear(competition.date(), domain::currentYear());
    auto stmt = db.prepare(
        "SELECT p.id, p.birth_year, p.gender FROM participant p "
        "JOIN registration r ON r.participant_id = p.id WHERE r.discipline_id = ?");
    stmt.bind(1, disciplineId);
    std::map<std::int64_t, std::optional<domain::Category>> result;
    while (stmt.step()) {
        v1::Participant p;
        p.set_birth_year(static_cast<std::int32_t>(stmt.columnInt64(1)));
        p.set_gender(static_cast<v1::Gender>(stmt.columnInt64(2)));
        result.emplace(stmt.columnInt64(0), domain::categoryOf(competition.age_groups(), year, p));
    }
    return result;
}

}  // namespace

// --- Readers and writers (caller holds mutex_) ------------------------------

v1::DisciplineHeats Store::readHeats(const v1::Discipline& discipline)
{
    v1::DisciplineHeats result;
    result.set_discipline_id(discipline.id());
    result.set_competition_id(discipline.competition_id());

    auto revision = db_.prepare("SELECT heats_revision FROM discipline WHERE id = ?");
    revision.bind(1, discipline.id());
    if (revision.step()) {
        result.set_revision(revision.columnInt64(0));
    }

    std::map<std::int64_t, v1::Heat*> byNumber;
    auto heats =
        db_.prepare("SELECT number, age_group_index, gender FROM heat WHERE discipline_id = ? ORDER BY number");
    heats.bind(1, discipline.id());
    while (heats.step()) {
        auto* heat = result.add_heats();
        heat->set_number(static_cast<std::int32_t>(heats.columnInt64(0)));
        heat->set_age_group_index(static_cast<std::int32_t>(heats.columnInt64(1)));
        heat->set_gender(static_cast<v1::Gender>(heats.columnInt64(2)));
        byNumber[heat->number()] = heat;
    }

    auto lanes = db_.prepare(
        "SELECT heat_number, lane, participant_id FROM heat_lane WHERE discipline_id = ? ORDER BY heat_number, lane");
    lanes.bind(1, discipline.id());
    while (lanes.step()) {
        auto* entry = byNumber.at(lanes.columnInt64(0))->add_lanes();
        entry->set_lane(static_cast<std::int32_t>(lanes.columnInt64(1)));
        entry->set_participant_id(lanes.columnInt64(2));
    }
    return result;
}

// Replaces the heats of `discipline` with `heats` (numbered 1..n, lanes
// sorted) and returns the new state.
v1::DisciplineHeats Store::writeHeats(const v1::Discipline& discipline, const std::vector<v1::Heat>& heats,
                                      std::int64_t revision)
{
    // Lanes go with their heat (ON DELETE CASCADE).
    db_.prepare("DELETE FROM heat WHERE discipline_id = ?").bind(1, discipline.id()).run();
    for (const auto& heat : heats) {
        db_.prepare("INSERT INTO heat (discipline_id, number, age_group_index, gender) VALUES (?, ?, ?, ?)")
            .bind(1, discipline.id())
            .bind(2, heat.number())
            .bind(3, heat.age_group_index())
            .bind(4, static_cast<std::int64_t>(heat.gender()))
            .run();
        for (const auto& entry : heat.lanes()) {
            db_.prepare("INSERT INTO heat_lane (discipline_id, heat_number, lane, participant_id) VALUES (?, ?, ?, ?)")
                .bind(1, discipline.id())
                .bind(2, heat.number())
                .bind(3, entry.lane())
                .bind(4, entry.participant_id())
                .run();
        }
    }
    db_.prepare("UPDATE discipline SET heats_revision = ? WHERE id = ?")
        .bind(1, revision)
        .bind(2, discipline.id())
        .run();
    return readHeats(discipline);
}

void Store::pruneHeats(const v1::Competition& competition, const v1::Discipline& discipline, std::int64_t revision,
                       const ChangeContext& context, v1::Event& event)
{
    const auto old = readHeats(discipline);
    const auto pruned = domain::pruneHeats(old.heats(), discipline.lane_count(), competition.age_groups_size(),
                                           registeredCategories(db_, competition, discipline.id()));
    if (!pruned) {
        return;
    }
    requireTimedLanesKept(discipline, old, *pruned);
    const auto result = writeHeats(discipline, *pruned, revision);
    writeAudit(revision, context, kEntity, discipline.id(), "prune", &old, &result);
    *event.add_heats() = result;
}

void Store::requireTimedLanesKept(const v1::Discipline& discipline, const v1::DisciplineHeats& before,
                                  const std::vector<v1::Heat>& after)
{
    std::set<std::int64_t> kept;
    for (const auto& heat : after) {
        for (const auto& entry : heat.lanes()) {
            kept.insert(entry.participant_id());
        }
    }
    const auto timed = resultParticipantsIn(discipline.id());
    for (const auto& heat : before.heats()) {
        for (const auto& entry : heat.lanes()) {
            if (timed.contains(entry.participant_id()) && !kept.contains(entry.participant_id())) {
                throw ValidationError(detail::displayName(requireParticipant(entry.participant_id())) +
                                      " has a time in the discipline and keeps their lane");
            }
        }
    }
}

void Store::requireTimedCategoriesKept(const v1::Competition& before, const v1::Competition& after)
{
    const auto now = domain::currentYear();
    const auto yearBefore = domain::referenceYear(before.date(), now);
    const auto yearAfter = domain::referenceYear(after.date(), now);
    auto stmt = db_.prepare(
        "SELECT DISTINCT r.participant_id FROM result r JOIN discipline d ON d.id = r.discipline_id "
        "WHERE d.competition_id = ? ORDER BY r.participant_id");
    stmt.bind(1, before.id());
    std::vector<std::int64_t> timed;
    while (stmt.step()) {
        timed.push_back(stmt.columnInt64(0));
    }
    for (const auto participantId : timed) {
        const auto participant = requireParticipant(participantId);
        if (domain::categoryOf(before.age_groups(), yearBefore, participant) !=
            domain::categoryOf(after.age_groups(), yearAfter, participant)) {
            throw ValidationError(detail::displayName(participant) +
                                  " has a time, so their category cannot change");
        }
    }
}

std::vector<std::int64_t> Store::heatDisciplinesOf(std::int64_t participantId)
{
    auto stmt = db_.prepare("SELECT discipline_id FROM heat_lane WHERE participant_id = ? ORDER BY discipline_id");
    stmt.bind(1, participantId);
    std::vector<std::int64_t> result;
    while (stmt.step()) {
        result.push_back(stmt.columnInt64(0));
    }
    return result;
}

// --- Public API ------------------------------------------------------------------

v1::HeatsList Store::listHeats(std::int64_t competitionId)
{
    std::lock_guard lock(mutex_);
    requireCompetition(competitionId);
    v1::HeatsList list;
    for (const auto& discipline : listDisciplines(competitionId)) {
        *list.add_disciplines() = readHeats(discipline);
    }
    return list;
}

v1::DisciplineHeats Store::seedHeats(std::int64_t disciplineId, const ChangeContext& context)
{
    return write([&](std::int64_t revision, v1::Event& event) {
        const auto discipline = requireDiscipline(disciplineId);
        const auto competition = requireCompetition(discipline.competition_id());
        detail::requireSetup(competition, "the heats cannot be changed");
        const auto old = readHeats(discipline);

        std::vector<domain::SeedEntry> swimmers;
        for (const auto& [participantId, category] : registeredCategories(db_, competition, disciplineId)) {
            if (category) {
                swimmers.push_back({participantId, *category});
            }
        }
        std::mt19937 rng(std::random_device{}());
        const auto heats = domain::seedHeats(std::move(swimmers), discipline.lane_count(), rng);

        requireTimedLanesKept(discipline, old, heats);
        auto result = writeHeats(discipline, heats, revision);
        writeAudit(revision, context, kEntity, disciplineId, "seed", &old, &result);
        *event.mutable_heats_changed()->mutable_heats() = result;
        return result;
    });
}

v1::DisciplineHeats Store::setHeats(std::int64_t disciplineId, const v1::SetHeatsRequest& request,
                                    const ChangeContext& context)
{
    return write([&](std::int64_t revision, v1::Event& event) {
        const auto discipline = requireDiscipline(disciplineId);
        const auto competition = requireCompetition(discipline.competition_id());
        detail::requireSetup(competition, "the heats cannot be changed");
        domain::validateHeats(request.heats(), discipline.lane_count(), competition.age_groups_size(),
                              registeredCategories(db_, competition, disciplineId));

        std::vector<v1::Heat> heats(request.heats().begin(), request.heats().end());
        for (std::size_t i = 0; i < heats.size(); ++i) {
            auto& heat = heats[i];
            heat.set_number(static_cast<std::int32_t>(i + 1));
            std::sort(heat.mutable_lanes()->begin(), heat.mutable_lanes()->end(),
                      [](const v1::LaneAssignment& a, const v1::LaneAssignment& b) { return a.lane() < b.lane(); });
        }

        const auto old = readHeats(discipline);
        requireTimedLanesKept(discipline, old, heats);
        auto result = writeHeats(discipline, heats, revision);
        writeAudit(revision, context, kEntity, disciplineId, heats.empty() ? "clear" : "set", &old, &result);
        *event.mutable_heats_changed()->mutable_heats() = result;
        return result;
    });
}

}  // namespace tempo::storage
