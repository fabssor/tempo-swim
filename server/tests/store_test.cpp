#include "storage/store.h"

#include <drogon/drogon_test.h>

using tempo::NotFoundError;
using tempo::ValidationError;
using tempo::storage::Store;

namespace {

const tempo::storage::ChangeContext kCtx{"test"};

tempo::v1::CreateCompetitionRequest competitionRequest(std::string name, std::string date = "",
                                                      std::string location = "")
{
    tempo::v1::CreateCompetitionRequest r;
    r.set_name(std::move(name));
    r.set_date(std::move(date));
    r.set_location(std::move(location));
    return r;
}

tempo::v1::CreateDisciplineRequest disciplineRequest(int distance, tempo::v1::Stroke stroke, int lanes = 6)
{
    tempo::v1::CreateDisciplineRequest r;
    r.set_distance_m(distance);
    r.set_stroke(stroke);
    r.set_lane_count(lanes);
    return r;
}

std::vector<std::int64_t> ids(const tempo::v1::CompetitionDetails& details)
{
    std::vector<std::int64_t> result;
    for (const auto& d : details.disciplines()) {
        result.push_back(d.id());
    }
    return result;
}

}  // namespace

DROGON_TEST(StoreStartsEmpty)
{
    Store store(":memory:");
    CHECK(store.revision() == 0);
    CHECK(store.listCompetitions().empty());
}

DROGON_TEST(StoreCreateCompetitionBumpsRevisionAndPublishes)
{
    Store store(":memory:");
    std::vector<tempo::v1::Event> events;
    store.setCommitListener([&](const tempo::v1::Event& e) { events.push_back(e); });

    auto first = store.createCompetition(competitionRequest("  Club Championship ", "2027-03-14", "City Pool"), kCtx);
    auto second = store.createCompetition(competitionRequest("Autumn Meet"), kCtx);

    CHECK(first.id() > 0);
    CHECK(first.name() == "Club Championship");
    CHECK(first.revision() == 1);
    CHECK(second.revision() == 2);
    CHECK(store.revision() == 2);
    CHECK(store.listCompetitions().size() == 2);

    REQUIRE(events.size() == 2);
    CHECK(events[0].revision() == 1);
    CHECK(events[0].has_competition_changed());
    CHECK(events[0].competition_changed().competition().id() == first.id());
}

DROGON_TEST(StoreRejectsInvalidCompetition)
{
    Store store(":memory:");
    CHECK_THROWS_AS(store.createCompetition(competitionRequest("   "), kCtx), ValidationError);
    CHECK_THROWS_AS(store.createCompetition(competitionRequest("Meet", "14.03.2027"), kCtx), ValidationError);
    CHECK(store.revision() == 0);
}

DROGON_TEST(StoreUpdateAndDeleteCompetition)
{
    Store store(":memory:");
    std::vector<tempo::v1::Event> events;
    store.setCommitListener([&](const tempo::v1::Event& e) { events.push_back(e); });
    auto c = store.createCompetition(competitionRequest("Old"), kCtx);
    store.createDiscipline(c.id(), disciplineRequest(50, tempo::v1::STROKE_FREESTYLE), kCtx);

    tempo::v1::UpdateCompetitionRequest update;
    update.set_name("New");
    update.set_date("2027-05-01");
    auto updated = store.updateCompetition(c.id(), update, kCtx);
    CHECK(updated.name() == "New");
    CHECK(updated.revision() == 3);

    store.deleteCompetition(c.id(), kCtx);
    CHECK(store.listCompetitions().empty());
    CHECK(events.back().competition_deleted().competition_id() == c.id());
    CHECK_THROWS_AS(store.getCompetitionDetails(c.id()), NotFoundError);
    CHECK_THROWS_AS(store.updateCompetition(c.id(), update, kCtx), NotFoundError);

    // A failed write does not consume a revision.
    CHECK(store.revision() == 4);
}

DROGON_TEST(StoreAgeGroups)
{
    Store store(":memory:");
    auto c = store.createCompetition(competitionRequest("Meet"), kCtx);

    tempo::v1::SetAgeGroupsRequest request;
    request.add_age_groups()->set_max_age(9);
    auto* top = request.add_age_groups();
    top->set_min_age(10);

    auto updated = store.setAgeGroups(c.id(), request, kCtx);
    REQUIRE(updated.age_groups_size() == 2);
    CHECK(!updated.age_groups(0).has_min_age());
    CHECK(updated.age_groups(0).max_age() == 9);
    CHECK(updated.age_groups(1).min_age() == 10);
    CHECK(!updated.age_groups(1).has_max_age());

    // Persisted and returned by reads.
    auto read = store.getCompetitionDetails(c.id()).competition();
    REQUIRE(read.age_groups_size() == 2);
    CHECK(!read.age_groups(1).has_max_age());

    // Invalid groups are rejected, nothing changes.
    tempo::v1::SetAgeGroupsRequest overlapping;
    overlapping.add_age_groups()->set_max_age(10);
    overlapping.add_age_groups()->set_min_age(10);
    CHECK_THROWS_AS(store.setAgeGroups(c.id(), overlapping, kCtx), ValidationError);
    CHECK(store.getCompetitionDetails(c.id()).competition().age_groups_size() == 2);
}

DROGON_TEST(StoreDisciplines)
{
    Store store(":memory:");
    std::vector<tempo::v1::Event> events;
    store.setCommitListener([&](const tempo::v1::Event& e) { events.push_back(e); });
    auto c = store.createCompetition(competitionRequest("Meet"), kCtx);

    auto free50 = store.createDiscipline(c.id(), disciplineRequest(50, tempo::v1::STROKE_FREESTYLE), kCtx);
    auto back50 = store.createDiscipline(c.id(), disciplineRequest(50, tempo::v1::STROKE_BACKSTROKE, 8), kCtx);
    auto breast100 = store.createDiscipline(c.id(), disciplineRequest(100, tempo::v1::STROKE_BREASTSTROKE), kCtx);
    CHECK(free50.position() == 0);
    CHECK(back50.position() == 1);
    CHECK(back50.lane_count() == 8);
    CHECK(events.back().discipline_changed().discipline().id() == breast100.id());

    // Duplicates are rejected, also when updating into an existing one.
    CHECK_THROWS_AS(store.createDiscipline(c.id(), disciplineRequest(50, tempo::v1::STROKE_FREESTYLE), kCtx),
                    ValidationError);
    tempo::v1::UpdateDisciplineRequest update;
    update.set_distance_m(50);
    update.set_stroke(tempo::v1::STROKE_FREESTYLE);
    update.set_lane_count(6);
    CHECK_THROWS_AS(store.updateDiscipline(back50.id(), update, kCtx), ValidationError);
    // Updating a discipline to its own values is fine.
    CHECK(store.updateDiscipline(free50.id(), update, kCtx).distance_m() == 50);

    // Unknown competition.
    CHECK_THROWS_AS(store.createDiscipline(999, disciplineRequest(200, tempo::v1::STROKE_MEDLEY), kCtx),
                    NotFoundError);

    // Reorder.
    tempo::v1::SetDisciplineOrderRequest order;
    for (auto id : {breast100.id(), free50.id(), back50.id()}) {
        order.add_discipline_ids(id);
    }
    store.setDisciplineOrder(c.id(), order, kCtx);
    CHECK((ids(store.getCompetitionDetails(c.id())) ==
           std::vector<std::int64_t>{breast100.id(), free50.id(), back50.id()}));
    CHECK(events.back().disciplines_reordered().discipline_ids_size() == 3);

    tempo::v1::SetDisciplineOrderRequest incomplete;
    incomplete.add_discipline_ids(free50.id());
    CHECK_THROWS_AS(store.setDisciplineOrder(c.id(), incomplete, kCtx), ValidationError);
    tempo::v1::SetDisciplineOrderRequest duplicated;
    for (auto id : {free50.id(), free50.id(), back50.id()}) {
        duplicated.add_discipline_ids(id);
    }
    CHECK_THROWS_AS(store.setDisciplineOrder(c.id(), duplicated, kCtx), ValidationError);

    // Delete closes the gap in the running order.
    store.deleteDiscipline(free50.id(), kCtx);
    auto details = store.getCompetitionDetails(c.id());
    REQUIRE(details.disciplines_size() == 2);
    CHECK(details.disciplines(0).id() == breast100.id());
    CHECK(details.disciplines(0).position() == 0);
    CHECK(details.disciplines(1).position() == 1);
    CHECK(events.back().discipline_deleted().discipline_id() == free50.id());
    CHECK_THROWS_AS(store.deleteDiscipline(free50.id(), kCtx), NotFoundError);
}
