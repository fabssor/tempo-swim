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

DROGON_TEST(RuleLimitsAreInclusive)
{
    namespace domain = tempo::domain;
    using tempo::v1::RESULT_STATUS_DNF;
    using tempo::v1::RESULT_STATUS_DNS;
    using tempo::v1::RESULT_STATUS_DSQ;
    using tempo::v1::RESULT_STATUS_OK;

    // Ages from 0 to kMaxAge; a group may span a single year.
    Groups widest;
    add(widest, 0, domain::kMaxAge);
    validateAgeGroups(widest);
    Groups oneYearEach;
    add(oneYearEach, std::nullopt, 8);
    add(oneYearEach, 9, 9);
    add(oneYearEach, 10, std::nullopt);
    validateAgeGroups(oneYearEach);
    Groups tooOld;
    add(tooOld, 0, domain::kMaxAge + 1);
    CHECK_THROWS_AS(validateAgeGroups(tooOld), ValidationError);
    Groups tooOldToStart;
    add(tooOldToStart, domain::kMaxAge + 1, std::nullopt);
    CHECK_THROWS_AS(validateAgeGroups(tooOldToStart), ValidationError);

    // Distance from 1 m to kMaxDistanceM, 1 to kMaxLanes lanes.
    validateDiscipline(1, tempo::v1::STROKE_FREESTYLE, 1);
    validateDiscipline(domain::kMaxDistanceM, tempo::v1::STROKE_MEDLEY, domain::kMaxLanes);
    CHECK_THROWS_AS(validateDiscipline(domain::kMaxDistanceM + 1, tempo::v1::STROKE_FREESTYLE, 6), ValidationError);
    CHECK_THROWS_AS(validateDiscipline(-50, tempo::v1::STROKE_FREESTYLE, 6), ValidationError);
    CHECK_THROWS_AS(validateDiscipline(50, tempo::v1::STROKE_FREESTYLE, -1), ValidationError);

    // Times from one hundredth to kMaxTimeMs, in full hundredths.
    domain::validateResult(RESULT_STATUS_OK, 10, "");
    CHECK_THROWS_AS(domain::validateResult(RESULT_STATUS_OK, domain::kMaxTimeMs + 10, ""), ValidationError);
    CHECK_THROWS_AS(domain::validateResult(RESULT_STATUS_OK, 0, ""), ValidationError);
    CHECK_THROWS_AS(domain::validateResult(RESULT_STATUS_OK, -10, ""), ValidationError);
    CHECK_THROWS_AS(domain::validateResult(RESULT_STATUS_OK, 1, ""), ValidationError);
    // No time without a finished swim, no reason without a disqualification.
    CHECK_THROWS_AS(domain::validateResult(RESULT_STATUS_DNF, 10, ""), ValidationError);
    CHECK_THROWS_AS(domain::validateResult(RESULT_STATUS_DSQ, 10, ""), ValidationError);
    CHECK_THROWS_AS(domain::validateResult(RESULT_STATUS_DNS, 0, "ill"), ValidationError);
    CHECK_THROWS_AS(domain::validateResult(RESULT_STATUS_OK, 30000, "fast"), ValidationError);
    CHECK_THROWS_AS(domain::validateResult(tempo::v1::RESULT_STATUS_UNSPECIFIED, 0, ""), ValidationError);
    CHECK_THROWS_AS(domain::validateResult(static_cast<tempo::v1::ResultStatus>(42), 0, ""), ValidationError);

    // Reasons and names are counted in characters, not bytes.
    std::string reason;
    for (std::size_t i = 0; i < domain::kMaxReasonLength; ++i) {
        reason += "ä";
    }
    domain::validateResult(RESULT_STATUS_DSQ, 0, reason);
    CHECK_THROWS_AS(domain::validateResult(RESULT_STATUS_DSQ, 0, reason + "x"), ValidationError);
    domain::validateClubName(std::string(domain::kMaxNameLength, 'x'));
    CHECK_THROWS_AS(domain::validateClubName(std::string(domain::kMaxNameLength + 1, 'x')), ValidationError);
}

DROGON_TEST(DateRules)
{
    using tempo::domain::validateDate;
    validateDate("");  // no date
    validateDate("2027-01-01");
    validateDate("2027-12-31");
    validateDate("2028-02-29");

    for (const auto* invalid : {"2027-13-01", "2027-00-10", "2027-01-32", "2027-01-00", "2027-1-05", "27-01-05",
                                "2027-01-05T10:00", " 2027-01-05", "2027-01-05 ", "05.01.2027", "2027/01/05",
                                "today"}) {
        CHECK_THROWS_AS(validateDate(invalid), ValidationError);
    }
}

DROGON_TEST(DatesMustExistInTheCalendar)
{
    using tempo::domain::validateDate;
    validateDate("2028-02-29");
    validateDate("2000-02-29");  // a leap year, unlike 1900
    for (const auto* impossible : {"2027-02-29", "2027-02-30", "1900-02-29", "2027-04-31", "2027-11-31"}) {
        CHECK_THROWS_AS(validateDate(impossible), ValidationError);
    }
}
