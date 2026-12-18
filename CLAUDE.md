# Tempo (swim competition software)

Read [docs/requirements.md](docs/requirements.md) (agreed scope and decisions) and
[docs/development.md](docs/development.md) (build, run, scripts) and
[docs/architecture.md](docs/architecture.md) (layout, API overview) first.

## Status (2026-12-18)

Done: server/client skeleton with live sync; competition setup (competitions, disciplines,
age groups) end to end; competitions are edited and deleted from the list of competitions (a changed year asks first when lanes would go, and is refused when a swimmer with a time would change category or after the start; `_checkDate` in `competitions_page.dart`). Clubs, participants, registrations and import from a previous
competition end to end. Navigation is a sidebar in
Lane line blue (`widgets/app_shell.dart`, icon-only below 1000 px; new pages use `AppShell`,
new sections are sidebar entries). Competition sections, in the sidebar groups Setup: Disciplines → Participants → Registration → Age groups (age groups show swimmers per
group) → Heats (random seeding per category, manual editing by drag and drop or tap; the
setup is locked once the competition is started, requirements §4.5). Execution: "Start competition" on the Times page locks the
whole setup (`detail::requireSetup` on every setup write); "Back to setup" is always possible
and then no times can be entered. Setup changes trim heats (`pruneHeats`, mirrored by `lanesLost` on the client; trimmed heats travel in `Event.heats`). Times (one heat per
page, `domain/time_entry.dart`, also for swimmers without a lane; unlikely times need a
confirmation) → Results (leaderboards per discipline and overall,
ranked on the client in `domain/results.dart`, with gaps and running totals; scoreboard view
that alternates latest results and next heats). Times are never lost in the
setup: a swimmer with a result is not deleted, unregistered, taken out of the heats or moved
to another category (server `requireTimedLanesKept`/`requireTimedCategoriesKept`, client
`timesAtStake`/`timedLanesLost` in `domain/heats.dart`). Closing the hosting app asks first while other devices are connected (count from `GET /api/v1/connections`, `TempoApp._confirmClose`). Start page: "On this computer" (client starts the bundled server for a chosen data
folder; checkbox to allow other devices, otherwise loopback only) or "Connect to server".
The UI redesign of [docs/ui-review.md](docs/ui-review.md) is built (phases 1–5): lane-rope
palette, tables (`widgets/plain_table.dart`), one lock line (`SetupLockLine`), Times with a
running-order strip, form buttons disabled until valid, plain errors (`describeError` in
`widgets/messages.dart`, technical text behind "Details"), language dropdown with painted
flags (`widgets/language_dropdown.dart`).

About dialog (`features/about/about_dialog.dart`, opened from the sidebar in `AppShell` like the settings, on every page): client version (pubspec, via
`package_info_plus`), server version (`ServerInfo.version`), "Report a bug" (GitHub issues) and
"Contribute" links through `linkOpenerProvider`. Version: one number in `client/pubspec.yaml` and
`project(... VERSION)` in `server/CMakeLists.txt`, kept equal by `scripts/check.sh`; a release tag `vX.Y.Z`
must match it.
Android and iOS skeleton: `client/android`, `client/ios`, `.github/workflows/build-mobile.yml`. Phones
only connect to a server (`canHostServerProvider`, `connection/platform_support.dart`; the start
page shows only "Connect to server"); never use `dart:io` Process or `window_manager` outside
that check. Debug APK builds locally; iOS needs a Mac (never built).

Next, in this order (see requirements §5):
1. Usability, the open points in requirements §5:
   - devices and rights (§5.19–22): an optional password set by the host that other
     devices enter when they connect; only the host sees and changes the setup, other devices
     enter times; a screen of connected devices with their metadata, where the host can
     give a device setup rights (and take them back). Server-enforced; changes §3.
   - Heats: make the drop targets of drag and drop visible (§5.23, `frontend-design`);
     allow mixing age groups in a heat after a confirmation (§5.24, changes §4.6);
     tapping a free lane opens a picker to fill it (§5.26)
   - Times: replace the scrolling running-order strip, e.g. badges again (§5.25)
   - other devices show "host closed" instead of reconnecting forever, and the confirm dialog
     names the connected devices (open in §5.14, together with §5.21)
   - the host shows how to connect: its address(es) and port (and the password, if set),
     e.g. on the screen of connected devices or in the sidebar, so others can type it in
   - mDNS (Bonjour/Zeroconf): the hosting app announces itself on the local network and
     clients find it and connect automatically (list of found servers on the start page);
     check the library per platform (Linux avahi, Windows, Android NSD, iOS Bonjour and its
     local-network permission) and that it is permissive (item 6)
   - app icon: one icon for the app and the installers on Linux, Windows, Android and iOS
     (and the window/taskbar icon); needs a design (`frontend-design`), Lane line blue
2. Multi-device integration test (requirements §7, Testing).
3. Printing/PDF on the client, change log view.
4. Releases and Windows (the pipeline is built, see docs/development.md): `ci.yml`,
   `build-windows-server.yml` (server builds and its tests pass on MSVC), `build-windows-client.yml` (client builds)
   and `build-mobile.yml` are green on GitHub. Open:
   - first release: `v0.0.1` failed (the Windows server did not build then, so no GitHub
     release exists); tag `v0.0.2` next (the tag must equal the version
     in `pubspec.yaml` and `server/CMakeLists.txt`) and check the release has the Linux tar.gz
     and the Windows zip; the Windows steps of `release.yml` (`scripts/build.ps1`) have never
     run on a runner
   - Windows on a real machine, not only CI: the client starts `tempo_server.exe` next to
     itself, data folder with umlauts, firewall prompt for other devices, shutdown through
     stdin EOF; `server/tests/test_support.h` uses `temp_directory_path().string()`, which is
     only ANSI-safe
   - `ilammy/msvc-dev-cmd@v1` still runs on Node 20 (warning on every Windows run): replace
     it if upstream does not update
   - the release also has the Android APK (debug-signed); iOS, real signing and store publishing (item 8)
   - open questions for the owner (asked, not answered yet): should release notes be written
     from the commits or a change log file (today GitHub generates them from the pull requests
     and commits, `--generate-notes`), and should the stale `v0.0.1` tag be deleted (it exists
     on GitHub without a release; left alone for now)
5. Static analysis and code style (requirements §7, Testing): today only `flutter analyze`
   with the default `flutter_lints` and the compiler warnings of the server
   (`-Wall -Wextra -Wpedantic`). Add the stricter checks for Dart and C++, in
   `scripts/check.sh` and the pipeline.
6. Licence audit of all dependencies (requirements §7, Testing): list every library, font and
   asset we use or ship (Dart packages, C++ libraries incl. Drogon and the vcpkg packages,
   Flutter plugins) with its licence, make sure all are permissive (MIT, BSD, Apache-2.0,
   zlib, OFL for fonts), replace or flag any copyleft one, keep a third-party notices file
   for the releases, and check new dependencies automatically in the pipeline.
7. Performance tests (requirements §7, Testing): benchmarks of server and client that track
   how a change affects speed (no required targets), run by the pipeline and compared with
   the last result on `main`.
8. Phones: usable layouts for Android and iOS and mobile polishing (only the start page is
   phone-ready). Tried on the Android 16 emulator (connects to a server on the host through
   `10.0.2.2`, About dialog works); found: no safe area (the language dropdown and the sidebar
   logo sit under the status bar, so handle system bars/edge-to-edge), the "TEMPO" logo wraps
   to "TEMP/O" in the icon-only sidebar, and the sidebar is always a rail beside the page
   (a bottom bar or drawer would suit phones better). Then signing and store release (the skeleton and `build-mobile.yml` exist, see
   docs/development.md; the workflow has never run).
   Bug (found 2026-12-18, not fixed yet): the links in the About dialog ("Report a bug",
   "Contribute", `LinkOpener` in `features/about/about_providers.dart`) cannot be opened.
   Find out on which platform (Linux needs `xdg-open`, which is missing on this WSL; Android
   11+ may need a `<queries>` entry for `https` VIEW in `AndroidManifest.xml`), fix it, and
   make the dialog's fallback (the address to copy) work everywhere.
9. Last: encrypted communication between the devices (today plain HTTP on the local
   network, so the optional password and all data travel readable).

## Commands

```bash
scripts/check.sh          # all checks below in one go (--quick: without integration tests)
scripts/run.sh [--release] # client (starts the server itself); scripts/build.sh [--release] to build only

# Server (from repo root). First configure downloads and builds Drogon (~2 min).
cmake -S server -B server/build -G Ninja && cmake --build server/build
./server/build/tempo_tests
./server/build/tempo_server --port 8080 --db tempo.db

# Client (Flutter is in ~/flutter/bin, add it to PATH)
cd client && flutter analyze && flutter test
TEMPO_SERVER=localhost:8080 flutter test test/server_integration_test.dart   # needs a running server
flutter run -d linux

# After changing protocol/proto/**: regenerate Dart (C++ regenerates on build)
./protocol/generate_dart.sh
```

Before finishing work: `scripts/check.sh` passes (server builds without warnings, `tempo_tests`
passes, `flutter analyze` is clean, `flutter test` and the integration tests pass).

## Architecture rules

- **Protocol** (`protocol/proto/tempo/v1`): single source of truth; proto3 JSON on the wire.
  Only add fields with new numbers. Generated Dart code is checked in
  (`client/lib/src/generated`, excluded from analysis).
- **One write = one transaction = one new revision = exactly one event.** Use
  `Store::write(...)` (store_internal.h); it bumps the revision, and the lambda writes the
  audit entry and fills the event. Never publish two events with the same revision — the
  SSE replay (`Last-Event-ID`) relies on it. Multi-item changes get one combined event
  (see `DisciplinesReordered`).
- Every write gets an `audit_log` entry with old/new value as JSON.
- Server layers: `domain/` pure rules (throw `tempo::ValidationError`), `storage/` one
  `store_<entity>.cpp` per entity, `api/` one `routes_<entity>.cpp` per entity. Path ids are
  taken as strings and parsed with `parseId` (invalid → 404). Errors map 400/404/500 in
  `respond()`.
- Migrations in `storage/migrations.cpp` are append-only.
- Validation rules exist twice: server `domain/rules.cpp` (authoritative) and client
  `lib/src/domain/` (for instant feedback). Keep them in sync.
- Client: Riverpod 3 without codegen. Server data = a `LiveNotifier` subclass
  (`connection/live_notifier.dart`): `load()` via REST + idempotent `apply(event)` comparing
  revisions; mutations apply the REST response via `applyLocal`. Feature code in
  `lib/src/features/<feature>/`.
- Page layout: `SectionPage` (`widgets/layout.dart`): fixed header with title (optional
  muted `titleDetail`, e.g. "Heat 3 of 6"), short subtitle (counts, no " · " joins) and the
  page's actions on the right (main action last, filled); `notice` for a line under the
  header such as `SetupLockLine`. While locked, actions stay in place, disabled. No floating
  action buttons; no icon-only or one-item menus for page actions. The main button of a
  form stays disabled until the form is valid; errors go through `showError`/`describeError`.
- UI texts: English and German, following the system language unless one is chosen in the
  sidebar settings or on the start page (`features/settings/`, `LanguageDropdown`; language
  and light/dark, kept on this client).
  Every text goes into both
  `client/lib/l10n/app_en.arb` (template) and `app_de.arb`; use `context.l10n.<key>`
  (`lib/src/l10n/l10n.dart`), ICU plurals for counts. Domain functions that produce text
  take `AppLocalizations` as first argument (e.g. `disciplineName(l, d)`). German terms:
  Wettkampf, Disziplin, Lage, Bahn, Lauf, Altersklasse, Jahrgang, Verein, Meldung.

## UI design

- For any UI work (a new page, dialog or widget, restyling, layout changes, a design
  review), load the `frontend-design` skill first and follow it.
- [docs/ui-review.md](docs/ui-review.md) is the agreed review and redesign plan (palette,
  type, target screens, phases). Build new UI in that direction, and update the review when a
  change makes a finding obsolete or adds a new one. Items marked **Owner decides** need the
  owner's OK first.
- To look at screens without the app, render them with a throwaway widget test in a scratch
  copy of `client/` (ui-review §11).

## Gotchas

- Flutter 3.50: Material is imported from `package:material_ui/material_ui.dart`, not
  `package:flutter/material.dart`.
- Riverpod: never read `state` inside `ref.onDispose` or in listeners that can fire during
  dispose (asserts). `ReorderableListView` uses `onReorderItem` (`onReorder` is deprecated).
- The Ubuntu `libdrogon-dev` package is unusable from CMake without extra -dev packages;
  default is `TEMPO_USE_SYSTEM_DROGON=OFF` (FetchContent).
- Development is on WSL2. The Windows Flutter build must run on Windows itself.
- Times are integers (milliseconds), never floating point.
- `window_manager` (scoreboard full screen) calls native code directly: go through
  `fullScreenProvider` and override it in tests.
