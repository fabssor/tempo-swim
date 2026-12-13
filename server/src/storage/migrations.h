#pragma once

namespace swim::storage {

class Database;

// Brings the schema up to the newest version. Uses SQLite's user_version
// pragma to remember which migrations already ran.
void migrate(Database& db);

}  // namespace swim::storage
