#include "common/errors.h"
#include "domain/rules.h"

#include <drogon/drogon_test.h>

#include <optional>

using tempo::ValidationError;
using tempo::domain::validateAgeGroups;
using tempo::domain::validateDiscipline;

namespace {

using Groups = google::protobuf::RepeatedPtrField<tempo::v1::AgeGroup>;

void add(Groups& groups, std::optional<int> min, std::optional<int> max)
{
    auto* g = groups.Add();
    if (min) {
        g->set_min_age(*min);
    }
    if (max) {
        g->set_max_age(*max);
    }
}

}  // namespace

DROGON_TEST(AgeGroupsValid)
{
    Groups none;
    validateAgeGroups(none);  // empty is fine: one open group

    Groups typical;
    add(typical, std::nullopt, 7);
    add(typical, 8, 9);
    add(typical, 10, 11);
    add(typical, 12, std::nullopt);
    validateAgeGroups(typical);

    Groups withGap;
    add(withGap, 8, 9);
    add(withGap, 12, 13);
    validateAgeGroups(withGap);

    Groups single;
    add(single, std::nullopt, std::nullopt);
    validateAgeGroups(single);
    CHECK(true);
}

DROGON_TEST(AgeGroupsInvalid)
{
    Groups overlap;
    add(overlap, 8, 10);
    add(overlap, 10, 11);
    CHECK_THROWS_AS(validateAgeGroups(overlap), ValidationError);

    Groups wrongOrder;
    add(wrongOrder, 10, 11);
    add(wrongOrder, 8, 9);
    CHECK_THROWS_AS(validateAgeGroups(wrongOrder), ValidationError);

    Groups openInMiddle;
    add(openInMiddle, 8, std::nullopt);
    add(openInMiddle, 10, 11);
    CHECK_THROWS_AS(validateAgeGroups(openInMiddle), ValidationError);

    Groups openBottomNotFirst;
    add(openBottomNotFirst, 8, 9);
    add(openBottomNotFirst, std::nullopt, 11);
    CHECK_THROWS_AS(validateAgeGroups(openBottomNotFirst), ValidationError);

    Groups minAboveMax;
    add(minAboveMax, 9, 8);
    CHECK_THROWS_AS(validateAgeGroups(minAboveMax), ValidationError);

    Groups negative;
    add(negative, -1, 8);
    CHECK_THROWS_AS(validateAgeGroups(negative), ValidationError);
}

DROGON_TEST(DisciplineRules)
{
    validateDiscipline(50, tempo::v1::STROKE_FREESTYLE, 6);
    CHECK_THROWS_AS(validateDiscipline(0, tempo::v1::STROKE_FREESTYLE, 6), ValidationError);
    CHECK_THROWS_AS(validateDiscipline(50, tempo::v1::STROKE_UNSPECIFIED, 6), ValidationError);
    CHECK_THROWS_AS(validateDiscipline(50, static_cast<tempo::v1::Stroke>(99), 6), ValidationError);
    CHECK_THROWS_AS(validateDiscipline(50, tempo::v1::STROKE_FREESTYLE, 0), ValidationError);
    CHECK_THROWS_AS(validateDiscipline(50, tempo::v1::STROKE_FREESTYLE, 21), ValidationError);
}

DROGON_TEST(ParticipantRules)
{
    using tempo::domain::validateClubName;
    using tempo::domain::validateParticipant;
    validateParticipant("Anna", "Adler", 2014, tempo::v1::GENDER_FEMALE, 2026);
    validateParticipant("Jürgen", std::string(100, 'x'), 1900, tempo::v1::GENDER_MALE, 2026);
    // 100 characters, more than 100 bytes.
    std::string umlauts;
    for (int i = 0; i < 100; ++i) {
        umlauts += "ü";
    }
    validateParticipant(umlauts, "X", 2026, tempo::v1::GENDER_MALE, 2026);

    CHECK_THROWS_AS(validateParticipant("", "Adler", 2014, tempo::v1::GENDER_FEMALE, 2026), ValidationError);
    CHECK_THROWS_AS(validateParticipant("Anna", "", 2014, tempo::v1::GENDER_FEMALE, 2026), ValidationError);
    CHECK_THROWS_AS(validateParticipant(umlauts + "x", "X", 2014, tempo::v1::GENDER_FEMALE, 2026), ValidationError);
    CHECK_THROWS_AS(validateParticipant("Anna", "Adler", 1899, tempo::v1::GENDER_FEMALE, 2026), ValidationError);
    CHECK_THROWS_AS(validateParticipant("Anna", "Adler", 2027, tempo::v1::GENDER_FEMALE, 2026), ValidationError);
    CHECK_THROWS_AS(validateParticipant("Anna", "Adler", 2014, tempo::v1::GENDER_UNSPECIFIED, 2026), ValidationError);
    CHECK_THROWS_AS(validateParticipant("Anna", "Adler", 2014, static_cast<tempo::v1::Gender>(7), 2026), ValidationError);

    validateClubName("SC Sharks");
    CHECK_THROWS_AS(validateClubName(""), ValidationError);
}
