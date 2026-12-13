#include "domain/rules.h"

#include "common/errors.h"

#include <chrono>
#include <regex>

namespace tempo::domain {

namespace {

std::string groupName(int index)
{
    return "age group " + std::to_string(index + 1);
}

}  // namespace

void validateAgeGroups(const google::protobuf::RepeatedPtrField<v1::AgeGroup>& groups)
{
    for (int i = 0; i < groups.size(); ++i) {
        const auto& group = groups[i];
        if ((group.has_min_age() && (group.min_age() < 0 || group.min_age() > kMaxAge)) ||
            (group.has_max_age() && (group.max_age() < 0 || group.max_age() > kMaxAge))) {
            throw ValidationError(groupName(i) + ": ages must be between 0 and " + std::to_string(kMaxAge));
        }
        if (group.has_min_age() && group.has_max_age() && group.min_age() > group.max_age()) {
            throw ValidationError(groupName(i) + ": minimum age is greater than maximum age");
        }
        if (i == 0) {
            continue;
        }
        const auto& previous = groups[i - 1];
        if (!previous.has_max_age()) {
            throw ValidationError(groupName(i) + ": only the last age group may be open at the top");
        }
        if (!group.has_min_age()) {
            throw ValidationError(groupName(i) + ": only the first age group may be open at the bottom");
        }
        if (group.min_age() <= previous.max_age()) {
            throw ValidationError(groupName(i) + " overlaps " + groupName(i - 1) +
                                  " (groups must be ordered from youngest to oldest)");
        }
    }
}

void validateDiscipline(int distanceM, v1::Stroke stroke, int laneCount)
{
    if (distanceM < 1 || distanceM > kMaxDistanceM) {
        throw ValidationError("distance must be between 1 and " + std::to_string(kMaxDistanceM) + " m");
    }
    if (stroke == v1::STROKE_UNSPECIFIED || !v1::Stroke_IsValid(stroke)) {
        throw ValidationError("stroke is missing or unknown");
    }
    if (laneCount < 1 || laneCount > kMaxLanes) {
        throw ValidationError("lane count must be between 1 and " + std::to_string(kMaxLanes));
    }
}

namespace {

// Number of UTF-8 code points: every byte that is not a continuation byte.
std::size_t characterCount(const std::string& text)
{
    std::size_t length = 0;
    for (const unsigned char c : text) {
        length += (c & 0xC0) != 0x80 ? 1 : 0;
    }
    return length;
}

void validateName(const std::string& name, const std::string& what)
{
    if (name.empty()) {
        throw ValidationError(what + " must not be empty");
    }
    if (characterCount(name) > kMaxNameLength) {
        throw ValidationError(what + " must not be longer than " + std::to_string(kMaxNameLength) + " characters");
    }
}

}  // namespace

void validateParticipant(const std::string& firstName, const std::string& lastName, int birthYear,
                         v1::Gender gender, int currentYear)
{
    validateName(firstName, "first name");
    validateName(lastName, "last name");
    if (birthYear < kMinBirthYear || birthYear > currentYear) {
        throw ValidationError("birth year must be between " + std::to_string(kMinBirthYear) + " and " +
                              std::to_string(currentYear));
    }
    if (gender != v1::GENDER_MALE && gender != v1::GENDER_FEMALE) {
        throw ValidationError("gender must be male or female");
    }
}

void validateClubName(const std::string& name)
{
    validateName(name, "club name");
}

void validateResult(v1::ResultStatus status, int timeMs, const std::string& dsqReason)
{
    if (status == v1::RESULT_STATUS_UNSPECIFIED || !v1::ResultStatus_IsValid(status)) {
        throw ValidationError("result status is missing or unknown");
    }
    if (status == v1::RESULT_STATUS_OK) {
        if (timeMs <= 0 || timeMs > kMaxTimeMs) {
            throw ValidationError("time must be between 0:00.01 and 99:59.99");
        }
        if (timeMs % 10 != 0) {
            throw ValidationError("time must be given in full hundredths of a second");
        }
    } else if (timeMs != 0) {
        throw ValidationError("a time is only allowed for a finished swim");
    }
    if (status != v1::RESULT_STATUS_DSQ && !dsqReason.empty()) {
        throw ValidationError("a reason is only allowed for a disqualification");
    }
    if (characterCount(dsqReason) > kMaxReasonLength) {
        throw ValidationError("reason must not be longer than " + std::to_string(kMaxReasonLength) + " characters");
    }
}

void validateDate(const std::string& date)
{
    if (date.empty()) {
        return;
    }
    static const std::regex kIsoDate(R"(^(\d{4})-(\d{2})-(\d{2})$)");
    std::smatch parts;
    const auto number = [&](int i) { return std::stoi(parts[i].str()); };
    const auto exists = [&] {
        return std::chrono::year_month_day{std::chrono::year{number(1)},
                                           std::chrono::month{static_cast<unsigned>(number(2))},
                                           std::chrono::day{static_cast<unsigned>(number(3))}}
            .ok();
    };
    if (!std::regex_match(date, parts, kIsoDate) || !exists()) {
        throw ValidationError("date must be a date in the format YYYY-MM-DD");
    }
}

}  // namespace tempo::domain
