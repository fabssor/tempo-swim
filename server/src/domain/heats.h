#pragma once

// Categories, heat seeding and heat validation. Pure functions without
// storage or HTTP dependencies; they throw tempo::ValidationError.

#include "tempo/v1/competition.pb.h"
#include "tempo/v1/heat.pb.h"
#include "tempo/v1/participant.pb.h"

#include <google/protobuf/repeated_ptr_field.h>

#include <cstdint>
#include <map>
#include <optional>
#include <random>
#include <string>
#include <vector>

namespace tempo::domain {

// A ranking category: one age group and one gender.
struct Category {
    int ageGroupIndex = 0;
    v1::Gender gender = v1::GENDER_UNSPECIFIED;

    friend auto operator<=>(const Category&, const Category&) = default;
};

// Year used to compute ages: the year of `date` (YYYY-MM-DD), or
// `currentYear` if the date is empty.
int referenceYear(const std::string& date, int currentYear);

// The current calendar year (UTC).
int currentYear();

// Index of the first group containing `age`, or nullopt (gap). An empty list
// is one open group (index 0).
std::optional<int> ageGroupIndexFor(const google::protobuf::RepeatedPtrField<v1::AgeGroup>& groups, int age);

// Category of a participant, or nullopt if their age falls into a gap.
std::optional<Category> categoryOf(const google::protobuf::RepeatedPtrField<v1::AgeGroup>& groups, int referenceYear,
                                   const v1::Participant& participant);

// Lanes from the center outwards, e.g. 8 lanes: 4 5 3 6 2 7 1 8.
std::vector<int> laneOrder(int laneCount);

struct SeedEntry {
    std::int64_t participantId = 0;
    Category category;
};

// Random seeding. Per category (age group ascending, female before male) the
// swimmers are shuffled and spread over ceil(n / laneCount) heats whose sizes
// differ by at most one (larger heats last); each heat fills lanes from the
// center outwards. Heats are numbered from 1.
std::vector<v1::Heat> seedHeats(std::vector<SeedEntry> swimmers, int laneCount, std::mt19937& rng);

// The heats without what no longer fits: lanes above `laneCount`, of swimmers
// not in `registered` or of another category, heats of an age group that does
// not exist, and heats that lose their last swimmer this way. Numbered anew.
// nullopt if everything still fits.
std::optional<std::vector<v1::Heat>> pruneHeats(const google::protobuf::RepeatedPtrField<v1::Heat>& heats,
                                                int laneCount, int ageGroupCount,
                                                const std::map<std::int64_t, std::optional<Category>>& registered);

// Checks heats given by a client (SetHeatsRequest). `registered` maps every
// participant registered for the discipline to their category (nullopt: no
// category). Numbers in the input are ignored.
void validateHeats(const google::protobuf::RepeatedPtrField<v1::Heat>& heats, int laneCount, int ageGroupCount,
                   const std::map<std::int64_t, std::optional<Category>>& registered);

}  // namespace tempo::domain
