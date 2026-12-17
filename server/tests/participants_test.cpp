#include "storage/store.h"

#include <drogon/drogon_test.h>

using tempo::NotFoundError;
using tempo::ValidationError;
using tempo::storage::Store;
namespace v1 = tempo::v1;

namespace {

const tempo::storage::ChangeContext kCtx{"test"};

// Starts the competition: the setup is locked and results can be entered.
void startCompetition(Store& store, std::int64_t competitionId, bool started = true)
{
    tempo::v1::SetStartedRequest request;
    request.set_started(started);
    store.setStarted(competitionId, request, kCtx);
}

std::int64_t newCompetition(Store& store, const std::string& name = "Meet")
{
    v1::CreateCompetitionRequest r;
    r.set_name(name);
    return store.createCompetition(r, kCtx).id();
}

std::int64_t newDiscipline(Store& store, std::int64_t competitionId, int distance,
                           v1::Stroke stroke = v1::STROKE_FREESTYLE)
{
    v1::CreateDisciplineRequest r;
    r.set_distance_m(distance);
    r.set_stroke(stroke);
    r.set_lane_count(6);
    return store.createDiscipline(competitionId, r, kCtx).id();
}

std::int64_t newClub(Store& store, std::int64_t competitionId, const std::string& name)
{
    v1::CreateClubRequest r;
    r.set_name(name);
    return store.createClub(competitionId, r, kCtx).id();
}

v1::CreateParticipantRequest person(std::string first, std::string last, int birthYear = 2014,
                                    v1::Gender gender = v1::GENDER_FEMALE, std::int64_t clubId = 0)
{
    v1::CreateParticipantRequest r;
    r.set_first_name(std::move(first));
    r.set_last_name(std::move(last));
    r.set_birth_year(birthYear);
    r.set_gender(gender);
    r.set_club_id(clubId);
    return r;
}

v1::SetRegistrationsRequest registrations(std::initializer_list<std::int64_t> ids)
{
    v1::SetRegistrationsRequest r;
    for (auto id : ids) {
        r.add_discipline_ids(id);
    }
    return r;
}

std::vector<std::int64_t> disciplineIds(const v1::Participant& p)
{
    return {p.discipline_ids().begin(), p.discipline_ids().end()};
}

}  // namespace

DROGON_TEST(StoreClubs)
{
    Store store(":memory:");
    std::vector<v1::Event> events;
    store.setCommitListener([&](const v1::Event& e) { events.push_back(e); });
    const auto c = newCompetition(store);
    const auto other = newCompetition(store, "Other");

    const auto sharks = newClub(store, c, "  SC Sharks ");
    newClub(store, c, "Aqua Club");
    CHECK(events.back().club_changed().club().name() == "Aqua Club");

    auto clubs = store.listClubs(c);
    REQUIRE(clubs.size() == 2);
    CHECK(clubs[0].name() == "Aqua Club");  // sorted by name
    CHECK(clubs[1].name() == "SC Sharks");

    // Names are unique per competition, ignoring case; other competitions are separate.
    CHECK_THROWS_AS(newClub(store, c, "sc sharks"), ValidationError);
    CHECK_THROWS_AS(newClub(store, c, "  "), ValidationError);
    newClub(store, other, "SC Sharks");

    v1::UpdateClubRequest rename;
    rename.set_name("Aqua Club");
    CHECK_THROWS_AS(store.updateClub(sharks, rename, kCtx), ValidationError);
    rename.set_name("SC Sharks 1920");
    CHECK(store.updateClub(sharks, rename, kCtx).name() == "SC Sharks 1920");

    // A club with participants cannot be deleted.
    const auto anna = store.createParticipant(c, person("Anna", "Berg", 2014, v1::GENDER_FEMALE, sharks), kCtx);
    CHECK_THROWS_AS(store.deleteClub(sharks, kCtx), ValidationError);
    store.deleteParticipant(anna.id(), kCtx);
    store.deleteClub(sharks, kCtx);
    CHECK(events.back().club_deleted().club_id() == sharks);
    CHECK(store.listClubs(c).size() == 1);
    CHECK_THROWS_AS(store.deleteClub(sharks, kCtx), NotFoundError);
    CHECK_THROWS_AS(store.listClubs(999), NotFoundError);
}

DROGON_TEST(StoreParticipants)
{
    Store store(":memory:");
    std::vector<v1::Event> events;
    store.setCommitListener([&](const v1::Event& e) { events.push_back(e); });
    const auto c = newCompetition(store);
    const auto other = newCompetition(store, "Other");
    const auto club = newClub(store, c, "SC Sharks");
    const auto foreignClub = newClub(store, other, "Elsewhere");

    auto ben = store.createParticipant(c, person(" Ben ", "Zander", 2012, v1::GENDER_MALE, club), kCtx);
    CHECK(ben.id() > 0);
    CHECK(ben.first_name() == "Ben");
    CHECK(ben.club_id() == club);
    CHECK(ben.revision() == store.revision());
    CHECK(events.back().participant_changed().participant().id() == ben.id());
    store.createParticipant(c, person("Anna", "Adler"), kCtx);

    auto list = store.listParticipants(c);
    REQUIRE(list.size() == 2);
    CHECK(list[0].last_name() == "Adler");  // sorted by last name
    CHECK(list[0].club_id() == 0);

    // Validation.
    CHECK_THROWS_AS(store.createParticipant(c, person("", "X"), kCtx), ValidationError);
    CHECK_THROWS_AS(store.createParticipant(c, person("X", "Y", 1800), kCtx), ValidationError);
    CHECK_THROWS_AS(store.createParticipant(c, person("X", "Y", 2014, v1::GENDER_UNSPECIFIED), kCtx),
                    ValidationError);
    CHECK_THROWS_AS(store.createParticipant(c, person("X", "Y", 2014, v1::GENDER_FEMALE, foreignClub), kCtx),
                    ValidationError);
    CHECK_THROWS_AS(store.createParticipant(c, person("ben", "ZANDER", 2012), kCtx), ValidationError);
    CHECK_THROWS_AS(store.createParticipant(999, person("X", "Y"), kCtx), NotFoundError);
    // Same name, different birth year: a different person.
    store.createParticipant(c, person("Ben", "Zander", 2013, v1::GENDER_MALE), kCtx);

    // Update.
    v1::UpdateParticipantRequest update;
    update.set_first_name("Benjamin");
    update.set_last_name("Zander");
    update.set_birth_year(2012);
    update.set_gender(v1::GENDER_MALE);
    auto updated = store.updateParticipant(ben.id(), update, kCtx);
    CHECK(updated.first_name() == "Benjamin");
    CHECK(updated.club_id() == 0);
    // Updating into an existing person is rejected.
    update.set_first_name("Ben");
    update.set_birth_year(2013);
    CHECK_THROWS_AS(store.updateParticipant(ben.id(), update, kCtx), ValidationError);

    store.deleteParticipant(ben.id(), kCtx);
    CHECK(events.back().participant_deleted().participant_id() == ben.id());
    CHECK(store.listParticipants(c).size() == 2);
    CHECK_THROWS_AS(store.deleteParticipant(ben.id(), kCtx), NotFoundError);
}

DROGON_TEST(StoreRegistrations)
{
    Store store(":memory:");
    std::vector<v1::Event> events;
    store.setCommitListener([&](const v1::Event& e) { events.push_back(e); });
    const auto c = newCompetition(store);
    const auto free50 = newDiscipline(store, c, 50);
    const auto back50 = newDiscipline(store, c, 50, v1::STROKE_BACKSTROKE);
    const auto foreign = newDiscipline(store, newCompetition(store, "Other"), 100);

    // Registered right away on create; returned in running order.
    auto request = person("Anna", "Adler");
    request.add_discipline_ids(back50);
    request.add_discipline_ids(free50);
    auto anna = store.createParticipant(c, request, kCtx);
    CHECK((disciplineIds(anna) == std::vector<std::int64_t>{free50, back50}));

    anna = store.setRegistrations(anna.id(), registrations({back50}), kCtx);
    CHECK((disciplineIds(anna) == std::vector<std::int64_t>{back50}));
    CHECK(anna.revision() == store.revision());
    CHECK(events.back().participant_changed().participant().discipline_ids_size() == 1);
    CHECK((disciplineIds(store.listParticipants(c)[0]) == std::vector<std::int64_t>{back50}));

    CHECK_THROWS_AS(store.setRegistrations(anna.id(), registrations({foreign}), kCtx), ValidationError);
    CHECK_THROWS_AS(store.setRegistrations(anna.id(), registrations({free50, free50}), kCtx), ValidationError);
    CHECK_THROWS_AS(store.setRegistrations(999, registrations({}), kCtx), NotFoundError);

    // Updating personal data keeps the registrations.
    v1::UpdateParticipantRequest update;
    update.set_first_name("Anne");
    update.set_last_name("Adler");
    update.set_birth_year(2014);
    update.set_gender(v1::GENDER_FEMALE);
    CHECK(store.updateParticipant(anna.id(), update, kCtx).discipline_ids_size() == 1);

    // Reordering disciplines changes the order of the registrations.
    store.setRegistrations(anna.id(), registrations({free50, back50}), kCtx);
    v1::SetDisciplineOrderRequest order;
    order.add_discipline_ids(back50);
    order.add_discipline_ids(free50);
    store.setDisciplineOrder(c, order, kCtx);
    CHECK((disciplineIds(store.listParticipants(c)[0]) == std::vector<std::int64_t>{back50, free50}));

    // Deleting a competition removes everything in it.
    store.deleteCompetition(c, kCtx);
    CHECK_THROWS_AS(store.listParticipants(c), NotFoundError);
}

DROGON_TEST(StoreDisciplineWithRegistrationsIsEditableWhileSettingUp)
{
    Store store(":memory:");
    std::vector<v1::Event> events;
    store.setCommitListener([&](const v1::Event& e) { events.push_back(e); });
    const auto c = newCompetition(store);
    const auto free50 = newDiscipline(store, c, 50);
    const auto back50 = newDiscipline(store, c, 50, v1::STROKE_BACKSTROKE);
    auto request = person("Anna", "Adler");
    request.add_discipline_ids(free50);
    const auto anna = store.createParticipant(c, request, kCtx);

    // Distance and stroke can change; the registration stays.
    v1::UpdateDisciplineRequest update;
    update.set_distance_m(100);
    update.set_stroke(v1::STROKE_FREESTYLE);
    update.set_lane_count(8);
    CHECK(store.updateDiscipline(free50, update, kCtx).distance_m() == 100);
    CHECK((disciplineIds(store.listParticipants(c)[0]) == std::vector<std::int64_t>{free50}));

    // Deleting it unregisters the swimmers.
    store.deleteDiscipline(free50, kCtx);
    CHECK(events.back().has_discipline_deleted());
    CHECK(store.listParticipants(c)[0].discipline_ids_size() == 0);
    CHECK(store.getCompetitionDetails(c).disciplines_size() == 1);
    CHECK(store.getCompetitionDetails(c).disciplines(0).id() == back50);
    CHECK(anna.id() == store.listParticipants(c)[0].id());
}

DROGON_TEST(StoreDisciplinesAreLockedOnceTheCompetitionStarted)
{
    Store store(":memory:");
    const auto c = newCompetition(store);
    const auto free50 = newDiscipline(store, c, 50);
    const auto back50 = newDiscipline(store, c, 50, v1::STROKE_BACKSTROKE);
    startCompetition(store, c);

    v1::UpdateDisciplineRequest update;
    update.set_distance_m(50);
    update.set_stroke(v1::STROKE_FREESTYLE);
    update.set_lane_count(8);
    v1::SetDisciplineOrderRequest order;
    order.add_discipline_ids(back50);
    order.add_discipline_ids(free50);
    CHECK_THROWS_AS(newDiscipline(store, c, 200), ValidationError);
    CHECK_THROWS_AS(store.updateDiscipline(free50, update, kCtx), ValidationError);
    CHECK_THROWS_AS(store.deleteDiscipline(free50, kCtx), ValidationError);
    CHECK_THROWS_AS(store.setDisciplineOrder(c, order, kCtx), ValidationError);

    // Back in setup everything works again.
    startCompetition(store, c, false);
    store.updateDiscipline(free50, update, kCtx);
    store.setDisciplineOrder(c, order, kCtx);
    store.deleteDiscipline(free50, kCtx);
    newDiscipline(store, c, 200);
}

DROGON_TEST(StoreImportParticipants)
{
    Store store(":memory:");
    std::vector<v1::Event> events;
    store.setCommitListener([&](const v1::Event& e) { events.push_back(e); });

    const auto source = newCompetition(store, "Last year");
    const auto sharks = newClub(store, source, "SC Sharks");
    const auto dolphins = newClub(store, source, "Dolphins");
    const auto free50 = newDiscipline(store, source, 50);
    auto annaRequest = person("Anna", "Adler", 2014, v1::GENDER_FEMALE, sharks);
    annaRequest.add_discipline_ids(free50);
    const auto anna = store.createParticipant(source, annaRequest, kCtx);
    const auto ben = store.createParticipant(source, person("Ben", "Berg", 2012, v1::GENDER_MALE, dolphins), kCtx);
    const auto carl = store.createParticipant(source, person("Carl", "Corn", 2011, v1::GENDER_MALE, sharks), kCtx);
    const auto dora = store.createParticipant(source, person("Dora", "Dahl", 2013), kCtx);

    const auto target = newCompetition(store, "This year");
    const auto targetSharks = newClub(store, target, "sc sharks");  // matched by name, ignoring case
    store.createParticipant(target, person("Carl", "Corn", 2011, v1::GENDER_MALE), kCtx);  // already there

    v1::ImportParticipantsRequest request;
    request.set_source_competition_id(source);
    const auto revisionBefore = store.revision();
    const auto response = store.importParticipants(target, request, kCtx);

    // One write, one event.
    CHECK(store.revision() == revisionBefore + 1);
    CHECK(events.back().participants_imported().participants_size() == 3);
    CHECK(events.back().participants_imported().clubs_size() == 1);

    CHECK(response.skipped() == 1);
    REQUIRE(response.clubs_size() == 1);
    CHECK(response.clubs(0).name() == "Dolphins");
    REQUIRE(response.participants_size() == 3);

    const auto imported = store.listParticipants(target);
    REQUIRE(imported.size() == 4);
    CHECK(imported[0].first_name() == "Anna");
    CHECK(imported[0].club_id() == targetSharks);
    CHECK(imported[0].discipline_ids_size() == 0);  // registrations are not copied
    CHECK(imported[1].club_id() == response.clubs(0).id());
    CHECK(imported[3].first_name() == "Dora");
    CHECK(imported[3].club_id() == 0);
    CHECK(store.listClubs(target).size() == 2);

    // The source is unchanged.
    CHECK(store.listParticipants(source).size() == 4);
    CHECK(store.listParticipants(source)[0].discipline_ids_size() == 1);

    // Selected participants only; importing again skips them.
    const auto third = newCompetition(store, "Next year");
    request.add_participant_ids(ben.id());
    request.add_participant_ids(dora.id());
    const auto selected = store.importParticipants(third, request, kCtx);
    CHECK(selected.participants_size() == 2);
    CHECK(store.importParticipants(third, request, kCtx).skipped() == 2);

    // Invalid requests.
    request.add_participant_ids(999);
    CHECK_THROWS_AS(store.importParticipants(third, request, kCtx), ValidationError);
    request.clear_participant_ids();
    CHECK_THROWS_AS(store.importParticipants(source, request, kCtx), ValidationError);
    request.set_source_competition_id(999);
    CHECK_THROWS_AS(store.importParticipants(target, request, kCtx), ValidationError);
    request.set_source_competition_id(source);
    CHECK_THROWS_AS(store.importParticipants(999, request, kCtx), NotFoundError);
    (void)anna;
    (void)carl;
}
