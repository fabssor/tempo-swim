#include "domain/rules.h"
#include "storage/store.h"

#include <drogon/drogon_test.h>

using tempo::NotFoundError;
using tempo::ValidationError;
using tempo::storage::Store;
namespace v1 = tempo::v1;
namespace domain = tempo::domain;

namespace {

const tempo::storage::ChangeContext kCtx{"test"};

// Starts the competition: the setup is locked and results can be entered.
void startCompetition(Store& store, std::int64_t competitionId, bool started = true)
{
    tempo::v1::SetStartedRequest request;
    request.set_started(started);
    store.setStarted(competitionId, request, kCtx);
}

struct Fixture {
    Store store{":memory:"};
    std::int64_t competition = 0;
    std::int64_t discipline = 0;
    std::int64_t swimmer = 0;

    Fixture()
    {
        v1::CreateCompetitionRequest c;
        c.set_name("Meet");
        competition = store.createCompetition(c, kCtx).id();

        v1::CreateDisciplineRequest d;
        d.set_distance_m(50);
        d.set_stroke(v1::STROKE_FREESTYLE);
        d.set_lane_count(4);
        discipline = store.createDiscipline(competition, d, kCtx).id();

        v1::CreateParticipantRequest p;
        p.set_first_name("Anna");
        p.set_last_name("Adler");
        p.set_birth_year(2015);
        p.set_gender(v1::GENDER_FEMALE);
        p.add_discipline_ids(discipline);
        swimmer = store.createParticipant(competition, p, kCtx).id();
        startCompetition(store, competition);
    }
};

v1::SetResultRequest result(v1::ResultStatus status, int timeMs = 0, const std::string& reason = "")
{
    v1::SetResultRequest r;
    r.set_status(status);
    r.set_time_ms(timeMs);
    r.set_dsq_reason(reason);
    return r;
}

}  // namespace

DROGON_TEST(ResultRules)
{
    domain::validateResult(v1::RESULT_STATUS_OK, 29450, "");
    domain::validateResult(v1::RESULT_STATUS_OK, domain::kMaxTimeMs, "");
    domain::validateResult(v1::RESULT_STATUS_DNS, 0, "");
    domain::validateResult(v1::RESULT_STATUS_DSQ, 0, "false start");
    domain::validateResult(v1::RESULT_STATUS_DSQ, 0, "");

    CHECK_THROWS_AS(domain::validateResult(v1::RESULT_STATUS_UNSPECIFIED, 0, ""), ValidationError);
    CHECK_THROWS_AS(domain::validateResult(v1::RESULT_STATUS_OK, 0, ""), ValidationError);
    CHECK_THROWS_AS(domain::validateResult(v1::RESULT_STATUS_OK, -10, ""), ValidationError);
    CHECK_THROWS_AS(domain::validateResult(v1::RESULT_STATUS_OK, 29455, ""), ValidationError);
    CHECK_THROWS_AS(domain::validateResult(v1::RESULT_STATUS_OK, domain::kMaxTimeMs + 10, ""), ValidationError);
    CHECK_THROWS_AS(domain::validateResult(v1::RESULT_STATUS_DNF, 29450, ""), ValidationError);
    CHECK_THROWS_AS(domain::validateResult(v1::RESULT_STATUS_DNF, 0, "reason"), ValidationError);
    CHECK_THROWS_AS(domain::validateResult(v1::RESULT_STATUS_DSQ, 0, std::string(201, 'x')), ValidationError);
}

DROGON_TEST(ResultsStore)
{
    Fixture f;
    std::vector<v1::Event> events;
    f.store.setCommitListener([&](const v1::Event& e) { events.push_back(e); });

    const auto entered = f.store.setResult(f.discipline, f.swimmer, result(v1::RESULT_STATUS_OK, 29450), kCtx);
    CHECK(entered.competition_id() == f.competition);
    CHECK(entered.time_ms() == 29450);
    REQUIRE(events.size() == 1);
    CHECK(events[0].result_changed().result().time_ms() == 29450);
    CHECK(events[0].revision() == entered.revision());

    // Overwriting keeps one result.
    f.store.setResult(f.discipline, f.swimmer, result(v1::RESULT_STATUS_DSQ, 0, "  false start "), kCtx);
    auto list = f.store.listResults(f.competition);
    REQUIRE(list.results_size() == 1);
    CHECK(list.results(0).status() == v1::RESULT_STATUS_DSQ);
    CHECK(list.results(0).dsq_reason() == "false start");
    CHECK(list.results(0).time_ms() == 0);

    f.store.deleteResult(f.discipline, f.swimmer, kCtx);
    CHECK(f.store.listResults(f.competition).results_size() == 0);
    CHECK(events.back().result_deleted().participant_id() == f.swimmer);
    CHECK_THROWS_AS(f.store.deleteResult(f.discipline, f.swimmer, kCtx), NotFoundError);

    CHECK_THROWS_AS(f.store.setResult(f.discipline, f.swimmer + 1, result(v1::RESULT_STATUS_DNS), kCtx),
                    ValidationError);
    CHECK_THROWS_AS(f.store.setResult(f.discipline + 1, f.swimmer, result(v1::RESULT_STATUS_DNS), kCtx),
                    NotFoundError);
}

DROGON_TEST(ResultsAreEnteredOnceTheCompetitionStarted)
{
    Fixture f;
    startCompetition(f.store, f.competition, false);
    CHECK_THROWS_AS(f.store.setResult(f.discipline, f.swimmer, result(v1::RESULT_STATUS_DNS), kCtx),
                    ValidationError);
    startCompetition(f.store, f.competition);
    f.store.setResult(f.discipline, f.swimmer, result(v1::RESULT_STATUS_OK, 30000), kCtx);

    // Back to setup keeps the times, but none can be entered or cleared there.
    startCompetition(f.store, f.competition, false);
    CHECK(!f.store.getCompetitionDetails(f.competition).competition().started());
    CHECK(f.store.listResults(f.competition).results_size() == 1);
    CHECK_THROWS_AS(f.store.setResult(f.discipline, f.swimmer, result(v1::RESULT_STATUS_DNS), kCtx),
                    ValidationError);
    CHECK_THROWS_AS(f.store.deleteResult(f.discipline, f.swimmer, kCtx), ValidationError);
    startCompetition(f.store, f.competition);
    f.store.deleteResult(f.discipline, f.swimmer, kCtx);
    CHECK(f.store.listResults(f.competition).results_size() == 0);
}

DROGON_TEST(ResultsLockTheRegistration)
{
    Fixture f;
    f.store.setResult(f.discipline, f.swimmer, result(v1::RESULT_STATUS_DNF), kCtx);

    // Also in setup, a swimmer with a time stays registered and is not deleted.
    startCompetition(f.store, f.competition, false);
    CHECK_THROWS_AS(f.store.setRegistrations(f.swimmer, v1::SetRegistrationsRequest{}, kCtx), ValidationError);
    CHECK_THROWS_AS(f.store.deleteParticipant(f.swimmer, kCtx), ValidationError);
    CHECK(f.store.listResults(f.competition).results_size() == 1);

    startCompetition(f.store, f.competition);
    f.store.deleteResult(f.discipline, f.swimmer, kCtx);
    startCompetition(f.store, f.competition, false);
    f.store.deleteParticipant(f.swimmer, kCtx);

    // Deleting a competition takes its results with it.
    Fixture g;
    g.store.setResult(g.discipline, g.swimmer, result(v1::RESULT_STATUS_OK, 30000), kCtx);
    g.store.deleteCompetition(g.competition, kCtx);
}
