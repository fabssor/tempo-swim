import 'dart:convert';

import 'package:fixnum/fixnum.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo_client/src/features/competition/competition_provider.dart';
import 'package:tempo_client/src/features/results/times_tab.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/heat.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/participant.pb.dart';
import 'package:tempo_client/src/widgets/app_shell.dart';

import 'results_ui_test.dart' show FakeServer, competition, competitionId, disciplineId, fields, pump, swimmer;

/// Loads the fonts of pubspec.yaml: the test font is far wider than the app's
/// and would wrap lines that fit.
Future<void> loadAppFonts() async {
  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final font in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(font['family'] as String);
    for (final asset in (font['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(asset['asset'] as String));
    }
    await loader.load();
  }
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  for (final locale in const [Locale('en'), Locale('de')]) {
    // Desktop density, as in the app; the default is that of a phone.
    testWidgets(
      'a heat of 10 lanes fits on a laptop screen ($locale)',
      variant: TargetPlatformVariant.only(TargetPlatform.linux),
      (tester) => fitsOnALaptop(tester, locale),
    );
  }
}

Future<void> fitsOnALaptop(WidgetTester tester, Locale locale) async {
  final disciplines = [
    for (var i = 0; i < 10; i++)
      Discipline(
        id: Int64(10 + i),
        competitionId: competitionId,
        distanceM: 50 * (i + 1),
        stroke: Stroke.STROKE_FREESTYLE,
        laneCount: 10,
      ),
  ];
  final server = FakeServer()
    ..disciplines = disciplines
    ..swimmers = [for (var i = 1; i <= 10; i++) swimmer(i, 'Swimmer$i')]
    ..seeded = DisciplineHeats(
      disciplineId: disciplineId,
      competitionId: competitionId,
      revision: Int64(1),
      heats: [
        Heat(
          number: 1,
          gender: Gender.GENDER_FEMALE,
          lanes: [for (var i = 1; i <= 10; i++) LaneAssignment(lane: i, participantId: Int64(i))],
        ),
      ],
    );
  final page = TimesTab(
    competitionId: competitionId,
    setup: CompetitionSetup(competition: competition, disciplines: disciplines),
  );
  // 1366 x 768 without the taskbar and the window's title bar.
  await pump(
    tester,
    AppShell(head: const SidebarHead(title: 'Summer meet', details: ['1 June 2026']), entries: const [], body: page),
    server,
    const Size(1366, 690),
    locale,
  );

  expect(fields, findsNWidgets(10));
  // An error makes its row taller.
  await tester.enterText(fields.at(0), '99');
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
  expect(tester.getBottomLeft(fields.at(9)).dy, lessThanOrEqualTo(690));
  final card = tester.state<ScrollableState>(find.ancestor(of: fields.first, matching: find.byType(Scrollable)).first);
  expect(card.position.maxScrollExtent, 0);
}
