#include "domain/heats.h"
#include "domain/rules.h"
#include "storage/store_internal.h"

#include <map>
#include <set>

namespace tempo::storage {

namespace {

constexpr std::string_view kEntity = "participant";
constexpr std::string_view kColumns = "id, competition_id, first_name, last_name, birth_year, gender, club_id, revision";

// Reads a participant row without its registrations.
v1::Participant readParticipantRow(const Statement& stmt)
{
    v1::Participant p;
    p.set_id(stmt.columnInt64(0));
    p.set_competition_id(stmt.columnInt64(1));
    p.set_first_name(stmt.columnText(2));
    p.set_last_name(stmt.columnText(3));
    p.set_birth_year(static_cast<std::int32_t>(stmt.columnInt64(4)));
    p.set_gender(static_cast<v1::Gender>(stmt.columnInt64(5)));
    p.set_club_id(stmt.columnIsNull(6) ? 0 : stmt.columnInt64(6));
    p.set_revision(stmt.columnInt64(7));
    return p;
}

// Registrations of all participants matching `where` (a condition on r/p with
// one parameter), in running order.
std::map<std::int64_t, std::vector<std::int64_t>> readRegistrations(Database& db, std::string_view where,
                                                                     std::int64_t param)
{
    auto stmt = db.prepare(
        "SELECT r.participant_id, r.discipline_id FROM registration r "
        "JOIN discipline d ON d.id = r.discipline_id JOIN participant p ON p.id = r.participant_id WHERE " +
        std::string(where) + " ORDER BY d.position, d.id");
    stmt.bind(1, param);
    std::map<std::int64_t, std::vector<std::int64_t>> result;
    while (stmt.step()) {
        result[stmt.columnInt64(0)].push_back(stmt.columnInt64(1));
    }
    return result;
}

// Registrations of one participant, in running order.
std::vector<std::int64_t> readRegistrationsOf(Database& db, std::int64_t participantId)
{
    auto all = readRegistrations(db, "r.participant_id = ?", participantId);
    return std::move(all[participantId]);
}

void bindClub(Statement& stmt, int index, std::int64_t clubId)
{
    clubId == 0 ? stmt.bindNull(index) : stmt.bind(index, clubId);
}

std::string displayName(const v1::Participant& p)
{
    return p.first_name() + " " + p.last_name() + " (" + std::to_string(p.birth_year()) + ")";
}

std::string heatCountText(std::size_t count)
{
    return count == 1 ? "a heat" : std::to_string(count) + " heats";
}

}  // namespace

// --- Readers (caller holds mutex_) -------------------------------------------

std::optional<v1::Participant> Store::findParticipant(std::int64_t participantId)
{
    auto stmt = db_.prepare("SELECT " + std::string(kColumns) + " FROM participant WHERE id = ?");
    stmt.bind(1, participantId);
    if (!stmt.step()) {
        return std::nullopt;
    }
    auto participant = readParticipantRow(stmt);
    for (auto id : readRegistrationsOf(db_, participantId)) {
        participant.add_discipline_ids(id);
    }
    return participant;
}

v1::Participant Store::requireParticipant(std::int64_t participantId)
{
    auto participant = findParticipant(participantId);
    if (!participant) {
        throw NotFoundError("participant " + std::to_string(participantId) + " not found");
    }
    return std::move(*participant);
}

std::vector<v1::Participant> Store::queryParticipants(std::int64_t competitionId)
{
    auto registrations = readRegistrations(db_, "p.competition_id = ?", competitionId);
    auto stmt = db_.prepare("SELECT " + std::string(kColumns) +
                            " FROM participant WHERE competition_id = ? "
                            "ORDER BY last_name COLLATE NOCASE, first_name COLLATE NOCASE, id");
    stmt.bind(1, competitionId);
    std::vector<v1::Participant> result;
    while (stmt.step()) {
        auto participant = readParticipantRow(stmt);
        for (auto id : registrations[participant.id()]) {
            participant.add_discipline_ids(id);
        }
        result.push_back(std::move(participant));
    }
    return result;
}

// Same person = same first name, last name and birth year (names ignoring
// case for ASCII letters).
void Store::checkDuplicateParticipant(std::int64_t competitionId, const v1::Participant& participant)
{
    auto stmt = db_.prepare(
        "SELECT 1 FROM participant WHERE competition_id = ? AND first_name = ? COLLATE NOCASE "
        "AND last_name = ? COLLATE NOCASE AND birth_year = ? AND id != ?");
    stmt.bind(1, competitionId)
        .bind(2, participant.first_name())
        .bind(3, participant.last_name())
        .bind(4, participant.birth_year())
        .bind(5, participant.id());
    if (stmt.step()) {
        throw ValidationError(displayName(participant) + " already exists in this competition");
    }
}

void Store::checkClub(const v1::Participant& participant)
{
    if (participant.club_id() == 0) {
        return;
    }
    const auto club = findClub(participant.club_id());
    if (!club || club->competition_id() != participant.competition_id()) {
        throw ValidationError("club " + std::to_string(participant.club_id()) + " does not belong to the competition");
    }
}

// Inserts the personal data (no registrations) and sets id and revision.
void Store::insertParticipant(v1::Participant& participant, std::int64_t revision)
{
    auto insert = db_.prepare(
        "INSERT INTO participant (competition_id, first_name, last_name, birth_year, gender, club_id, revision) "
        "VALUES (?, ?, ?, ?, ?, ?, ?)");
    insert.bind(1, participant.competition_id())
        .bind(2, participant.first_name())
        .bind(3, participant.last_name())
        .bind(4, participant.birth_year())
        .bind(5, static_cast<std::int64_t>(participant.gender()));
    bindClub(insert, 6, participant.club_id());
    insert.bind(7, revision).run();
    participant.set_id(db_.lastInsertRowId());
    participant.set_revision(revision);
}

// Replaces the registrations of `participant` (already stored) and updates
// its discipline_ids to the new state in running order.
void Store::writeRegistrations(v1::Participant& participant,
                               const google::protobuf::RepeatedField<std::int64_t>& disciplineIds)
{
    std::set<std::int64_t> unique;
    for (auto id : disciplineIds) {
        if (!unique.insert(id).second) {
            throw ValidationError("discipline " + std::to_string(id) + " is listed twice");
        }
        const auto discipline = findDiscipline(id);
        if (!discipline || discipline->competition_id() != participant.competition_id()) {
            throw ValidationError("discipline " + std::to_string(id) + " does not belong to the competition");
        }
    }

    db_.prepare("DELETE FROM registration WHERE participant_id = ?").bind(1, participant.id()).run();
    for (auto id : unique) {
        db_.prepare("INSERT INTO registration (participant_id, discipline_id) VALUES (?, ?)")
            .bind(1, participant.id())
            .bind(2, id)
            .run();
    }
    participant.clear_discipline_ids();
    for (auto id : readRegistrationsOf(db_, participant.id())) {
        participant.add_discipline_ids(id);
    }
}

// --- Personal data shared by create and update ---------------------------------

namespace {

template <typename Request>
void applyFields(const Request& request, v1::Participant& participant)
{
    participant.set_first_name(detail::trimmed(request.first_name()));
    participant.set_last_name(detail::trimmed(request.last_name()));
    participant.set_birth_year(request.birth_year());
    participant.set_gender(request.gender());
    participant.set_club_id(request.club_id());
    // The current year is the upper bound for birth years.
    domain::validateParticipant(participant.first_name(), participant.last_name(), participant.birth_year(),
                                participant.gender(), domain::currentYear());
}

}  // namespace

// --- Public API ------------------------------------------------------------------

std::vector<v1::Participant> Store::listParticipants(std::int64_t competitionId)
{
    std::lock_guard lock(mutex_);
    requireCompetition(competitionId);
    return queryParticipants(competitionId);
}

v1::Participant Store::createParticipant(std::int64_t competitionId, const v1::CreateParticipantRequest& request,
                                         const ChangeContext& context)
{
    v1::Participant participant;
    participant.set_competition_id(competitionId);
    applyFields(request, participant);

    return write([&](std::int64_t revision, v1::Event& event) {
        requireCompetition(competitionId);
        checkClub(participant);
        checkDuplicateParticipant(competitionId, participant);

        insertParticipant(participant, revision);
        writeRegistrations(participant, request.discipline_ids());

        writeAudit(revision, context, kEntity, participant.id(), "create", nullptr, &participant);
        *event.mutable_participant_changed()->mutable_participant() = participant;
        return participant;
    });
}

v1::Participant Store::updateParticipant(std::int64_t participantId, const v1::UpdateParticipantRequest& request,
                                         const ChangeContext& context)
{
    v1::Participant validated;  // validate before taking the lock
    applyFields(request, validated);

    return write([&](std::int64_t revision, v1::Event& event) {
        const auto old = requireParticipant(participantId);
        auto participant = old;
        applyFields(request, participant);
        participant.set_revision(revision);
        checkClub(participant);
        checkDuplicateParticipant(participant.competition_id(), participant);
        const auto competition = requireCompetition(participant.competition_id());
        const auto heats = heatDisciplinesOf(participantId);
        if (competition.started()) {
            const auto year = domain::referenceYear(competition.date(), domain::currentYear());
            if ((!heats.empty() || !resultDisciplinesOf(participantId).empty()) &&
                domain::categoryOf(competition.age_groups(), year, old) !=
                    domain::categoryOf(competition.age_groups(), year, participant)) {
                throw ValidationError("the competition has started: " + displayName(old) +
                                      " has a lane or a result, so the category cannot change");
            }
        }

        auto update = db_.prepare(
            "UPDATE participant SET first_name = ?, last_name = ?, birth_year = ?, gender = ?, club_id = ?, "
            "revision = ? WHERE id = ?");
        update.bind(1, participant.first_name())
            .bind(2, participant.last_name())
            .bind(3, participant.birth_year())
            .bind(4, static_cast<std::int64_t>(participant.gender()));
        bindClub(update, 5, participant.club_id());
        update.bind(6, revision).bind(7, participantId).run();
        for (const auto disciplineId : heats) {
            pruneHeats(competition, requireDiscipline(disciplineId), revision, context, event);
        }

        writeAudit(revision, context, kEntity, participantId, "update", &old, &participant);
        *event.mutable_participant_changed()->mutable_participant() = participant;
        return participant;
    });
}

void Store::deleteParticipant(std::int64_t participantId, const ChangeContext& context)
{
    write([&](std::int64_t revision, v1::Event& event) {
        const auto old = requireParticipant(participantId);
        const auto competition = requireCompetition(old.competition_id());
        const auto heats = heatDisciplinesOf(participantId);
        if (competition.started()) {
            if (!heats.empty()) {
                throw ValidationError("the competition has started: " + displayName(old) + " is assigned to " +
                                      heatCountText(heats.size()) + "; remove them from the heats first");
            }
            if (!resultDisciplinesOf(participantId).empty()) {
                throw ValidationError(displayName(old) + " has results; clear them first");
            }
        }
        // Unregistered first, so that the lanes go with an event and a log entry.
        db_.prepare("DELETE FROM registration WHERE participant_id = ?").bind(1, participantId).run();
        for (const auto disciplineId : heats) {
            pruneHeats(competition, requireDiscipline(disciplineId), revision, context, event);
        }
        // The audit entry keeps the registrations.
        db_.prepare("DELETE FROM participant WHERE id = ?").bind(1, participantId).run();
        writeAudit(revision, context, kEntity, participantId, "delete", &old, nullptr);
        auto* deleted = event.mutable_participant_deleted();
        deleted->set_competition_id(old.competition_id());
        deleted->set_participant_id(participantId);
        return true;
    });
}

v1::Participant Store::setRegistrations(std::int64_t participantId, const v1::SetRegistrationsRequest& request,
                                        const ChangeContext& context)
{
    return write([&](std::int64_t revision, v1::Event& event) {
        const auto old = requireParticipant(participantId);
        const std::set<std::int64_t> kept(request.discipline_ids().begin(), request.discipline_ids().end());
        const auto competition = requireCompetition(old.competition_id());
        const auto heats = heatDisciplinesOf(participantId);
        if (competition.started()) {
            for (const auto disciplineId : heats) {
                if (!kept.contains(disciplineId)) {
                    throw ValidationError("the competition has started: " + displayName(old) +
                                          " is assigned to a heat of the discipline; remove them from the heat first");
                }
            }
            for (const auto disciplineId : resultDisciplinesOf(participantId)) {
                if (!kept.contains(disciplineId)) {
                    throw ValidationError(displayName(old) +
                                          " has a result in the discipline; clear the result first");
                }
            }
        }
        auto participant = old;
        writeRegistrations(participant, request.discipline_ids());
        participant.set_revision(revision);
        db_.prepare("UPDATE participant SET revision = ? WHERE id = ?")
            .bind(1, revision)
            .bind(2, participantId)
            .run();
        for (const auto disciplineId : heats) {
            pruneHeats(competition, requireDiscipline(disciplineId), revision, context, event);
        }

        writeAudit(revision, context, kEntity, participantId, "set_registrations", &old, &participant);
        *event.mutable_participant_changed()->mutable_participant() = participant;
        return participant;
    });
}

v1::ImportParticipantsResponse Store::importParticipants(std::int64_t competitionId,
                                                         const v1::ImportParticipantsRequest& request,
                                                         const ChangeContext& context)
{
    if (request.source_competition_id() == competitionId) {
        throw ValidationError("cannot import participants from the same competition");
    }

    return write([&](std::int64_t revision, v1::Event& event) {
        requireCompetition(competitionId);
        const auto sourceId = request.source_competition_id();
        if (!findCompetition(sourceId)) {
            throw ValidationError("source competition " + std::to_string(sourceId) + " not found");
        }

        auto candidates = queryParticipants(sourceId);
        if (request.participant_ids_size() > 0) {
            const std::set<std::int64_t> wanted(request.participant_ids().begin(), request.participant_ids().end());
            std::erase_if(candidates, [&](const v1::Participant& p) { return !wanted.contains(p.id()); });
            if (candidates.size() != wanted.size()) {
                throw ValidationError("some participants do not belong to the source competition");
            }
        }

        std::map<std::int64_t, std::string> sourceClubNames;
        for (const auto& club : queryClubs(sourceId)) {
            sourceClubNames[club.id()] = club.name();
        }

        v1::ImportParticipantsResponse response;
        std::map<std::int64_t, std::int64_t> clubMapping;  // source club id -> target club id
        for (const auto& source : candidates) {
            v1::Participant participant;
            participant.set_competition_id(competitionId);
            participant.set_first_name(source.first_name());
            participant.set_last_name(source.last_name());
            participant.set_birth_year(source.birth_year());
            participant.set_gender(source.gender());
            try {
                checkDuplicateParticipant(competitionId, participant);
            } catch (const ValidationError&) {
                response.set_skipped(response.skipped() + 1);
                continue;
            }

            if (source.club_id() != 0) {
                auto mapped = clubMapping.find(source.club_id());
                if (mapped == clubMapping.end()) {
                    const auto& name = sourceClubNames.at(source.club_id());
                    auto club = findClubByName(competitionId, name, 0);
                    if (!club) {
                        club = insertClub(competitionId, name, revision);
                        *response.add_clubs() = *club;
                    }
                    mapped = clubMapping.emplace(source.club_id(), club->id()).first;
                }
                participant.set_club_id(mapped->second);
            }

            insertParticipant(participant, revision);
            *response.add_participants() = std::move(participant);
        }

        writeAudit(revision, context, "competition", competitionId, "import_participants", nullptr, &response);
        auto* imported = event.mutable_participants_imported();
        imported->set_competition_id(competitionId);
        *imported->mutable_clubs() = response.clubs();
        *imported->mutable_participants() = response.participants();
        return response;
    });
}

}  // namespace tempo::storage
