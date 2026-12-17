#include "domain/heats.h"
#include "storage/store.h"

#include <drogon/drogon_test.h>

#include <algorithm>
#include <cstdlib>
#include <map>
#include <numeric>
#include <set>
#include <string>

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

std::vector<domain::SeedEntry> entries(int count, domain::Category category, std::int64_t firstId = 1)
{
    std::vector<domain::SeedEntry> result;
    for (int i = 0; i < count; ++i) {
        result.push_back({firstId + i, category});
    }
    return result;
}

std::vector<int> heatSizes(const std::vector<v1::Heat>& heats)
{
    std::vector<int> sizes;
    for (const auto& h : heats) {
        sizes.push_back(h.lanes_size());
    }
    return sizes;
}

std::vector<int> lanesOf(const v1::Heat& heat)
{
    std::vector<int> lanes;
    for (const auto& l : heat.lanes()) {
        lanes.push_back(l.lane());
    }
    return lanes;
}

// Competition dated 2026 with age groups ≤ 9 and 10+ and one discipline.
struct Fixture {
    Store store{":memory:"};
    std::int64_t competition = 0;
    std::int64_t discipline = 0;

    explicit Fixture(int laneCount = 4)
    {
        v1::CreateCompetitionRequest c;
        c.set_name("Meet");
        c.set_date("2026-06-01");
        competition = store.createCompetition(c, kCtx).id();

        v1::SetAgeGroupsRequest groups;
        groups.add_age_groups()->set_max_age(9);
        groups.add_age_groups()->set_min_age(10);
        store.setAgeGroups(competition, groups, kCtx);

        v1::CreateDisciplineRequest d;
        d.set_distance_m(50);
        d.set_stroke(v1::STROKE_FREESTYLE);
        d.set_lane_count(laneCount);
        discipline = store.createDiscipline(competition, d, kCtx).id();
    }

    // Registered for the discipline. Born 2018: age 8 (group 0); 2014: age 12 (group 1).
    std::int64_t swimmer(const std::string& name, int birthYear, v1::Gender gender, bool registered = true)
    {
        v1::CreateParticipantRequest r;
        r.set_first_name(name);
        r.set_last_name("Test");
        r.set_birth_year(birthYear);
        r.set_gender(gender);
        if (registered) {
            r.add_discipline_ids(discipline);
        }
        return store.createParticipant(competition, r, kCtx).id();
    }
};

v1::Heat heat(int ageGroupIndex, v1::Gender gender, std::initializer_list<std::pair<int, std::int64_t>> lanes)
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

// Describes the first seeding rule that `heats` breaks, or returns "".
std::string seedingProblem(const std::vector<domain::SeedEntry>& swimmers, int laneCount,
                           const std::vector<v1::Heat>& heats)
{
    std::map<std::int64_t, domain::Category> categoryOf;
    std::map<domain::Category, int> swimmersPerCategory;
    for (const auto& s : swimmers) {
        categoryOf[s.participantId] = s.category;
        ++swimmersPerCategory[s.category];
    }
    const auto order = domain::laneOrder(laneCount);

    std::set<std::int64_t> seeded;
    std::map<domain::Category, std::vector<int>> sizes;
    std::optional<std::pair<int, int>> previous;
    for (std::size_t i = 0; i < heats.size(); ++i) {
        const auto& h = heats[i];
        const auto where = "heat " + std::to_string(i + 1) + ": ";
        if (h.number() != static_cast<int>(i + 1)) {
            return where + "numbered " + std::to_string(h.number());
        }
        // Age group ascending, female before male, each category in one block.
        const domain::Category category{h.age_group_index(), h.gender()};
        const std::pair rank(category.ageGroupIndex, category.gender == v1::GENDER_FEMALE ? 0 : 1);
        if (previous && rank < *previous) {
            return where + "category out of order";
        }
        previous = rank;
        if (h.lanes_size() < 1 || h.lanes_size() > laneCount) {
            return where + std::to_string(h.lanes_size()) + " swimmers";
        }
        // The first lanes of the lane order, listed by lane.
        std::vector<int> expected(order.begin(), order.begin() + h.lanes_size());
        std::sort(expected.begin(), expected.end());
        if (lanesOf(h) != expected) {
            return where + "lanes are not filled from the center";
        }
        for (const auto& l : h.lanes()) {
            if (!seeded.insert(l.participant_id()).second) {
                return where + "participant " + std::to_string(l.participant_id()) + " twice";
            }
            const auto found = categoryOf.find(l.participant_id());
            if (found == categoryOf.end() || found->second != category) {
                return where + "participant " + std::to_string(l.participant_id()) + " of another category";
            }
        }
        sizes[category].push_back(h.lanes_size());
    }
    if (seeded.size() != swimmers.size()) {
        return std::to_string(swimmers.size() - seeded.size()) + " swimmers without a lane";
    }
    for (const auto& [category, count] : swimmersPerCategory) {
        const auto& s = sizes[category];
        if (static_cast<int>(s.size()) != (count + laneCount - 1) / laneCount) {
            return std::to_string(s.size()) + " heats for " + std::to_string(count) + " swimmers";
        }
        if (!std::is_sorted(s.begin(), s.end()) || s.back() - s.front() > 1) {
            return "heat sizes are not balanced (larger heats last)";
        }
    }
    return "";
}

// Comparable form of a seeding.
std::string serialized(const std::vector<v1::Heat>& heats)
{
    std::string out;
    for (const auto& h : heats) {
        out += h.SerializeAsString();
    }
    return out;
}

}  // namespace

DROGON_TEST(HeatsCategories)
{
    google::protobuf::RepeatedPtrField<v1::AgeGroup> groups;
    CHECK(domain::ageGroupIndexFor(groups, 30) == 0);  // no groups: one open group

    groups.Add()->set_max_age(9);
    auto* middle = groups.Add();
    middle->set_min_age(12);
    middle->set_max_age(13);
    groups.Add()->set_min_age(14);
    CHECK(domain::ageGroupIndexFor(groups, 5) == 0);
    CHECK(domain::ageGroupIndexFor(groups, 10) == std::nullopt);  // gap
    CHECK(domain::ageGroupIndexFor(groups, 13) == 1);
    CHECK(domain::ageGroupIndexFor(groups, 80) == 2);

    CHECK(domain::referenceYear("2027-03-14", 2026) == 2027);
    CHECK(domain::referenceYear("", 2026) == 2026);
    CHECK(domain::currentYear() >= 2026);
}

DROGON_TEST(HeatsLaneOrder)
{
    CHECK((domain::laneOrder(8) == std::vector<int>{4, 5, 3, 6, 2, 7, 1, 8}));
    CHECK((domain::laneOrder(5) == std::vector<int>{3, 2, 4, 1, 5}));
    CHECK((domain::laneOrder(1) == std::vector<int>{1}));
}

DROGON_TEST(HeatsSeeding)
{
    std::mt19937 rng(42);
    const domain::Category girls{0, v1::GENDER_FEMALE};
    const domain::Category boys{0, v1::GENDER_MALE};
    const domain::Category olderGirls{1, v1::GENDER_FEMALE};

    // 9 swimmers on 4 lanes: 3 heats of 3, not 4 + 4 + 1.
    auto heats = domain::seedHeats(entries(9, girls), 4, rng);
    CHECK((heatSizes(heats) == std::vector<int>{3, 3, 3}));
    CHECK((lanesOf(heats[0]) == std::vector<int>{1, 2, 3}));  // 4 lanes: 2 3 1 4, sorted

    // 10 on 4 lanes: 3 heats, larger ones last.
    heats = domain::seedHeats(entries(10, girls), 4, rng);
    CHECK((heatSizes(heats) == std::vector<int>{3, 3, 4}));

    // Categories are never mixed; age group first, female before male.
    auto mixed = entries(2, olderGirls, 100);
    for (auto e : entries(5, boys, 200)) {
        mixed.push_back(e);
    }
    for (auto e : entries(1, girls, 300)) {
        mixed.push_back(e);
    }
    heats = domain::seedHeats(mixed, 4, rng);
    REQUIRE(heats.size() == 4);
    CHECK(heats[0].gender() == v1::GENDER_FEMALE);
    CHECK(heats[0].age_group_index() == 0);
    CHECK(heats[1].gender() == v1::GENDER_MALE);
    CHECK(heats[2].gender() == v1::GENDER_MALE);
    CHECK(heats[3].age_group_index() == 1);
    CHECK((heatSizes(heats) == std::vector<int>{1, 2, 3, 2}));
    for (std::size_t i = 0; i < heats.size(); ++i) {
        CHECK(heats[i].number() == static_cast<int>(i + 1));
    }

    // Every swimmer exactly once.
    std::set<std::int64_t> seeded;
    for (const auto& h : heats) {
        for (const auto& l : h.lanes()) {
            CHECK(seeded.insert(l.participant_id()).second);
        }
    }
    CHECK(seeded.size() == mixed.size());

    CHECK(domain::seedHeats({}, 4, rng).empty());
}

DROGON_TEST(HeatsValidation)
{
    const domain::Category girls{0, v1::GENDER_FEMALE};
    const std::map<std::int64_t, std::optional<domain::Category>> registered = {
        {1, girls}, {2, girls}, {3, domain::Category{0, v1::GENDER_MALE}}, {4, std::nullopt}};
    google::protobuf::RepeatedPtrField<v1::Heat> heats;
    *heats.Add() = heat(0, v1::GENDER_FEMALE, {{1, 1}, {3, 2}});
    *heats.Add() = heat(0, v1::GENDER_MALE, {});  // empty heats are fine
    domain::validateHeats(heats, 4, 2, registered);

    const auto rejects = [&](v1::Heat h, int laneCount = 4) {
        google::protobuf::RepeatedPtrField<v1::Heat> list;
        *list.Add() = std::move(h);
        CHECK_THROWS_AS(domain::validateHeats(list, laneCount, 2, registered), ValidationError);
    };
    rejects(heat(0, v1::GENDER_FEMALE, {{5, 1}}));          // lane out of range
    rejects(heat(0, v1::GENDER_FEMALE, {{0, 1}}));
    rejects(heat(0, v1::GENDER_FEMALE, {{1, 1}, {1, 2}}));  // lane twice
    rejects(heat(0, v1::GENDER_FEMALE, {{1, 1}, {2, 1}}));  // swimmer twice
    rejects(heat(0, v1::GENDER_FEMALE, {{1, 9}}));          // not registered
    rejects(heat(0, v1::GENDER_FEMALE, {{1, 3}}));          // wrong category
    rejects(heat(0, v1::GENDER_FEMALE, {{1, 4}}));          // no category
    rejects(heat(2, v1::GENDER_FEMALE, {}));                // unknown age group
    rejects(heat(0, v1::GENDER_UNSPECIFIED, {}));

    // Swimmer twice across heats.
    google::protobuf::RepeatedPtrField<v1::Heat> twice;
    *twice.Add() = heat(0, v1::GENDER_FEMALE, {{1, 1}});
    *twice.Add() = heat(0, v1::GENDER_FEMALE, {{1, 1}});
    CHECK_THROWS_AS(domain::validateHeats(twice, 4, 2, registered), ValidationError);
}

DROGON_TEST(StoreHeats)
{
    Fixture f;
    std::vector<v1::Event> events;
    f.store.setCommitListener([&](const v1::Event& e) { events.push_back(e); });

    const auto anna = f.swimmer("Anna", 2018, v1::GENDER_FEMALE);
    const auto berta = f.swimmer("Berta", 2018, v1::GENDER_FEMALE);
    const auto carl = f.swimmer("Carl", 2014, v1::GENDER_MALE);
    f.swimmer("Dora", 2018, v1::GENDER_FEMALE, false);  // not registered

    auto list = f.store.listHeats(f.competition);
    REQUIRE(list.disciplines_size() == 1);
    CHECK(list.disciplines(0).heats_size() == 0);
    CHECK(list.disciplines(0).revision() == 0);

    auto seeded = f.store.seedHeats(f.discipline, kCtx);
    CHECK(events.back().has_heats_changed());
    CHECK(events.back().revision() == seeded.revision());
    REQUIRE(seeded.heats_size() == 2);
    CHECK(seeded.heats(0).gender() == v1::GENDER_FEMALE);
    CHECK(seeded.heats(0).lanes_size() == 2);
    CHECK(seeded.heats(1).age_group_index() == 1);
    CHECK(seeded.heats(1).lanes(0).participant_id() == carl);
    CHECK(f.store.listHeats(f.competition).disciplines(0).SerializeAsString() == seeded.SerializeAsString());

    // Manual edit: Berta alone in lane 1, Anna in a heat of her own; numbers
    // are set by the server, lanes sorted.
    v1::SetHeatsRequest edit;
    *edit.add_heats() = heat(0, v1::GENDER_FEMALE, {{4, anna}, {1, berta}});
    *edit.add_heats() = heat(1, v1::GENDER_MALE, {{2, carl}});
    *edit.add_heats() = heat(0, v1::GENDER_FEMALE, {});
    auto edited = f.store.setHeats(f.discipline, edit, kCtx);
    REQUIRE(edited.heats_size() == 3);
    CHECK(edited.heats(2).number() == 3);
    CHECK(edited.heats(0).lanes(0).participant_id() == berta);
    CHECK(edited.heats(0).lanes(1).lane() == 4);
    CHECK(edited.revision() > seeded.revision());

    // Rejected edits change nothing and publish no event.
    const auto eventCount = events.size();
    v1::SetHeatsRequest bad;
    *bad.add_heats() = heat(0, v1::GENDER_FEMALE, {{1, carl}});
    CHECK_THROWS_AS(f.store.setHeats(f.discipline, bad, kCtx), ValidationError);
    CHECK(events.size() == eventCount);
    CHECK(f.store.listHeats(f.competition).disciplines(0).heats_size() == 3);

    // Clearing.
    auto cleared = f.store.setHeats(f.discipline, v1::SetHeatsRequest(), kCtx);
    CHECK(cleared.heats_size() == 0);
    CHECK(cleared.revision() == events.back().revision());
}

DROGON_TEST(StoreSetupChangesTrimTheHeats)
{
    Fixture f;
    std::vector<v1::Event> events;
    f.store.setCommitListener([&](const v1::Event& e) { events.push_back(e); });
    const auto anna = f.swimmer("Anna", 2018, v1::GENDER_FEMALE);
    const auto bea = f.swimmer("Bea", 2018, v1::GENDER_FEMALE);
    const auto carl = f.swimmer("Carl", 2014, v1::GENDER_MALE);
    const auto heatsOf = [&] { return f.store.listHeats(f.competition).disciplines(0); };
    const auto seed = [&] {
        v1::SetHeatsRequest manual;
        *manual.add_heats() = heat(0, v1::GENDER_FEMALE, {{3, anna}, {2, bea}});
        *manual.add_heats() = heat(1, v1::GENDER_MALE, {{1, carl}});
        f.store.setHeats(f.discipline, manual, kCtx);
    };
    // The change and the heats it rewrote share one event.
    const auto checkEvent = [&](int heatCount) {
        REQUIRE(events.back().heats_size() == 1);
        CHECK(events.back().heats(0).SerializeAsString() == heatsOf().SerializeAsString());
        CHECK(events.back().heats(0).revision() == events.back().revision());
        CHECK(events.back().heats(0).heats_size() == heatCount);
    };

    // Unregistering removes the lane.
    seed();
    f.store.setRegistrations(bea, v1::SetRegistrationsRequest(), kCtx);
    checkEvent(2);
    CHECK(heatsOf().heats(0).lanes_size() == 1);

    // Deleting a swimmer removes their lane, and their heat once it is empty.
    f.store.deleteParticipant(carl, kCtx);
    CHECK(events.back().has_participant_deleted());
    checkEvent(1);

    // Another category (birth year) takes the lane, and the heat, away.
    v1::UpdateParticipantRequest person;
    person.set_first_name("Anna");
    person.set_last_name("Test");
    person.set_birth_year(2014);
    person.set_gender(v1::GENDER_FEMALE);
    f.store.updateParticipant(anna, person, kCtx);
    checkEvent(0);

    // Changes that touch no heat publish no heats.
    f.store.setRegistrations(bea, [&] {
        v1::SetRegistrationsRequest r;
        r.add_discipline_ids(f.discipline);
        return r;
    }(), kCtx);
    CHECK(events.back().heats_size() == 0);

    // Fewer lanes, new age groups, a new year.
    const auto dora = f.swimmer("Dora", 2018, v1::GENDER_FEMALE);
    const auto emma = f.swimmer("Emma", 2017, v1::GENDER_FEMALE);  // 9 in 2026, 10 in 2027
    f.store.setHeats(f.discipline, v1::SetHeatsRequest(), kCtx);
    v1::SetHeatsRequest again;
    *again.add_heats() = heat(0, v1::GENDER_FEMALE, {{4, dora}, {1, bea}, {2, emma}});
    f.store.setHeats(f.discipline, again, kCtx);

    v1::UpdateDisciplineRequest lanes;
    lanes.set_distance_m(50);
    lanes.set_stroke(v1::STROKE_FREESTYLE);
    lanes.set_lane_count(3);
    f.store.updateDiscipline(f.discipline, lanes, kCtx);
    CHECK(events.back().has_discipline_changed());
    checkEvent(1);
    CHECK(heatsOf().heats(0).lanes_size() == 2);

    v1::UpdateCompetitionRequest update;
    update.set_name("Meet");
    update.set_date("2027-06-01");
    f.store.updateCompetition(f.competition, update, kCtx);
    CHECK(events.back().has_competition_changed());
    checkEvent(1);
    CHECK(heatsOf().heats(0).lanes_size() == 1);

    v1::SetAgeGroupsRequest other;
    other.add_age_groups()->set_min_age(12);
    f.store.setAgeGroups(f.competition, other, kCtx);  // Bea is 9 now: in a gap
    checkEvent(0);

    // Deleting the discipline unregisters everybody and publishes only that.
    f.store.deleteDiscipline(f.discipline, kCtx);
    CHECK(events.back().has_discipline_deleted());
    for (const auto& p : f.store.listParticipants(f.competition)) {
        CHECK(p.discipline_ids_size() == 0);
    }
}

DROGON_TEST(StoreStartedCompetitionLocksTheSetup)
{
    Fixture f;
    const auto anna = f.swimmer("Anna", 2018, v1::GENDER_FEMALE);
    v1::CreateDisciplineRequest later;
    later.set_distance_m(100);
    later.set_stroke(v1::STROKE_FREESTYLE);
    later.set_lane_count(4);
    const auto unseeded = f.store.createDiscipline(f.competition, later, kCtx).id();
    v1::CreateClubRequest club;
    club.set_name("Sharks");
    const auto sharks = f.store.createClub(f.competition, club, kCtx).id();
    f.store.seedHeats(f.discipline, kCtx);
    startCompetition(f.store, f.competition);

    // Age groups and the year are fixed (the same groups again are fine).
    v1::SetAgeGroupsRequest same;
    same.add_age_groups()->set_max_age(9);
    same.add_age_groups()->set_min_age(10);
    f.store.setAgeGroups(f.competition, same, kCtx);
    v1::SetAgeGroupsRequest other;
    other.add_age_groups()->set_max_age(10);
    CHECK_THROWS_AS(f.store.setAgeGroups(f.competition, other, kCtx), ValidationError);
    v1::UpdateCompetitionRequest update;
    update.set_name("Meet");
    update.set_date("2026-07-01");
    f.store.updateCompetition(f.competition, update, kCtx);  // the rest of the date is not
    update.set_date("2027-07-01");
    CHECK_THROWS_AS(f.store.updateCompetition(f.competition, update, kCtx), ValidationError);

    // Heats: nothing changes, not even a first seeding.
    CHECK_THROWS_AS(f.store.seedHeats(f.discipline, kCtx), ValidationError);
    CHECK_THROWS_AS(f.store.seedHeats(unseeded, kCtx), ValidationError);
    CHECK_THROWS_AS(f.store.setHeats(f.discipline, v1::SetHeatsRequest(), kCtx), ValidationError);
    v1::SetHeatsRequest moved;
    *moved.add_heats() = heat(0, v1::GENDER_FEMALE, {{2, anna}});
    CHECK_THROWS_AS(f.store.setHeats(f.discipline, moved, kCtx), ValidationError);

    // Participants, registrations, imports and clubs.
    v1::CreateParticipantRequest late;
    late.set_first_name("Late");
    late.set_last_name("Entry");
    late.set_birth_year(2018);
    late.set_gender(v1::GENDER_FEMALE);
    CHECK_THROWS_AS(f.store.createParticipant(f.competition, late, kCtx), ValidationError);
    v1::UpdateParticipantRequest person;
    person.set_first_name("Anna");
    person.set_last_name("Renamed");
    person.set_birth_year(2018);
    person.set_gender(v1::GENDER_FEMALE);
    CHECK_THROWS_AS(f.store.updateParticipant(anna, person, kCtx), ValidationError);
    CHECK_THROWS_AS(f.store.setRegistrations(anna, v1::SetRegistrationsRequest(), kCtx), ValidationError);
    CHECK_THROWS_AS(f.store.deleteParticipant(anna, kCtx), ValidationError);
    v1::CreateCompetitionRequest source;
    source.set_name("Last year");
    v1::ImportParticipantsRequest import;
    import.set_source_competition_id(f.store.createCompetition(source, kCtx).id());
    CHECK_THROWS_AS(f.store.importParticipants(f.competition, import, kCtx), ValidationError);
    CHECK_THROWS_AS(f.store.createClub(f.competition, club, kCtx), ValidationError);
    v1::UpdateClubRequest rename;
    rename.set_name("Dolphins");
    CHECK_THROWS_AS(f.store.updateClub(sharks, rename, kCtx), ValidationError);
    CHECK_THROWS_AS(f.store.deleteClub(sharks, kCtx), ValidationError);

    // Back in setup, everything is editable again and trims the heats.
    startCompetition(f.store, f.competition, false);
    f.store.updateParticipant(anna, person, kCtx);
    f.store.updateClub(sharks, rename, kCtx);
    f.store.setAgeGroups(f.competition, other, kCtx);
    f.store.deleteParticipant(anna, kCtx);
}

DROGON_TEST(StoreSetupKeepsTheTimes)
{
    Fixture f;
    const auto anna = f.swimmer("Anna", 2018, v1::GENDER_FEMALE);  // with a time
    const auto bea = f.swimmer("Bea", 2018, v1::GENDER_FEMALE);    // with a lane only
    const auto cleo = f.swimmer("Cleo", 2018, v1::GENDER_FEMALE);  // with a time, without a lane
    v1::SetHeatsRequest heats;
    *heats.add_heats() = heat(0, v1::GENDER_FEMALE, {{1, bea}, {4, anna}});
    f.store.setHeats(f.discipline, heats, kCtx);
    startCompetition(f.store, f.competition);
    v1::SetResultRequest time;
    time.set_status(v1::RESULT_STATUS_OK);
    time.set_time_ms(40000);
    f.store.setResult(f.discipline, anna, time, kCtx);
    f.store.setResult(f.discipline, cleo, time, kCtx);
    startCompetition(f.store, f.competition, false);
    const auto lanes = [&] { return f.store.listHeats(f.competition).disciplines(0).heats(0).lanes_size(); };

    // Neither swimmer with a time is deleted, unregistered or moved to another category.
    for (const auto swimmer : {anna, cleo}) {
        CHECK_THROWS_AS(f.store.deleteParticipant(swimmer, kCtx), ValidationError);
        CHECK_THROWS_AS(f.store.setRegistrations(swimmer, v1::SetRegistrationsRequest(), kCtx), ValidationError);
        v1::UpdateParticipantRequest person;
        person.set_first_name(swimmer == anna ? "Anna" : "Cleo");
        person.set_last_name("Renamed");
        person.set_birth_year(2018);
        person.set_gender(v1::GENDER_MALE);
        CHECK_THROWS_AS(f.store.updateParticipant(swimmer, person, kCtx), ValidationError);
        person.set_gender(v1::GENDER_FEMALE);
        person.set_birth_year(2014);
        CHECK_THROWS_AS(f.store.updateParticipant(swimmer, person, kCtx), ValidationError);
        person.set_birth_year(2017);  // still age 9: fine
        f.store.updateParticipant(swimmer, person, kCtx);
    }

    // Nor by changing the competition: age groups, the year, the discipline.
    v1::SetAgeGroupsRequest other;
    other.add_age_groups()->set_max_age(8);
    other.add_age_groups()->set_min_age(9);
    CHECK_THROWS_AS(f.store.setAgeGroups(f.competition, other, kCtx), ValidationError);
    v1::UpdateCompetitionRequest update;
    update.set_name("Meet");
    update.set_date("2027-06-01");
    CHECK_THROWS_AS(f.store.updateCompetition(f.competition, update, kCtx), ValidationError);
    v1::UpdateDisciplineRequest discipline;
    discipline.set_distance_m(50);
    discipline.set_stroke(v1::STROKE_FREESTYLE);
    discipline.set_lane_count(3);  // Anna swims in lane 4
    CHECK_THROWS_AS(f.store.updateDiscipline(f.discipline, discipline, kCtx), ValidationError);
    discipline.set_lane_count(4);
    discipline.set_distance_m(100);
    CHECK_THROWS_AS(f.store.updateDiscipline(f.discipline, discipline, kCtx), ValidationError);
    CHECK_THROWS_AS(f.store.deleteDiscipline(f.discipline, kCtx), ValidationError);
    CHECK(lanes() == 2);

    // Anna keeps a lane: she can be moved, not taken out; clearing the heats is refused.
    v1::SetHeatsRequest moved;
    *moved.add_heats() = heat(0, v1::GENDER_FEMALE, {{2, anna}});
    f.store.setHeats(f.discipline, moved, kCtx);  // Bea leaves the heat: she has no time
    CHECK(lanes() == 1);
    v1::SetHeatsRequest without;
    *without.add_heats() = heat(0, v1::GENDER_FEMALE, {{2, bea}});
    CHECK_THROWS_AS(f.store.setHeats(f.discipline, without, kCtx), ValidationError);
    CHECK_THROWS_AS(f.store.setHeats(f.discipline, v1::SetHeatsRequest(), kCtx), ValidationError);
    f.store.seedHeats(f.discipline, kCtx);  // everybody keeps a lane

    // Swimmers without a time stay editable.
    f.store.deleteParticipant(bea, kCtx);
    CHECK(f.store.listResults(f.competition).results_size() == 2);
}

DROGON_TEST(StoreHeatsCascade)
{
    Fixture f;
    f.swimmer("Anna", 2018, v1::GENDER_FEMALE);
    f.store.seedHeats(f.discipline, kCtx);
    // Deleting the competition removes heats and lanes with it (foreign keys).
    f.store.deleteCompetition(f.competition, kCtx);
    CHECK_THROWS_AS(f.store.listHeats(f.competition), tempo::NotFoundError);
}

DROGON_TEST(HeatsLaneOrderCoversEveryLane)
{
    CHECK(domain::laneOrder(0).empty());
    CHECK(domain::laneOrder(-3).empty());
    CHECK((domain::laneOrder(2) == std::vector<int>{1, 2}));
    // From the center outwards: every lane once, never closer to the center than the one before.
    bool ok = true;
    for (int lanes = 1; lanes <= 20; ++lanes) {
        const auto order = domain::laneOrder(lanes);
        auto sorted = order;
        std::sort(sorted.begin(), sorted.end());
        std::vector<int> all(static_cast<std::size_t>(lanes));
        std::iota(all.begin(), all.end(), 1);
        ok = ok && sorted == all;
        for (std::size_t i = 1; i < order.size(); ++i) {
            ok = ok && std::abs(2 * order[i] - lanes - 1) >= std::abs(2 * order[i - 1] - lanes - 1);
        }
    }
    CHECK(ok);
}

DROGON_TEST(HeatsSeedingProperties)
{
    // Every lane count and field size: once in one category, once spread over four.
    const std::vector<domain::Category> categories = {{1, v1::GENDER_MALE},
                                                      {0, v1::GENDER_FEMALE},
                                                      {1, v1::GENDER_FEMALE},
                                                      {0, v1::GENDER_MALE}};
    std::string problem;
    for (int lanes = 1; lanes <= 20 && problem.empty(); ++lanes) {
        for (int count = 0; count <= 50 && problem.empty(); ++count) {
            std::vector<domain::SeedEntry> mixed;
            for (int i = 0; i < count; ++i) {
                mixed.push_back({1000 - i, categories[static_cast<std::size_t>(i) % categories.size()]});
            }
            for (const auto& swimmers : {entries(count, categories[0]), mixed}) {
                std::mt19937 rng(static_cast<unsigned>(lanes * 100 + count));
                problem = seedingProblem(swimmers, lanes, domain::seedHeats(swimmers, lanes, rng));
                if (!problem.empty()) {
                    problem = std::to_string(lanes) + " lanes, " + std::to_string(count) + " swimmers, " + problem;
                    break;
                }
            }
        }
    }
    CHECK(problem == "");
}

DROGON_TEST(HeatsSeedingDependsOnlyOnTheRandomNumbers)
{
    auto swimmers = entries(30, {0, v1::GENDER_FEMALE});
    auto reversed = swimmers;
    std::reverse(reversed.begin(), reversed.end());

    std::mt19937 first(7);
    std::mt19937 again(7);
    std::mt19937 other(8);
    const auto heats = serialized(domain::seedHeats(swimmers, 6, first));
    CHECK(heats == serialized(domain::seedHeats(reversed, 6, again)));
    CHECK(heats != serialized(domain::seedHeats(swimmers, 6, other)));

    std::mt19937 rng(1);
    CHECK_THROWS_AS(domain::seedHeats(swimmers, 0, rng), ValidationError);
}

DROGON_TEST(HeatsPruning)
{
    using domain::Category;
    const std::map<std::int64_t, std::optional<Category>> registered = {
        {1, Category{0, v1::GENDER_FEMALE}},
        {2, Category{0, v1::GENDER_FEMALE}},
        {3, Category{1, v1::GENDER_MALE}},
        {4, std::nullopt},
    };
    google::protobuf::RepeatedPtrField<v1::Heat> heats;
    *heats.Add() = heat(0, v1::GENDER_FEMALE, {{1, 1}, {4, 2}});
    *heats.Add() = heat(1, v1::GENDER_MALE, {{2, 3}});
    *heats.Add() = heat(0, v1::GENDER_FEMALE, {});

    // Everything fits: nothing to do.
    CHECK(!domain::pruneHeats(heats, 4, 2, registered).has_value());

    // Lane 4 does not exist any more; empty heats made by hand stay.
    auto pruned = domain::pruneHeats(heats, 3, 2, registered);
    REQUIRE(pruned.has_value());
    REQUIRE(pruned->size() == 3);
    CHECK(pruned->at(0).lanes_size() == 1);

    // A heat that loses its last swimmer goes; the others are renumbered.
    auto unregistered = registered;
    unregistered.erase(3);
    pruned = domain::pruneHeats(heats, 4, 2, unregistered);
    REQUIRE(pruned.has_value());
    REQUIRE(pruned->size() == 2);
    CHECK(pruned->at(1).number() == 2);
    CHECK(pruned->at(1).lanes_size() == 0);

    // Another category, or a gap, or an age group that is gone.
    auto moved = registered;
    moved[1] = Category{1, v1::GENDER_FEMALE};
    moved[2] = std::nullopt;
    pruned = domain::pruneHeats(heats, 4, 2, moved);
    REQUIRE(pruned.has_value());
    CHECK(pruned->size() == 2);
    pruned = domain::pruneHeats(heats, 4, 1, registered);
    REQUIRE(pruned.has_value());
    CHECK(pruned->size() == 2);
}

DROGON_TEST(HeatsValidationWithoutAgeGroups)
{
    // Without age groups everybody is in group 0.
    const std::map<std::int64_t, std::optional<domain::Category>> registered = {
        {1, domain::Category{0, v1::GENDER_MALE}}};
    google::protobuf::RepeatedPtrField<v1::Heat> heats;
    domain::validateHeats(heats, 1, 0, registered);  // no heats at all
    *heats.Add() = heat(0, v1::GENDER_MALE, {{1, 1}});
    domain::validateHeats(heats, 1, 0, registered);

    *heats.Add() = heat(1, v1::GENDER_MALE, {});
    CHECK_THROWS_AS(domain::validateHeats(heats, 1, 0, registered), ValidationError);
    heats.RemoveLast();
    *heats.Add() = heat(-1, v1::GENDER_MALE, {});
    CHECK_THROWS_AS(domain::validateHeats(heats, 1, 0, registered), ValidationError);
}
