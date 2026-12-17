#include "domain/rules.h"
#include "storage/store_internal.h"

namespace tempo::storage {

namespace {

constexpr std::string_view kEntity = "club";
constexpr std::string_view kColumns = "id, competition_id, name, revision";

v1::Club readClubRow(const Statement& stmt)
{
    v1::Club club;
    club.set_id(stmt.columnInt64(0));
    club.set_competition_id(stmt.columnInt64(1));
    club.set_name(stmt.columnText(2));
    club.set_revision(stmt.columnInt64(3));
    return club;
}

}  // namespace

std::optional<v1::Club> Store::findClub(std::int64_t clubId)
{
    auto stmt = db_.prepare("SELECT " + std::string(kColumns) + " FROM club WHERE id = ?");
    stmt.bind(1, clubId);
    if (!stmt.step()) {
        return std::nullopt;
    }
    return readClubRow(stmt);
}

v1::Club Store::requireClub(std::int64_t clubId)
{
    auto club = findClub(clubId);
    if (!club) {
        throw NotFoundError("club " + std::to_string(clubId) + " not found");
    }
    return std::move(*club);
}

// Case-insensitive for ASCII letters (SQLite NOCASE), like the unique index.
std::optional<v1::Club> Store::findClubByName(std::int64_t competitionId, const std::string& name,
                                              std::int64_t exceptId)
{
    auto stmt = db_.prepare("SELECT " + std::string(kColumns) +
                            " FROM club WHERE competition_id = ? AND name = ? COLLATE NOCASE AND id != ?");
    stmt.bind(1, competitionId).bind(2, name).bind(3, exceptId);
    if (!stmt.step()) {
        return std::nullopt;
    }
    return readClubRow(stmt);
}

std::vector<v1::Club> Store::queryClubs(std::int64_t competitionId)
{
    auto stmt = db_.prepare("SELECT " + std::string(kColumns) +
                            " FROM club WHERE competition_id = ? ORDER BY name COLLATE NOCASE, id");
    stmt.bind(1, competitionId);
    std::vector<v1::Club> result;
    while (stmt.step()) {
        result.push_back(readClubRow(stmt));
    }
    return result;
}

// Inserts without audit entry or event; the caller writes those.
v1::Club Store::insertClub(std::int64_t competitionId, const std::string& name, std::int64_t revision)
{
    db_.prepare("INSERT INTO club (competition_id, name, revision) VALUES (?, ?, ?)")
        .bind(1, competitionId)
        .bind(2, name)
        .bind(3, revision)
        .run();
    v1::Club club;
    club.set_id(db_.lastInsertRowId());
    club.set_competition_id(competitionId);
    club.set_name(name);
    club.set_revision(revision);
    return club;
}

std::vector<v1::Club> Store::listClubs(std::int64_t competitionId)
{
    std::lock_guard lock(mutex_);
    requireCompetition(competitionId);
    return queryClubs(competitionId);
}

v1::Club Store::createClub(std::int64_t competitionId, const v1::CreateClubRequest& request,
                           const ChangeContext& context)
{
    const auto name = detail::trimmed(request.name());
    domain::validateClubName(name);

    return write([&](std::int64_t revision, v1::Event& event) {
        detail::requireSetup(requireCompetition(competitionId), "no club can be added");
        if (findClubByName(competitionId, name, 0)) {
            throw ValidationError("a club named \"" + name + "\" already exists");
        }
        const auto club = insertClub(competitionId, name, revision);
        writeAudit(revision, context, kEntity, club.id(), "create", nullptr, &club);
        *event.mutable_club_changed()->mutable_club() = club;
        return club;
    });
}

v1::Club Store::updateClub(std::int64_t clubId, const v1::UpdateClubRequest& request, const ChangeContext& context)
{
    const auto name = detail::trimmed(request.name());
    domain::validateClubName(name);

    return write([&](std::int64_t revision, v1::Event& event) {
        const auto old = requireClub(clubId);
        detail::requireSetup(requireCompetition(old.competition_id()), "the clubs cannot be changed");
        if (findClubByName(old.competition_id(), name, clubId)) {
            throw ValidationError("a club named \"" + name + "\" already exists");
        }
        auto club = old;
        club.set_name(name);
        club.set_revision(revision);
        db_.prepare("UPDATE club SET name = ?, revision = ? WHERE id = ?")
            .bind(1, name)
            .bind(2, revision)
            .bind(3, clubId)
            .run();
        writeAudit(revision, context, kEntity, clubId, "update", &old, &club);
        *event.mutable_club_changed()->mutable_club() = club;
        return club;
    });
}

void Store::deleteClub(std::int64_t clubId, const ChangeContext& context)
{
    write([&](std::int64_t revision, v1::Event& event) {
        const auto old = requireClub(clubId);
        detail::requireSetup(requireCompetition(old.competition_id()), "no club can be deleted");
        auto used = db_.prepare("SELECT COUNT(*) FROM participant WHERE club_id = ?");
        used.bind(1, clubId);
        used.step();
        if (const auto count = used.columnInt64(0); count > 0) {
            throw ValidationError("the club still has " + std::to_string(count) + " participant(s)");
        }
        db_.prepare("DELETE FROM club WHERE id = ?").bind(1, clubId).run();
        writeAudit(revision, context, kEntity, clubId, "delete", &old, nullptr);
        auto* deleted = event.mutable_club_deleted();
        deleted->set_competition_id(old.competition_id());
        deleted->set_club_id(clubId);
        return true;
    });
}

}  // namespace tempo::storage
