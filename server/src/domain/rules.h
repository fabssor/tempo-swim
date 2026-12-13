#pragma once

// Validation rules of the competition setup. Pure functions without storage
// or HTTP dependencies; they throw tempo::ValidationError.

#include "tempo/v1/competition.pb.h"
#include "tempo/v1/participant.pb.h"
#include "tempo/v1/result.pb.h"

#include <google/protobuf/repeated_ptr_field.h>

#include <cstddef>
#include <string>

namespace tempo::domain {

inline constexpr int kMaxAge = 150;
inline constexpr int kMaxDistanceM = 10000;
inline constexpr int kMaxLanes = 20;
inline constexpr int kMinBirthYear = 1900;
// In characters (Unicode code points).
inline constexpr std::size_t kMaxNameLength = 100;
inline constexpr std::size_t kMaxReasonLength = 200;
// 99:59.99
inline constexpr int kMaxTimeMs = 100 * 60 * 1000 - 10;

// Groups must be ordered from youngest to oldest and must not overlap. Only
// the first group may be open at the bottom, only the last one at the top.
// Gaps are allowed (swimmers in a gap get no category; clients warn).
void validateAgeGroups(const google::protobuf::RepeatedPtrField<v1::AgeGroup>& groups);

void validateDiscipline(int distanceM, v1::Stroke stroke, int laneCount);

// Names already trimmed. Both names required, birth year in
// [kMinBirthYear, currentYear] (no birth years in the future), gender male or female.
void validateParticipant(const std::string& firstName, const std::string& lastName, int birthYear,
                         v1::Gender gender, int currentYear);

// Name already trimmed; must not be empty.
void validateClubName(const std::string& name);

// Reason already trimmed. A time (in full hundredths, up to kMaxTimeMs)
// exactly with status OK; a reason only with status DSQ.
void validateResult(v1::ResultStatus status, int timeMs, const std::string& dsqReason);

// ISO date YYYY-MM-DD or empty.
void validateDate(const std::string& date);

}  // namespace tempo::domain
