#pragma once

#include "common/errors.h"
#include "storage/database.h"
#include "tempo/v1/api.pb.h"
#include "tempo/v1/competition.pb.h"
#include "tempo/v1/events.pb.h"
#include "tempo/v1/heat.pb.h"
#include "tempo/v1/participant.pb.h"
#include "tempo/v1/result.pb.h"

#include <cstdint>
#include <functional>
#include <mutex>
#include <optional>
#include <set>
#include <string>
#include <string_view>
#include <vector>

namespace tempo::storage {

// Who made a change; written to the audit log.
struct ChangeContext {
    std::string client;
};

// All reads and writes of the server's data go through the Store.
//
// Every write runs in one transaction that
//   1. changes the data,
//   2. increments the global revision,
//   3. writes an audit log entry,
// and after the commit exactly one event with that revision is passed to the
// commit listener (the EventHub). The listener is called while the store lock
// is held, so events are published in strict revision order.
//
// Thread-safe. The implementation is split by entity into store_*.cpp.
class Store {
public:
    using CommitListener = std::function<void(const v1::Event&)>;

    explicit Store(const std::string& databasePath);

    void setCommitListener(CommitListener listener);

    std::int64_t revision();

    // --- Competitions (store_competitions.cpp) ---
    std::vector<v1::Competition> listCompetitions();
    v1::CompetitionDetails getCompetitionDetails(std::int64_t competitionId);
    v1::Competition createCompetition(const v1::CreateCompetitionRequest& request, const ChangeContext& context);
    v1::Competition updateCompetition(std::int64_t competitionId, const v1::UpdateCompetitionRequest& request,
                                      const ChangeContext& context);
    void deleteCompetition(std::int64_t competitionId, const ChangeContext& context);
    v1::Competition setAgeGroups(std::int64_t competitionId, const v1::SetAgeGroupsRequest& request,
                                 const ChangeContext& context);
    // Starts the competition or goes back to setup (see SetStartedRequest).
    v1::Competition setStarted(std::int64_t competitionId, const v1::SetStartedRequest& request,
                               const ChangeContext& context);

    // --- Disciplines (store_disciplines.cpp) ---
    v1::Discipline createDiscipline(std::int64_t competitionId, const v1::CreateDisciplineRequest& request,
                                    const ChangeContext& context);
    v1::Discipline updateDiscipline(std::int64_t disciplineId, const v1::UpdateDisciplineRequest& request,
                                    const ChangeContext& context);
    void deleteDiscipline(std::int64_t disciplineId, const ChangeContext& context);
    std::vector<v1::Discipline> setDisciplineOrder(std::int64_t competitionId,
                                                   const v1::SetDisciplineOrderRequest& request,
                                                   const ChangeContext& context);

    // --- Clubs (store_clubs.cpp) ---
    std::vector<v1::Club> listClubs(std::int64_t competitionId);
    v1::Club createClub(std::int64_t competitionId, const v1::CreateClubRequest& request,
                        const ChangeContext& context);
    v1::Club updateClub(std::int64_t clubId, const v1::UpdateClubRequest& request, const ChangeContext& context);
    void deleteClub(std::int64_t clubId, const ChangeContext& context);

    // --- Participants and registrations (store_participants.cpp) ---
    std::vector<v1::Participant> listParticipants(std::int64_t competitionId);
    v1::Participant createParticipant(std::int64_t competitionId, const v1::CreateParticipantRequest& request,
                                      const ChangeContext& context);
    v1::Participant updateParticipant(std::int64_t participantId, const v1::UpdateParticipantRequest& request,
                                      const ChangeContext& context);
    void deleteParticipant(std::int64_t participantId, const ChangeContext& context);
    v1::Participant setRegistrations(std::int64_t participantId, const v1::SetRegistrationsRequest& request,
                                     const ChangeContext& context);
    v1::ImportParticipantsResponse importParticipants(std::int64_t competitionId,
                                                      const v1::ImportParticipantsRequest& request,
                                                      const ChangeContext& context);

    // --- Heats and lanes (store_heats.cpp) ---
    v1::HeatsList listHeats(std::int64_t competitionId);
    v1::DisciplineHeats seedHeats(std::int64_t disciplineId, const ChangeContext& context);
    v1::DisciplineHeats setHeats(std::int64_t disciplineId, const v1::SetHeatsRequest& request,
                                 const ChangeContext& context);

    // --- Results (store_results.cpp) ---
    v1::ResultList listResults(std::int64_t competitionId);
    v1::Result setResult(std::int64_t disciplineId, std::int64_t participantId, const v1::SetResultRequest& request,
                         const ChangeContext& context);
    void deleteResult(std::int64_t disciplineId, std::int64_t participantId, const ChangeContext& context);

private:
    // Runs `change(revision, event)` in a transaction with a fresh revision.
    // `change` modifies the data, writes the audit entry and fills the event.
    // Defined in store_internal.h.
    template <typename Change>
    auto write(Change&& change);

    void writeAudit(std::int64_t revision, const ChangeContext& context, std::string_view entity,
                    std::int64_t entityId, std::string_view action, const google::protobuf::Message* oldValue,
                    const google::protobuf::Message* newValue);

    // Readers; the caller holds mutex_.
    std::optional<v1::Competition> findCompetition(std::int64_t competitionId);
    v1::Competition requireCompetition(std::int64_t competitionId);
    std::optional<v1::Discipline> findDiscipline(std::int64_t disciplineId);
    v1::Discipline requireDiscipline(std::int64_t disciplineId);
    std::vector<v1::Discipline> listDisciplines(std::int64_t competitionId);
    void checkDuplicateDiscipline(std::int64_t competitionId, std::int32_t distance, v1::Stroke stroke,
                                  std::int64_t exceptId);
    std::optional<v1::Club> findClub(std::int64_t clubId);
    v1::Club requireClub(std::int64_t clubId);
    std::vector<v1::Club> queryClubs(std::int64_t competitionId);
    std::optional<v1::Club> findClubByName(std::int64_t competitionId, const std::string& name,
                                           std::int64_t exceptId);
    v1::Club insertClub(std::int64_t competitionId, const std::string& name, std::int64_t revision);
    std::optional<v1::Participant> findParticipant(std::int64_t participantId);
    v1::Participant requireParticipant(std::int64_t participantId);
    std::vector<v1::Participant> queryParticipants(std::int64_t competitionId);
    void checkClub(const v1::Participant& participant);
    void insertParticipant(v1::Participant& participant, std::int64_t revision);
    void checkDuplicateParticipant(std::int64_t competitionId, const v1::Participant& participant);
    void writeRegistrations(v1::Participant& participant,
                            const google::protobuf::RepeatedField<std::int64_t>& disciplineIds);

    v1::DisciplineHeats readHeats(const v1::Discipline& discipline);
    v1::DisciplineHeats writeHeats(const v1::Discipline& discipline, const std::vector<v1::Heat>& heats,
                                   std::int64_t revision);
    // After a change to the data: removes from the discipline's heats what no
    // longer fits, logs it and adds the new heats to the event.
    void pruneHeats(const v1::Competition& competition, const v1::Discipline& discipline, std::int64_t revision,
                    const ChangeContext& context, v1::Event& event);
    // Disciplines in which the participant has a lane.
    std::vector<std::int64_t> heatDisciplinesOf(std::int64_t participantId);
    std::optional<v1::Result> findResult(std::int64_t disciplineId, std::int64_t participantId);
    // Disciplines in which the participant has a result.
    std::vector<std::int64_t> resultDisciplinesOf(std::int64_t participantId);
    // Participants with a result in the discipline.
    std::set<std::int64_t> resultParticipantsIn(std::int64_t disciplineId);

    // Times are never lost by changing the setup (requirements §4.5). Each
    // throws a ValidationError naming the first swimmer it would affect.
    // Every swimmer with a result in the discipline who had a lane in
    // `before` still has one in `after`.
    void requireTimedLanesKept(const v1::Discipline& discipline, const v1::DisciplineHeats& before,
                               const std::vector<v1::Heat>& after);
    // No swimmer with a result changes category when the competition (age
    // groups, year) changes from `before` to `after`.
    void requireTimedCategoriesKept(const v1::Competition& before, const v1::Competition& after);

    std::mutex mutex_;
    Database db_;
    CommitListener listener_;
};

}  // namespace tempo::storage
