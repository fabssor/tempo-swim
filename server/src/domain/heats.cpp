#include "domain/heats.h"

#include "common/errors.h"

#include <algorithm>
#include <chrono>
#include <cstdlib>
#include <set>

namespace tempo::domain {

namespace {

// Running order of categories: age group ascending, female before male.
auto categoryOrder(const Category& c)
{
    return std::pair(c.ageGroupIndex, c.gender == v1::GENDER_FEMALE ? 0 : 1);
}

std::string heatName(int index)
{
    return "heat " + std::to_string(index + 1);
}

}  // namespace

int referenceYear(const std::string& date, int currentYear)
{
    if (date.size() >= 4) {
        return std::atoi(date.substr(0, 4).c_str());
    }
    return currentYear;
}

int currentYear()
{
    const std::chrono::year_month_day today{std::chrono::floor<std::chrono::days>(std::chrono::system_clock::now())};
    return static_cast<int>(today.year());
}

std::optional<int> ageGroupIndexFor(const google::protobuf::RepeatedPtrField<v1::AgeGroup>& groups, int age)
{
    if (groups.empty()) {
        return 0;
    }
    for (int i = 0; i < groups.size(); ++i) {
        const auto& g = groups[i];
        if ((!g.has_min_age() || age >= g.min_age()) && (!g.has_max_age() || age <= g.max_age())) {
            return i;
        }
    }
    return std::nullopt;
}

std::optional<Category> categoryOf(const google::protobuf::RepeatedPtrField<v1::AgeGroup>& groups, int referenceYear,
                                   const v1::Participant& participant)
{
    const auto index = ageGroupIndexFor(groups, referenceYear - participant.birth_year());
    if (!index) {
        return std::nullopt;
    }
    return Category{*index, participant.gender()};
}

std::vector<int> laneOrder(int laneCount)
{
    std::vector<int> lanes(static_cast<std::size_t>(std::max(laneCount, 0)));
    for (int i = 0; i < laneCount; ++i) {
        lanes[static_cast<std::size_t>(i)] = i + 1;
    }
    // Distance from the center, doubled to stay in integers; ties: lower lane first.
    std::stable_sort(lanes.begin(), lanes.end(),
                     [laneCount](int a, int b) { return std::abs(2 * a - laneCount - 1) < std::abs(2 * b - laneCount - 1); });
    return lanes;
}

std::vector<v1::Heat> seedHeats(std::vector<SeedEntry> swimmers, int laneCount, std::mt19937& rng)
{
    if (laneCount < 1) {
        throw ValidationError("lane count must be at least 1");
    }
    // Stable order before shuffling, so the result depends only on the rng.
    std::sort(swimmers.begin(), swimmers.end(), [](const SeedEntry& a, const SeedEntry& b) {
        return std::pair(categoryOrder(a.category), a.participantId) <
               std::pair(categoryOrder(b.category), b.participantId);
    });

    const auto lanes = laneOrder(laneCount);
    std::vector<v1::Heat> heats;
    for (auto begin = swimmers.begin(); begin != swimmers.end();) {
        const auto category = begin->category;
        const auto end = std::find_if(begin, swimmers.end(), [&](const SeedEntry& s) { return s.category != category; });
        std::shuffle(begin, end, rng);

        const auto count = static_cast<int>(end - begin);
        const int heatCount = (count + laneCount - 1) / laneCount;
        const int base = count / heatCount;
        const int larger = count % heatCount;  // the last `larger` heats get one more
        auto next = begin;
        for (int h = 0; h < heatCount; ++h) {
            const int size = base + (h >= heatCount - larger ? 1 : 0);
            v1::Heat heat;
            heat.set_age_group_index(category.ageGroupIndex);
            heat.set_gender(category.gender);
            std::vector<std::pair<int, std::int64_t>> assigned;
            for (int i = 0; i < size; ++i, ++next) {
                assigned.emplace_back(lanes[static_cast<std::size_t>(i)], next->participantId);
            }
            std::sort(assigned.begin(), assigned.end());
            for (const auto& [lane, participantId] : assigned) {
                auto* entry = heat.add_lanes();
                entry->set_lane(lane);
                entry->set_participant_id(participantId);
            }
            heats.push_back(std::move(heat));
        }
        begin = end;
    }
    for (std::size_t i = 0; i < heats.size(); ++i) {
        heats[i].set_number(static_cast<std::int32_t>(i + 1));
    }
    return heats;
}

std::optional<std::vector<v1::Heat>> pruneHeats(const google::protobuf::RepeatedPtrField<v1::Heat>& heats,
                                                int laneCount, int ageGroupCount,
                                                const std::map<std::int64_t, std::optional<Category>>& registered)
{
    const int groupCount = std::max(ageGroupCount, 1);
    std::vector<v1::Heat> result;
    bool changed = false;
    for (const auto& heat : heats) {
        if (heat.age_group_index() >= groupCount) {
            changed = true;
            continue;
        }
        const Category category{heat.age_group_index(), heat.gender()};
        auto kept = heat;
        kept.clear_lanes();
        for (const auto& entry : heat.lanes()) {
            const auto found = registered.find(entry.participant_id());
            if (entry.lane() <= laneCount && found != registered.end() && found->second == category) {
                *kept.add_lanes() = entry;
            }
        }
        if (kept.lanes_size() != heat.lanes_size()) {
            changed = true;
            if (kept.lanes_size() == 0) {
                continue;
            }
        }
        kept.set_number(static_cast<std::int32_t>(result.size() + 1));
        result.push_back(std::move(kept));
    }
    if (!changed) {
        return std::nullopt;
    }
    return result;
}

void validateHeats(const google::protobuf::RepeatedPtrField<v1::Heat>& heats, int laneCount, int ageGroupCount,
                   const std::map<std::int64_t, std::optional<Category>>& registered)
{
    const int groupCount = std::max(ageGroupCount, 1);
    std::set<std::int64_t> seen;
    for (int h = 0; h < heats.size(); ++h) {
        const auto& heat = heats[h];
        if (heat.age_group_index() < 0 || heat.age_group_index() >= groupCount) {
            throw ValidationError(heatName(h) + ": unknown age group");
        }
        if (heat.gender() != v1::GENDER_MALE && heat.gender() != v1::GENDER_FEMALE) {
            throw ValidationError(heatName(h) + ": gender must be male or female");
        }
        const Category category{heat.age_group_index(), heat.gender()};
        std::set<int> lanes;
        for (const auto& entry : heat.lanes()) {
            if (entry.lane() < 1 || entry.lane() > laneCount) {
                throw ValidationError(heatName(h) + ": lane " + std::to_string(entry.lane()) +
                                      " does not exist (the discipline has " + std::to_string(laneCount) + " lanes)");
            }
            if (!lanes.insert(entry.lane()).second) {
                throw ValidationError(heatName(h) + ": lane " + std::to_string(entry.lane()) + " is used twice");
            }
            const auto found = registered.find(entry.participant_id());
            if (found == registered.end()) {
                throw ValidationError("participant " + std::to_string(entry.participant_id()) +
                                      " is not registered for the discipline");
            }
            if (!seen.insert(entry.participant_id()).second) {
                throw ValidationError("participant " + std::to_string(entry.participant_id()) +
                                      " is in more than one lane");
            }
            if (found->second != category) {
                throw ValidationError(heatName(h) + ": participant " + std::to_string(entry.participant_id()) +
                                      " belongs to another category");
            }
        }
    }
}

}  // namespace tempo::domain
