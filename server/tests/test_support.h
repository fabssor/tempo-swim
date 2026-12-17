#pragma once

// Helpers shared by the test files: request builders, a temporary database
// file and an event recorder.

#include "storage/store.h"

#include <drogon/drogon_test.h>

#include <atomic>
#include <cstdint>
#include <filesystem>
#include <initializer_list>
#include <memory>
#include <optional>
#include <random>
#include <string>
#include <vector>

namespace tempo::test {

namespace v1 = tempo::v1;

// The test case, for helpers that use CHECK: name the parameter TEST_CTX.
using TestCase = std::shared_ptr<drogon::test::Case>;

inline const storage::ChangeContext kCtx{"test"};

// A database file in the temp folder; deleted with its WAL files at the end.
class TempDatabase {
public:
    TempDatabase()
    {
        static std::atomic<int> counter{0};
        const auto name = "tempo_test_" + std::to_string(std::random_device{}()) + "_" + std::to_string(counter++);
        path_ = (std::filesystem::temp_directory_path() / (name + ".db")).string();
        remove();
    }
    ~TempDatabase() { remove(); }
    TempDatabase(const TempDatabase&) = delete;
    TempDatabase& operator=(const TempDatabase&) = delete;

    const std::string& path() const { return path_; }

private:
    void remove() const
    {
        for (const auto* suffix : {"", "-wal", "-shm"}) {
            std::error_code ignored;
            std::filesystem::remove(path_ + suffix, ignored);
        }
    }

    std::string path_;
};

// Collects every event a store publishes.
struct EventLog {
    explicit EventLog(storage::Store& store)
    {
        store.setCommitListener([this](const v1::Event& e) { events.push_back(e); });
    }

    std::vector<v1::Event> events;
};

// --- Request builders --------------------------------------------------------

inline v1::CreateCompetitionRequest competitionRequest(std::string name, std::string date = "",
                                                      std::string location = "")
{
    v1::CreateCompetitionRequest r;
    r.set_name(std::move(name));
    r.set_date(std::move(date));
    r.set_location(std::move(location));
    return r;
}

inline v1::CreateDisciplineRequest disciplineRequest(int distance, v1::Stroke stroke = v1::STROKE_FREESTYLE,
                                                     int lanes = 6)
{
    v1::CreateDisciplineRequest r;
    r.set_distance_m(distance);
    r.set_stroke(stroke);
    r.set_lane_count(lanes);
    return r;
}

inline v1::CreateParticipantRequest personRequest(std::string first, std::string last, int birthYear = 2014,
                                                  v1::Gender gender = v1::GENDER_FEMALE, std::int64_t clubId = 0,
                                                  std::initializer_list<std::int64_t> disciplineIds = {})
{
    v1::CreateParticipantRequest r;
    r.set_first_name(std::move(first));
    r.set_last_name(std::move(last));
    r.set_birth_year(birthYear);
    r.set_gender(gender);
    r.set_club_id(clubId);
    for (auto id : disciplineIds) {
        r.add_discipline_ids(id);
    }
    return r;
}

inline v1::SetResultRequest resultRequest(v1::ResultStatus status, int timeMs = 0, std::string reason = "")
{
    v1::SetResultRequest r;
    r.set_status(status);
    r.set_time_ms(timeMs);
    r.set_dsq_reason(std::move(reason));
    return r;
}

inline v1::AgeGroup ageGroup(std::optional<int> min, std::optional<int> max)
{
    v1::AgeGroup g;
    if (min) {
        g.set_min_age(*min);
    }
    if (max) {
        g.set_max_age(*max);
    }
    return g;
}

inline v1::Heat heat(int ageGroupIndex, v1::Gender gender,
                     std::initializer_list<std::pair<int, std::int64_t>> lanes)
{
    v1::Heat h;
    h.set_age_group_index(ageGroupIndex);
    h.set_gender(gender);
    for (const auto& [lane, id] : lanes) {
        auto* entry = h.add_lanes();
        entry->set_lane(lane);
        entry->set_participant_id(id);
    }
    return h;
}

// --- Shortcuts that create entities and return their id ---------------------

inline std::int64_t newCompetition(storage::Store& store, const std::string& name = "Meet",
                                   const std::string& date = "")
{
    return store.createCompetition(competitionRequest(name, date), kCtx).id();
}

// Starts the competition: the setup is locked and results can be entered.
inline void startCompetition(storage::Store& store, std::int64_t competitionId, bool started = true)
{
    v1::SetStartedRequest request;
    request.set_started(started);
    store.setStarted(competitionId, request, kCtx);
}

inline std::int64_t newDiscipline(storage::Store& store, std::int64_t competitionId, int distance,
                                  v1::Stroke stroke = v1::STROKE_FREESTYLE, int lanes = 6)
{
    return store.createDiscipline(competitionId, disciplineRequest(distance, stroke, lanes), kCtx).id();
}

inline std::int64_t newClub(storage::Store& store, std::int64_t competitionId, const std::string& name)
{
    v1::CreateClubRequest r;
    r.set_name(name);
    return store.createClub(competitionId, r, kCtx).id();
}

}  // namespace tempo::test
