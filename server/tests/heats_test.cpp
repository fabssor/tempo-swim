#include "domain/heats.h"
#include "storage/store.h"

#include <drogon/drogon_test.h>

#include <algorithm>
#include <set>

using tempo::ValidationError;
using tempo::storage::Store;
namespace v1 = tempo::v1;
namespace domain = tempo::domain;

namespace {

const tempo::storage::ChangeContext kCtx{"test"};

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

DROGON_TEST(StoreHeatsLocks)
{
    Fixture f;
    const auto anna = f.swimmer("Anna", 2018, v1::GENDER_FEMALE);
    const auto bea = f.swimmer("Bea", 2018, v1::GENDER_FEMALE);

    // Put only Anna into a heat.
    v1::SetHeatsRequest heats;
    *heats.add_heats() = heat(0, v1::GENDER_FEMALE, {{3, anna}});
    f.store.setHeats(f.discipline, heats, kCtx);

    // Age groups are fixed (the same groups again are fine).
    v1::SetAgeGroupsRequest same;
    same.add_age_groups()->set_max_age(9);
    same.add_age_groups()->set_min_age(10);
    f.store.setAgeGroups(f.competition, same, kCtx);
    v1::SetAgeGroupsRequest other;
    other.add_age_groups()->set_max_age(10);
    CHECK_THROWS_AS(f.store.setAgeGroups(f.competition, other, kCtx), ValidationError);

    // The year of the date is fixed; the rest of the date is not.
    v1::UpdateCompetitionRequest update;
    update.set_name("Meet");
    update.set_date("2026-07-01");
    f.store.updateCompetition(f.competition, update, kCtx);
    update.set_date("2027-07-01");
    CHECK_THROWS_AS(f.store.updateCompetition(f.competition, update, kCtx), ValidationError);

    // Lane count must cover lane 3.
    v1::UpdateDisciplineRequest lanes;
    lanes.set_distance_m(50);
    lanes.set_stroke(v1::STROKE_FREESTYLE);
    lanes.set_lane_count(2);
    CHECK_THROWS_AS(f.store.updateDiscipline(f.discipline, lanes, kCtx), ValidationError);
    lanes.set_lane_count(3);
    f.store.updateDiscipline(f.discipline, lanes, kCtx);

    // Anna: no unregistering, deleting or category change; other edits are fine.
    CHECK_THROWS_AS(f.store.setRegistrations(anna, v1::SetRegistrationsRequest(), kCtx), ValidationError);
    CHECK_THROWS_AS(f.store.deleteParticipant(anna, kCtx), ValidationError);
    v1::UpdateParticipantRequest person;
    person.set_first_name("Anna");
    person.set_last_name("Renamed");
    person.set_birth_year(2017);  // still age 9, same category
    person.set_gender(v1::GENDER_FEMALE);
    f.store.updateParticipant(anna, person, kCtx);
    person.set_gender(v1::GENDER_MALE);
    CHECK_THROWS_AS(f.store.updateParticipant(anna, person, kCtx), ValidationError);
    person.set_gender(v1::GENDER_FEMALE);
    person.set_birth_year(2014);
    CHECK_THROWS_AS(f.store.updateParticipant(anna, person, kCtx), ValidationError);

    // Swimmers without a lane are not locked.
    f.store.setRegistrations(bea, v1::SetRegistrationsRequest(), kCtx);
    f.store.deleteParticipant(bea, kCtx);

    // After clearing the heats everything is editable again.
    f.store.setHeats(f.discipline, v1::SetHeatsRequest(), kCtx);
    f.store.setAgeGroups(f.competition, other, kCtx);
    f.store.deleteParticipant(anna, kCtx);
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
