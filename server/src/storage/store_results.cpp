#include "domain/rules.h"
#include "storage/store_internal.h"

namespace tempo::storage {

namespace {

constexpr std::string_view kEntity = "result";  // entity id: the participant

constexpr std::string_view kSelect =
    "SELECT d.competition_id, r.discipline_id, r.participant_id, r.status, r.time_ms, r.dsq_reason, r.revision "
    "FROM result r JOIN discipline d ON d.id = r.discipline_id ";

v1::Result readResult(const Statement& stmt)
{
    v1::Result result;
    result.set_competition_id(stmt.columnInt64(0));
    result.set_discipline_id(stmt.columnInt64(1));
    result.set_participant_id(stmt.columnInt64(2));
    result.set_status(static_cast<v1::ResultStatus>(stmt.columnInt64(3)));
    result.set_time_ms(static_cast<std::int32_t>(stmt.columnInt64(4)));
    result.set_dsq_reason(stmt.columnText(5));
    result.set_revision(stmt.columnInt64(6));
    return result;
}

}  // namespace

// --- Readers (caller holds mutex_) ---------------------------------------------

std::optional<v1::Result> Store::findResult(std::int64_t disciplineId, std::int64_t participantId)
{
    auto stmt = db_.prepare(std::string(kSelect) + "WHERE r.discipline_id = ? AND r.participant_id = ?");
    stmt.bind(1, disciplineId).bind(2, participantId);
    if (!stmt.step()) {
        return std::nullopt;
    }
    return readResult(stmt);
}

std::vector<std::int64_t> Store::resultDisciplinesOf(std::int64_t participantId)
{
    auto stmt = db_.prepare("SELECT discipline_id FROM result WHERE participant_id = ? ORDER BY discipline_id");
    stmt.bind(1, participantId);
    std::vector<std::int64_t> disciplines;
    while (stmt.step()) {
        disciplines.push_back(stmt.columnInt64(0));
    }
    return disciplines;
}

std::set<std::int64_t> Store::resultParticipantsIn(std::int64_t disciplineId)
{
    auto stmt = db_.prepare("SELECT participant_id FROM result WHERE discipline_id = ?");
    stmt.bind(1, disciplineId);
    std::set<std::int64_t> participants;
    while (stmt.step()) {
        participants.insert(stmt.columnInt64(0));
    }
    return participants;
}

// --- Public API ------------------------------------------------------------------

v1::ResultList Store::listResults(std::int64_t competitionId)
{
    std::lock_guard lock(mutex_);
    requireCompetition(competitionId);
    auto stmt = db_.prepare(std::string(kSelect) +
                            "WHERE d.competition_id = ? ORDER BY d.position, r.participant_id");
    stmt.bind(1, competitionId);
    v1::ResultList list;
    while (stmt.step()) {
        *list.add_results() = readResult(stmt);
    }
    return list;
}

v1::Result Store::setResult(std::int64_t disciplineId, std::int64_t participantId,
                            const v1::SetResultRequest& request, const ChangeContext& context)
{
    const auto reason = detail::trimmed(request.dsq_reason());
    domain::validateResult(request.status(), request.time_ms(), reason);

    return write([&](std::int64_t revision, v1::Event& event) {
        const auto discipline = requireDiscipline(disciplineId);
        if (!requireCompetition(discipline.competition_id()).started()) {
            throw ValidationError("results can be entered once the competition has started");
        }
        auto registered =
            db_.prepare("SELECT 1 FROM registration WHERE participant_id = ? AND discipline_id = ?");
        registered.bind(1, participantId).bind(2, disciplineId);
        if (!registered.step()) {
            throw ValidationError("participant " + std::to_string(participantId) +
                                  " is not registered for this discipline");
        }

        const auto old = findResult(disciplineId, participantId);
        v1::Result result;
        result.set_competition_id(discipline.competition_id());
        result.set_discipline_id(disciplineId);
        result.set_participant_id(participantId);
        result.set_status(request.status());
        result.set_time_ms(request.time_ms());
        result.set_dsq_reason(reason);
        result.set_revision(revision);

        db_.prepare(
               "INSERT INTO result (participant_id, discipline_id, status, time_ms, dsq_reason, revision) "
               "VALUES (?, ?, ?, ?, ?, ?) ON CONFLICT (participant_id, discipline_id) DO UPDATE SET "
               "status = excluded.status, time_ms = excluded.time_ms, dsq_reason = excluded.dsq_reason, "
               "revision = excluded.revision")
            .bind(1, participantId)
            .bind(2, disciplineId)
            .bind(3, static_cast<std::int64_t>(result.status()))
            .bind(4, result.time_ms())
            .bind(5, result.dsq_reason())
            .bind(6, revision)
            .run();

        writeAudit(revision, context, kEntity, participantId, old ? "update" : "create", old ? &*old : nullptr,
                   &result);
        *event.mutable_result_changed()->mutable_result() = result;
        return result;
    });
}

void Store::deleteResult(std::int64_t disciplineId, std::int64_t participantId, const ChangeContext& context)
{
    write([&](std::int64_t revision, v1::Event& event) {
        const auto old = findResult(disciplineId, participantId);
        if (!old) {
            throw NotFoundError("there is no result of participant " + std::to_string(participantId) +
                                " in discipline " + std::to_string(disciplineId));
        }
        if (!requireCompetition(old->competition_id()).started()) {
            throw ValidationError("results can be cleared once the competition has started");
        }
        db_.prepare("DELETE FROM result WHERE participant_id = ? AND discipline_id = ?")
            .bind(1, participantId)
            .bind(2, disciplineId)
            .run();
        writeAudit(revision, context, kEntity, participantId, "delete", &*old, nullptr);
        auto* deleted = event.mutable_result_deleted();
        deleted->set_competition_id(old->competition_id());
        deleted->set_discipline_id(disciplineId);
        deleted->set_participant_id(participantId);
        return true;
    });
}

}  // namespace tempo::storage
