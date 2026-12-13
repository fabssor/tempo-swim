// The proto3 JSON mapping on the wire: what the client parses and sends.

#include "common/proto_json.h"
#include "tempo/v1/competition.pb.h"
#include "tempo/v1/events.pb.h"

#include <drogon/drogon_test.h>

#include <string>

namespace v1 = tempo::v1;
using tempo::fromJson;
using tempo::toJson;

namespace {

bool contains(const std::string& haystack, const std::string& needle)
{
    return haystack.find(needle) != std::string::npos;
}

}  // namespace

DROGON_TEST(JsonOutputUsesTheProto3Mapping)
{
    v1::Discipline d;
    d.set_id(7);
    d.set_distance_m(50);
    d.set_stroke(v1::STROKE_BACKSTROKE);
    const auto json = toJson(d);
    CHECK(contains(json, "\"distanceM\":50"));             // lowerCamelCase names
    CHECK(contains(json, "\"stroke\":\"STROKE_BACKSTROKE\""));  // enums by name
    CHECK(contains(json, "\"id\":\"7\""));                 // 64-bit integers as strings
    CHECK(contains(json, "\"laneCount\":0"));              // default values are written too
    CHECK(!contains(json, "\n"));                          // one line (SSE data)
}

DROGON_TEST(OptionalAgeBoundsKeepTheirPresence)
{
    // An open bound is left out; 0 is a bound.
    v1::AgeGroup openBelow;
    openBelow.set_max_age(9);
    CHECK(toJson(openBelow) == R"({"maxAge":9})");
    v1::AgeGroup babies;
    babies.set_min_age(0);
    babies.set_max_age(0);
    CHECK(toJson(babies) == R"({"minAge":0,"maxAge":0})");
    CHECK(toJson(v1::AgeGroup()) == "{}");

    v1::AgeGroup parsed;
    REQUIRE(fromJson(R"({"minAge":10})", parsed));
    CHECK(parsed.has_min_age());
    CHECK(parsed.min_age() == 10);
    CHECK(!parsed.has_max_age());
}

DROGON_TEST(JsonInputIsLenientWhereTheMappingAllows)
{
    // Integers as numbers or strings, enums by name or number.
    v1::Discipline numbers;
    REQUIRE(fromJson(R"({"id":5,"stroke":2})", numbers));
    CHECK(numbers.id() == 5);
    CHECK(numbers.stroke() == static_cast<v1::Stroke>(2));
    v1::Discipline strings;
    REQUIRE(fromJson(R"({"id":"6","stroke":"STROKE_MEDLEY"})", strings));
    CHECK(strings.id() == 6);
    CHECK(strings.stroke() == v1::STROKE_MEDLEY);

    // Unknown fields and unknown enum names (from newer clients) are ignored;
    // the rules then reject the missing value.
    v1::Discipline newer;
    REQUIRE(fromJson(R"({"distanceM":50,"stroke":"STROKE_DOLPHIN","relay":{"legs":4}})", newer));
    CHECK(newer.distance_m() == 50);
    CHECK(newer.stroke() == v1::STROKE_UNSPECIFIED);

    // Parsing replaces what the message held.
    REQUIRE(fromJson(R"({"laneCount":8})", strings));
    CHECK(strings.id() == 0);
    CHECK(strings.lane_count() == 8);
}

DROGON_TEST(InvalidJsonIsRejectedWithAReason)
{
    v1::Discipline d;
    std::string error;
    CHECK(!fromJson("{", d, &error));
    CHECK(!error.empty());
    for (const auto* invalid : {"", "null", "[1]", R"({"id":"x"})", R"({"id":1.5})", R"({"distanceM":"far"})"}) {
        CHECK(!fromJson(invalid, d));
    }
}

DROGON_TEST(EventsSurviveTheRoundTrip)
{
    v1::Event e;
    e.set_revision(12);
    auto* c = e.mutable_competition_changed()->mutable_competition();
    c->set_id(3);
    c->set_name("Bezirksmeisterschaft Süd \"Frühjahr\"\n2027");
    c->set_date("2027-03-14");
    *c->add_age_groups() = v1::AgeGroup();
    c->mutable_age_groups(0)->set_max_age(9);

    v1::Event back;
    REQUIRE(fromJson(toJson(e), back));
    CHECK(back.SerializeAsString() == e.SerializeAsString());
}
