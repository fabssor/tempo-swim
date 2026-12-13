// SQLite checkpoints the write-ahead log into the database file after every
// 1000 pages (about 4 MB), but only if the connection holds no read
// transaction when a write commits. Without checkpoints the WAL grows for as
// long as the server runs.

#include "test_support.h"

#include <filesystem>
#include <string>

using namespace tempo::test;
using tempo::storage::Store;

DROGON_TEST(TheWalIsCheckpointedWhileTheStoreIsOpen)
{
    TempDatabase file;
    Store store(file.path());
    const auto competition = newCompetition(store, "Meet");
    for (int i = 0; i < 1500; ++i) {
        newClub(store, competition, "Club " + std::to_string(i));
    }
    // About 40 MB without checkpoints.
    CHECK(std::filesystem::file_size(file.path() + "-wal") < 8'000'000);
}
