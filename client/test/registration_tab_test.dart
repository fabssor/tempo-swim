import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo_client/src/api/api_client.dart';
import 'package:tempo_client/src/api/event_stream.dart';
import 'package:tempo_client/src/connection/server_connection.dart';
import 'package:tempo_client/src/features/competition/competition_provider.dart';
import 'package:tempo_client/src/features/participants/registration_tab.dart';
import 'package:tempo_client/src/generated/tempo/v1/result.pb.dart';
import 'package:tempo_client/src/theme/app_theme.dart';

import 'l10n.dart';
import 'participants_tab_test.dart' as roster show RosterServer, setup, competitionId;

Future<roster.RosterServer> pumpTab(WidgetTester tester, {bool started = false, List<Result> results = const []}) async {
  tester.view.physicalSize = const Size(1400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final server = roster.RosterServer()..results.addAll(results);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      apiProvider.overrideWithValue(
          ApiClient(Uri.parse('http://fake'), clientName: 'test', httpClient: MockClient(server.handle))),
      eventStreamProvider.overrideWithValue(EventStream(Uri.parse('http://fake/events'))),
    ],
    child: MaterialApp(
      localizationsDelegates: localizationsDelegates,
      theme: AppTheme.light(),
      home: Scaffold(
        body: RegistrationTab(
          competitionId: roster.competitionId,
          setup: CompetitionSetup(
              competition: roster.setup.competition.deepCopy()..started = started,
              disciplines: roster.setup.disciplines),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
  return server;
}

/// The checkbox whose label ends with [label].
Finder box(String label) =>
    find.byWidgetPredicate((w) => w is Checkbox && (w.semanticLabel?.endsWith(label) ?? false));

void main() {
  testWidgets('a checkbox per swimmer and discipline, plus "All"', (tester) async {
    final server = await pumpTab(tester);
    expect(find.text('All'), findsOneWidget);
    // Three swimmers, two disciplines and "All" each.
    expect(find.byType(Checkbox), findsNWidgets(9));
    await tester.tap(box('Corn: 50 m Backstroke').first);
    await tester.pumpAndSettle();
    expect(server.writes.single, startsWith('PUT participants/3/disciplines'));
    expect(server.participants.last.disciplineIds, [Int64(11)]);
  });

  testWidgets('a discipline with a time stays registered', (tester) async {
    await pumpTab(tester, results: [
      Result(competitionId: roster.competitionId, disciplineId: Int64(10), participantId: Int64(1)),
    ]);
    // Anna's freestyle is a check with a lock, not a checkbox.
    expect(find.byType(Checkbox), findsNWidgets(8));
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
  });

  testWidgets('while the competition runs, check marks only', (tester) async {
    final server = await pumpTab(tester, started: true);
    expect(find.text('Locked while the competition runs.'), findsOneWidget);
    expect(find.byType(Checkbox), findsNothing);
    expect(find.text('All'), findsNothing);
    // Anna's freestyle registration.
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(server.writes, isEmpty);
  });
}
