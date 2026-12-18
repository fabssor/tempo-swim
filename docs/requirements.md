# Requirements: Tempo (swimming competition software)

Status: agreed scope for version 1. Last updated: 2026-12-13 (usability notes).

## 1. Goal

Software to organize and run swimming competitions: create a competition, register
participants, assign them to heats and lanes, enter times by hand and show live
leaderboards. Several devices on the local network share one server.

## 2. Platforms and deployment

- **Server:** a standalone application that owns the database and the API. It runs on a
  PC or server in the local network.
- **Clients:** a Flutter app. **Desktop first (Windows and Linux)**, then a web app.
  Android and iOS come later. Linux is also the main development platform.
- **Embedded mode:** the PC client can run the server itself ("On this computer") so
  that small events need only one machine. The user chooses the folder for the data
  (database etc.); the last choice is remembered. Other devices can connect only if
  the user allows it.
- **Network:** local WiFi or LAN only. Public internet access is not required.
- **Offline sync:** not required. Clients need a connection to the server.

## 3. Users and permissions

- No logins in version 1. Everyone who can reach the server can read and write.
  **Planned change (2026-12-18):** an optional password for other devices and setup rights given by
  the host (§5.19–22) replace this; still no user accounts.
- Anyone can overwrite any entry (last write wins).
- **Every change is logged** in an audit log: what changed, old and new value, when, and
  which client made the change.

## 4. Domain model

### 4.1 Competition
- Created by the host, with a name, date and optional location.
- Contains **disciplines**, defined freely by the host (for example "50 m freestyle").
- The **overall result** is computed from all disciplines of the competition (see 4.7).

### 4.2 Discipline
- Defined by **distance (m) and stroke** (freestyle, backstroke, breaststroke, butterfly,
  medley). The name is generated, e.g. "50 m Freestyle". Each combination may occur only
  once per competition.
- **Number of lanes, set per discipline** (1–20).
- Order within the competition (the running order), changed by drag and drop.

### 4.3 Participants and clubs
- **Individuals only** (no relays).
- Fields: first name, last name, **birth year**, **gender (male / female)**, optional **club**.
- Clubs appear on start lists and results. There is no club ranking.
- Participants and clubs are stored **per competition**. Participants can be
  **imported/copied from a previous competition**.
- A participant registers for one or more disciplines of the competition.
- **Clubs are a list per competition** (renaming a club changes it everywhere). A club
  name exists once per competition (ignoring case). A club with participants cannot be
  deleted.
- The same person (first name, last name, birth year; names ignoring case) exists only once
  per competition.
- **Import from a previous competition:** pick participants (default: all). Registrations
  are not copied. Clubs are matched by name or created. People who already exist are
  skipped.

### 4.4 Age groups (categories)
- Set **after participant registration**, when the real ages of the field are known.
  Generated automatically from settings; the host can adjust them.
- Generation uses **fixed-width bands**: the host chooses a band width (for example 2 years)
  and a range. The top group is open-ended (for example "18+"); a bottom open group is
  optional.
- Age = competition year − birth year.
- Each age group exists **once per gender**: a category is (age group, gender).
- Each participant belongs to exactly one category, derived from birth year and gender.
- Rules: groups are ordered from youngest to oldest and must not overlap; only the first
  group may be open at the bottom and only the last one at the top. Gaps are allowed but
  the client warns (swimmers in a gap get no category). No groups at all means one open
  group per gender.
- If the competition has no date yet, the current year is used to compute ages.

### 4.5 Starting the competition and locking the setup
Nothing is locked while the competition is **set up**. A button **Start competition**
(on the Times page) starts the **execution** and locks the setup on all devices. Times can
only be entered (and cleared) once it has started. **Back to setup** (on the Times page) is
always possible, also when times have been entered; while the competition is set up, no
times can be entered. *(all enforced by the server, in the transaction of the change)*

- **Started: the whole setup is locked:** disciplines (creating, changing, deleting,
  reordering), age groups, the year of the date, participants (adding, changing, deleting,
  importing), clubs, registrations and heats (seeding, reseeding, moving, adding, clearing).
  Name, location and day of the competition's date can still be changed.
- **Set up: everything can be changed:** disciplines (also distance and stroke with
  registrations, and deleting one, which unregisters its swimmers and removes its heats),
  age groups, the year of the date, registrations, participants, clubs, heats. A change that
  makes heats wrong removes only what no longer fits, in the same write: the lane of an
  unregistered or deleted swimmer, of a swimmer whose category changed (birth year, gender,
  age groups, year) and lanes above a lowered lane count; heats that lose their last swimmer
  disappear. The client asks for confirmation first and says how many swimmers lose their
  lane. The changed heats travel in the event of the change.
- **Times are never lost** by going back to setup: a swimmer with a time in a discipline
  cannot be deleted, unregistered from that discipline, taken out of its heats (moving them
  to another lane or heat is fine) or moved to another category (birth year, gender, age
  groups, year). A discipline with times cannot be deleted, and its distance and stroke
  cannot change. To remove such a swimmer, start the competition, clear the time, go back to
  setup. New swimmers can be added, and swimmers without a time can be changed and removed
  as above.
- Existing databases: a competition that already has results counts as started.

### 4.6 Heats and lanes
- Heats are formed **separately per category**; categories are never mixed in a heat.
  **Planned change (2026-12-18, §5.24):** seeding stays per category, but the host may move
  a swimmer by hand into a heat of another age group after a confirmation.
- Default seeding is **random**. The host can reseed whenever needed.
- The host can **adjust the assignment by hand**: move or swap swimmers, and put late
  registrations into free lanes.
- The lane count comes from the discipline.
- Random seeding per category (age groups youngest first, female before male): the swimmers
  are shuffled and spread evenly over as few heats as possible (larger heats last), filling
  lanes from the center outwards. Swimmers whose age falls into a gap are not seeded.

### 4.7 Results
- **One final time** per participant per discipline, typed in by hand.
- Precision: **hundredths of a second** (display `m:ss.hh`). Stored as **integer
  milliseconds**.
- Instead of a time, a result can have a status: **DNS** (did not start), **DNF** (did not
  finish) or **DSQ** (disqualified, with an optional free-text reason).
- Entries can be overwritten; each change goes into the audit log.

### 4.8 Rankings
- **Per discipline and category:** sorted by time, ascending.
- **Overall per category:** sum of the participant's times in all disciplines of the
  competition.
  - A participant with a missing time, DNS, DNF or DSQ in any discipline gets **no
    overall rank**. They are listed below the ranked participants.
  - **Running totals:** participants still missing a discipline show the sum of their
    times so far, marked (for example "2 of 3"), in groups: first those missing one
    discipline, then those missing two, and so on, each group sorted by total.
    Participants with DNS, DNF or DSQ come last.
- **Ties:** shared rank, and the next rank is skipped (1, 2, 2, 4).
- Participants with DNS, DNF or DSQ get no rank in that discipline.

## 5. Client features (version 1)

1. Create, edit and delete a competition: disciplines, lanes per discipline, age group
   generation. *(done)*
   - **Edit from the overview:** the "Edit competition" button (name, date, location,
     delete) moves from the competition's page to its entry in the list of competitions.
2. Manage participants and clubs, and import them from a previous competition.
   *(done)*
3. Registration: assign participants to disciplines. *(done)*
4. Heat and lane assignment: random seeding, reseeding, manual editing. *(done)*
5. Time entry per heat: time or DNS, DNF or DSQ. *(done)*
   - **One heat per page,** so that times are entered heat by heat without scrolling. The
     page shows the discipline, the heat ("Heat 3 of 7"), its category and one row per
     lane. A heat of up to 10 lanes must fit on a laptop screen (e.g. 1366 × 768).
   - Buttons and keyboard shortcuts go to the previous and next heat, in the running
     order: after the last heat of a discipline comes the first heat of the next one.
   - Enter moves to the next swimmer; after the last swimmer it opens the next heat.
   - The page shows which heats are complete, and any heat can be opened directly.
   - Swimmers without a heat (all of them if the discipline has no heats yet) get a page
     of their own after the discipline's last heat; that page may scroll.
   - **Unlikely times:** a time far off the other times of its discipline and category
     (for example less than half or more than twice their median) is saved only after a
     confirmation. One extra digit is enough: 31225 gives 3:12.25 instead of 0:31.25.
     With fewer than two other times there is nothing to compare with, so nothing is asked.
6. Leaderboards per discipline and category, and overall, with time gaps and running
   totals (4.8). *(done)*
   - **Time gaps:** in each ranking (per discipline and overall), every ranked swimmer
     after the first shows the gap to the swimmer directly ahead, for example "+0.45".
7. **Scoreboard view** in the client (full screen, live updates), with running totals
   (4.8) and next heats. *(done)*
   - **Next heats:** a mode that shows the start list of the next heats (lane, name,
     club), so that swimmers find their lane. It follows the time entry: it shows the
     first heats that have no times yet.
8. Printing or PDF export of start lists and results, generated **on the client**.
9. Change log view.
10. Start page: work "On this computer" (with a data folder of choice) or connect to a
    server (IP and port). *(done)*
11. **Navigation in two parts:** the sidebar groups the sections into **Setup**
    (disciplines, participants, registration, age groups, heats) and **Execution**
    (times and results). The icon-only sidebar separates them with a line. *(done)*
12. **Form buttons:** the main button of a form or dialog (Add, Create, Save, …) stays
    disabled until everything required is filled in and valid, instead of reporting
    errors only after the click. *(done)*
13. **Plain error messages:** an error says in plain words and in the UI language what went
    wrong and what to do, for example "Cannot reach the server at localhost:8080. Check that
    it is running and that the address is correct." Technical text (today "ClientException
    with SocketException: Connection refused …") is shown only on request. *(done)*
14. **Closing the hosting app:** with "On this computer", closing the app stops the server
    for every device. With no other device connected it closes right away; otherwise it
    shows how many devices are connected and closes only after the user confirms. *(done;
    the count comes from `GET /api/v1/connections`, the open event streams.)* Still open:
    naming the devices (with §5.21) and the other devices showing that the host closed the
    connection, instead of trying to reconnect ("Reconnecting…"); the server would
    announce that it is closing.
15. **Language:** English and German; the app follows the system language unless one is
    chosen in the settings. *(done)*
    - **Dropdown with flags** (System, English with the British flag, Deutsch with the
      German flag) in the settings and also on the start page. The flags are images:
      Windows shows flag emoji as two letters.
16. **Date change in the competition dialog:** changing the date so that the year changes
    changes every swimmer's age and so possibly their category. Before the start the dialog
    first says how many swimmers would lose their lane and asks for confirmation, like the
    age group and registration changes do (the server trims the heats in the same write).
    After the start the dialog does not allow a changed year (the server rejects it), and
    neither does it when a swimmer with a time would change category; both are refused
    with a plain message and the dialog opens again with what was entered. *(done)*
17. **Complete the locking (decided 2026-12-17):** started = the whole setup locked; only
    Back to setup unlocks it, also with times, and then no times can be entered; times are
    never lost in the setup. The rules are in §4.5. *(done)*
18. **Resume instead of start:** the Times page of a competition that is not running says
    "The competition has not started yet" with "Start competition" only before its first
    start. After "Back to setup" it says that the competition is paused for setup changes,
    and the button reads "Resume competition" ("Wettkampf fortsetzen"). The competition
    remembers that it was started once (`was_started`). *(done)*
19. **Optional password for other devices:** when the host opens the data with "allow
    other devices", they can set a password or leave it empty. With a password, another
    device enters it once when it connects, and the server refuses requests and live
    events without it; without one, any device on the network can connect. The host's own
    device never needs it.
20. **Setup only on the host:** only the host device (the one that opened the data on this
    computer) sees and changes the setup. Other devices only enter times (and see the
    results and the scoreboard); the server enforces this, not just the client.
21. **Connected devices screen:** the host sees the devices connected right now, each with
    its metadata (name, address, connected since, last activity, rights).
22. **Setup rights for other devices:** on that screen the host can allow a device to
    change the setup too, and take that right back.
23. **Visible drop targets in the heats:** drag and drop stays, but while a swimmer is
    dragged, every place it can go to (free lane, occupied lane = swap, the unassigned
    panel) is marked, the place under the pointer stands out, and places it cannot go to
    look different. Designed with the `frontend-design` skill and ui-review §6.8.
24. **Mixed age groups in a heat:** a swimmer can be moved by hand into a heat of another
    age group, after a confirmation that names both age groups. Today a heat carries one
    category (`age_group_index`, `gender`), and the server, the trimming of heats
    (`pruneHeats`/`lanesLost`), the Times subtitle and the scoreboard rely on it.
25. **Heat navigation on the Times page:** the owner finds the running-order strip
    (scrolling) inconvenient and liked the earlier heat badges better. Rethink it: badges
    again, or something better that shows every heat without scrolling.
26. **Fill a free lane from the lane:** tapping a free lane while no swimmer is picked
    (today nothing happens) opens a picker for that lane: the swimmers of the discipline
    without a lane first, with search, then those in other heats (moved). Swimmers that do
    not fit the heat follow the rules of §5.24. Choosing one puts them into the lane.

All connected clients see changes **live**.

## 6. Out of scope for version 1

- Federation rule sets (DSV, World Aquatics), points tables, records
- Lenex import and export
- Electronic timing hardware, external scoreboards and video output
- Relays, club rankings
- Logins and permissions
- Public internet access, live results for spectators
- Offline mode and synchronization
- Mobile apps (planned for later)
- Backups of the database (planned for later): a copy when the server starts and before
  risky actions such as reseeding or deleting a competition, and a "Save a copy" button

## 7. Technical decisions

| Topic | Decision |
|---|---|
| Server language | C++20, CMake; builds on Linux and Windows |
| Server framework | Drogon |
| Database | SQLite (behind a repository layer so PostgreSQL stays possible) |
| API | REST for commands and queries, **server-sent events (SSE)** for live updates |
| Schema | Protobuf `.proto` files as the single source of truth; code is generated for C++ and Dart |
| Wire format | proto3 **JSON mapping** (SSE carries only text; JSON is easy to debug) |
| Times | integer milliseconds |
| Client | Flutter, desktop first (Windows + Linux), web later. Android and iOS: skeleton only; they connect to a server and cannot host one (no "On this computer"); phone layouts, signing and store release are open |
| Client state management | Riverpod (without code generation) |
| PDF / printing | client side (Flutter `pdf` package) |
| Repository | monorepo: `protocol/`, `server/`, `client/`, `docs/`; possibly public on GitHub |

### Live updates (draft)
- Each write is stored in the database together with its audit log entry and increments a
  global **revision number**.
- The server sends an event over `GET /events` (SSE), for example
  `ResultChanged{discipline_id, participant_id, revision}`.
- After a reconnect, a client sends `Last-Event-ID` and catches up on missed events. If
  the gap is too large, it reloads everything.

### Testing
- **Multi-device integration test** *(open)*: several clients (at least three, each with
  its own connection and client state) work at the same time on one server and database
  and run a whole competition: setup, participants and registrations, heats, times
  entered in parallel (also for the same swimmer), results. It runs in `scripts/check.sh`
  with the other integration tests and checks that:
  - after every step all clients show the same data, equal to a fresh load;
  - every client receives every event exactly once, in revision order;
  - when two clients write the same result, the last write wins everywhere and the
    change log has both writes with their client names;
  - a client that drops out catches up via `Last-Event-ID`, or reloads everything if the
    gap is too large;
  - a burst of random concurrent changes from all clients ends in the same state on every
    client.

- **Static analysis and code style** *(open)*: what exists today is `flutter analyze` with
  the default `flutter_lints` and the server's compiler warnings (`-Wall -Wextra
  -Wpedantic`, `/W4` on MSVC). To add, in `scripts/check.sh` and the pipeline, so one
  command checks everything:
  - Dart: a stricter `analysis_options.yaml` (strict language modes and a chosen set of
    extra lints), `dart format --set-exit-if-changed`, a check for unused code, files and
    dependencies.
  - C++: `clang-format` with a checked-in `.clang-format`, `clang-tidy` (bug-prone,
    performance and modernize checks, tuned so it stays quiet) and `cppcheck`; warnings as
    errors in the pipeline (`-Werror`); unit tests also under AddressSanitizer and
    UndefinedBehaviorSanitizer (and ThreadSanitizer for the event hub) in a separate
    pipeline job.
  - Both: a scan of dependencies for known vulnerabilities, and optionally GitHub CodeQL.
  New findings are fixed or explicitly suppressed with a reason; existing ones are cleaned
  up first so the checks can start green.
- **Licence audit of the dependencies** *(open)*: an inventory of everything we use or ship,
  with its licence and version:
  - Dart packages and Flutter plugins (including transitive ones), C++ libraries (Drogon and
    its dependencies, protobuf, SQLite, jsoncpp, zlib, OpenSSL, the vcpkg packages), fonts,
    icons and other assets.
  - All of them must have a permissive licence (MIT, BSD, Apache-2.0, zlib, public domain;
    OFL for fonts). Anything copyleft (GPL, LGPL, AGPL, MPL) or without a clear licence is
    replaced or discussed before it stays; note OpenSSL's licence and the Windows runtime.
  - The result goes into a third-party notices file (`THIRD_PARTY_NOTICES`) that ships with
    the releases, generated by a script so it stays current.
  - The pipeline checks the licences of dependencies and fails on a new one that is not on
    the allowed list.
- **Performance tests** *(open)*: benchmarks that measure the speed of server and client.
  They set no required targets; their purpose is to show when a change makes something
  noticeably slower. They run in the pipeline and each result is compared with the last one
  on `main`.
  - Server: a large synthetic competition (many swimmers, registrations and heats) in a
    scratch database; the duration of typical REST reads and writes, a burst of writes,
    event fan-out to many connected clients (SSE), start-up and loading of the whole
    competition.
  - Client: building and ranking the larger data sets (results and leaderboards in
    `domain/results.dart`, heat seeding), and frame times of the heavy pages (Heats,
    Times, Results) in a widget benchmark.
  - Results are stored per run (JSON, kept as a pipeline artifact) and shown in the run
    summary with the change against `main`. Shared CI machines are noisy, so compare
    medians of several runs, report every change, and fail the check only for a large
    slowdown (the limit is decided when the tests exist). The tests also run locally, e.g.
    `scripts/perf.sh`, without failing.

### Continuous integration and releases *(open)*
- **Checks**: GitHub Actions run `scripts/check.sh` on every push and pull request.
  The performance tests run there too (see Testing).
- **Releases from tags**: pushing a version tag (e.g. `v1.0.0`) builds the client and the
  server for Linux and Windows and creates a GitHub release for that tag with the builds
  attached. No release is created by hand; creating the tag is the only step.
