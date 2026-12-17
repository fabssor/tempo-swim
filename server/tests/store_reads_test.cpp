// What the store's reads return: sort orders, lists that span several
// entities, and ids that do not exist.

#include "common/proto_json.h"
#include "test_support.h"

#include <string>
#include <utility>
#include <vector>

using namespace tempo::test;
using tempo::NotFoundError;
using tempo::ValidationError;
using tempo::storage::Store;

DROGON_TEST(CompetitionsAreListedNewestFirst)
{
    Store store(":memory:");
    const auto june = newCompetition(store, "June", "2026-06-01");
    const auto undated = newCompetition(store, "Undated");
    const auto january = newCompetition(store, "January", "2027-01-15");
    const auto juneAgain = newCompetition(store, "June again", "2026-06-01");

    // Every competition comes with its own age groups.
    v1::SetAgeGroupsRequest two;
    *two.add_age_groups() = ageGroup(std::nullopt, 9);
    *two.add_age_groups() = ageGroup(10, std::nullopt);
    store.setAgeGroups(june, two, kCtx);
    v1::SetAgeGroupsRequest one;
    *one.add_age_groups() = ageGroup(8, 12);
    store.setAgeGroups(january, one, kCtx);

    // Latest date first; on the same date the newer one first; undated last.
    const auto list = store.listCompetitions();
    REQUIRE(list.size() == 4);
    CHECK(list[0].id() == january);
    CHECK(list[1].id() == juneAgain);
    CHECK(list[2].id() == june);
    CHECK(list[3].id() == undated);

    REQUIRE(list[0].age_groups_size() == 1);
    CHECK(list[0].age_groups(0).min_age() == 8);
    CHECK(list[0].age_groups(0).max_age() == 12);
    CHECK(list[1].age_groups_size() == 0);
    REQUIRE(list[2].age_groups_size() == 2);
    CHECK(!list[2].age_groups(0).has_min_age());
    CHECK(list[2].age_groups(1).min_age() == 10);
    CHECK(!list[2].age_groups(1).has_max_age());
    CHECK(list[3].age_groups_size() == 0);
}

DROGON_TEST(ClubsAndParticipantsAreSortedByNameIgnoringCase)
{
    Store store(":memory:");
    const auto c = newCompetition(store);
    for (const auto* name : {"charlie", "Alpha", "beta"}) {
        newClub(store, c, name);
    }
    std::vector<std::string> clubs;
    for (const auto& club : store.listClubs(c)) {
        clubs.push_back(club.name());
    }
    CHECK((clubs == std::vector<std::string>{"Alpha", "beta", "charlie"}));

    const std::vector<std::pair<std::string, std::string>> people = {
        {"ben", "berg"}, {"Anna", "Berg"}, {"Zoe", "adler"}, {"anna", "Berg"}};
    int birthYear = 2010;
    for (const auto& [first, last] : people) {
        store.createParticipant(c, personRequest(first, last, birthYear++), kCtx);
    }
    std::vector<std::string> names;
    for (const auto& p : store.listParticipants(c)) {
        names.push_back(p.first_name() + " " + p.last_name());
    }
    // By last name, then first name; equal names in the order they were added.
    CHECK((names == std::vector<std::string>{"Zoe adler", "Anna Berg", "anna Berg", "ben berg"}));
}

DROGON_TEST(HeatsAreListedForEveryDisciplineInRunningOrder)
{
    Store store(":memory:");
    const auto c = newCompetition(store, "Meet", "2026-06-01");
    const auto free50 = newDiscipline(store, c, 50);
    const auto back50 = newDiscipline(store, c, 50, v1::STROKE_BACKSTROKE, 4);
    const auto breast50 = newDiscipline(store, c, 50, v1::STROKE_BREASTSTROKE);

    std::vector<std::int64_t> girls;
    std::vector<std::int64_t> boys;
    for (int i = 0; i < 7; ++i) {
        const auto gender = i < 4 ? v1::GENDER_FEMALE : v1::GENDER_MALE;
        const auto id =
            store.createParticipant(c, personRequest("Swimmer", std::to_string(i), 2014, gender, 0, {free50, back50}),
                                    kCtx)
                .id();
        (i < 4 ? girls : boys).push_back(id);
    }

    const auto seeded = store.seedHeats(free50, kCtx);
    v1::SetHeatsRequest manual;
    *manual.add_heats() = heat(0, v1::GENDER_FEMALE, {{4, girls[0]}, {1, girls[1]}, {2, girls[2]}, {3, girls[3]}});
    *manual.add_heats() = heat(0, v1::GENDER_MALE, {{2, boys[0]}, {3, boys[1]}, {1, boys[2]}});
    const auto set = store.setHeats(back50, manual, kCtx);

    v1::SetDisciplineOrderRequest order;
    for (const auto id : {breast50, back50, free50}) {
        order.add_discipline_ids(id);
    }
    store.setDisciplineOrder(c, order, kCtx);

    const auto list = store.listHeats(c);
    REQUIRE(list.disciplines_size() == 3);
    // Without heats: an empty entry.
    CHECK(list.disciplines(0).discipline_id() == breast50);
    CHECK(list.disciplines(0).competition_id() == c);
    CHECK(list.disciplines(0).heats_size() == 0);
    CHECK(list.disciplines(0).revision() == 0);
    // With heats: what the write returned, lanes sorted.
    CHECK(tempo::toJson(list.disciplines(1)) == tempo::toJson(set));
    CHECK(tempo::toJson(list.disciplines(2)) == tempo::toJson(seeded));
    REQUIRE(set.heats_size() == 2);
    CHECK(set.heats(0).lanes(0).lane() == 1);
    CHECK(set.heats(0).lanes(0).participant_id() == girls[1]);
    CHECK(set.heats(1).number() == 2);
    REQUIRE(seeded.heats_size() == 2);
    CHECK(seeded.heats(0).lanes_size() == 4);
    CHECK(seeded.heats(1).lanes_size() == 3);
}

DROGON_TEST(UnknownIdsAreNotFound)
{
    Store store(":memory:");
    const auto c = newCompetition(store);
    const auto d = newDiscipline(store, c, 50);
    const auto p =
        store.createParticipant(c, personRequest("Anna", "Adler", 2014, v1::GENDER_FEMALE, 0, {d}), kCtx).id();
    constexpr std::int64_t unknown = 999;

    v1::UpdateCompetitionRequest competition;
    competition.set_name("Meet");
    CHECK_THROWS_AS(store.getCompetitionDetails(unknown), NotFoundError);
    CHECK_THROWS_AS(store.updateCompetition(unknown, competition, kCtx), NotFoundError);
    CHECK_THROWS_AS(store.deleteCompetition(unknown, kCtx), NotFoundError);
    CHECK_THROWS_AS(store.setAgeGroups(unknown, {}, kCtx), NotFoundError);

    v1::UpdateDisciplineRequest discipline;
    discipline.set_distance_m(100);
    discipline.set_stroke(v1::STROKE_FREESTYLE);
    discipline.set_lane_count(6);
    CHECK_THROWS_AS(store.createDiscipline(unknown, disciplineRequest(50), kCtx), NotFoundError);
    CHECK_THROWS_AS(store.updateDiscipline(unknown, discipline, kCtx), NotFoundError);
    CHECK_THROWS_AS(store.deleteDiscipline(unknown, kCtx), NotFoundError);
    CHECK_THROWS_AS(store.setDisciplineOrder(unknown, {}, kCtx), NotFoundError);

    v1::CreateClubRequest createClub;
    createClub.set_name("Sharks");
    v1::UpdateClubRequest club;
    club.set_name("Sharks");
    CHECK_THROWS_AS(store.listClubs(unknown), NotFoundError);
    CHECK_THROWS_AS(store.createClub(unknown, createClub, kCtx), NotFoundError);
    CHECK_THROWS_AS(store.updateClub(unknown, club, kCtx), NotFoundError);
    CHECK_THROWS_AS(store.deleteClub(unknown, kCtx), NotFoundError);

    v1::UpdateParticipantRequest person;
    person.set_first_name("Ben");
    person.set_last_name("Berg");
    person.set_birth_year(2014);
    person.set_gender(v1::GENDER_MALE);
    v1::ImportParticipantsRequest import;
    import.set_source_competition_id(c);
    CHECK_THROWS_AS(store.listParticipants(unknown), NotFoundError);
    CHECK_THROWS_AS(store.createParticipant(unknown, personRequest("Ben", "Berg"), kCtx), NotFoundError);
    CHECK_THROWS_AS(store.updateParticipant(unknown, person, kCtx), NotFoundError);
    CHECK_THROWS_AS(store.deleteParticipant(unknown, kCtx), NotFoundError);
    CHECK_THROWS_AS(store.setRegistrations(unknown, {}, kCtx), NotFoundError);
    CHECK_THROWS_AS(store.importParticipants(unknown, import, kCtx), NotFoundError);

    CHECK_THROWS_AS(store.listHeats(unknown), NotFoundError);
    CHECK_THROWS_AS(store.seedHeats(unknown, kCtx), NotFoundError);
    CHECK_THROWS_AS(store.setHeats(unknown, {}, kCtx), NotFoundError);

    CHECK_THROWS_AS(startCompetition(store, unknown), NotFoundError);
    CHECK_THROWS_AS(store.listResults(unknown), NotFoundError);
    CHECK_THROWS_AS(store.setResult(unknown, p, resultRequest(v1::RESULT_STATUS_DNS), kCtx), NotFoundError);
    CHECK_THROWS_AS(store.deleteResult(unknown, p, kCtx), NotFoundError);
    CHECK_THROWS_AS(store.deleteResult(d, unknown, kCtx), NotFoundError);

    // References inside a request are part of the input: invalid, not "not found".
    import.set_source_competition_id(unknown);
    CHECK_THROWS_AS(store.importParticipants(c, import, kCtx), ValidationError);
    CHECK_THROWS_AS(store.createParticipant(c, personRequest("Ben", "Berg", 2014, v1::GENDER_MALE, unknown), kCtx),
                    ValidationError);
    CHECK_THROWS_AS(store.createParticipant(c, personRequest("Ben", "Berg", 2014, v1::GENDER_MALE, 0, {unknown}), kCtx),
                    ValidationError);
    startCompetition(store, c);
    CHECK_THROWS_AS(store.setResult(d, unknown, resultRequest(v1::RESULT_STATUS_DNS), kCtx), ValidationError);
}

DROGON_TEST(IdsAreNeverReused)
{
    // Clients apply a delete event without comparing revisions (a stale one
    // may come in after a reload); that is only safe because ids never return.
    Store store(":memory:");
    const auto first = newCompetition(store, "First");
    store.deleteCompetition(first, kCtx);
    const auto c = newCompetition(store, "Second");
    CHECK(c > first);

    const auto club = newClub(store, c, "Sharks");
    store.deleteClub(club, kCtx);
    CHECK(newClub(store, c, "Sharks") > club);

    const auto discipline = newDiscipline(store, c, 50);
    store.deleteDiscipline(discipline, kCtx);
    CHECK(newDiscipline(store, c, 50) > discipline);

    const auto anna = store.createParticipant(c, personRequest("Anna", "Adler"), kCtx).id();
    store.deleteParticipant(anna, kCtx);
    CHECK(store.createParticipant(c, personRequest("Anna", "Adler"), kCtx).id() > anna);
}
