import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:protobuf/protobuf.dart';
import 'package:tempo_client/src/api/api_client.dart';
import 'package:tempo_client/src/connection/server_connection.dart';
import 'package:tempo_client/src/features/competition/age_groups_tab.dart';
import 'package:tempo_client/src/features/competition/competition_page.dart';
import 'package:tempo_client/src/features/competition/disciplines_tab.dart';
import 'package:tempo_client/src/features/heats/heats_tab.dart';
import 'package:tempo_client/src/features/participants/participants_tab.dart';
import 'package:tempo_client/src/features/participants/registration_tab.dart';
import 'package:tempo_client/src/features/results/result_field.dart';
import 'package:tempo_client/src/features/results/results_tab.dart';
import 'package:tempo_client/src/features/results/times_tab.dart';
import 'package:tempo_client/src/generated/tempo/v1/api.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/events.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/participant.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/result.pb.dart';
import 'package:tempo_client/src/theme/app_theme.dart';

import 'l10n.dart';
import 'support.dart';

// What live data rebuilds. The competition page keeps every section, but only
// the one shown follows it: the others catch up when they are shown again.
// Time entry rebuilds only what shows the new result.

Participant swimmer(int id, String first) => participant(id, first, 'Berg')..disciplineIds.add(discipline(10, 0).id);

/// Competition 1 with discipline 10; Anna (1) swims in lane 1 of its heat.
class Server {
  var participants = [swimmer(1, 'Anna')];
  var disciplineHeats = heats(10, 5, swimmers: [1]);
  var results = <Result>[];

  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path.replaceFirst('/api/v1/', '');
    http.Response ok(GeneratedMessage message) => http.Response(jsonEncode(message.toProto3Json()), 200);
    return switch (path) {
      'competitions/1' => ok(CompetitionDetails(competition: competition(1, started: true), disciplines: [discipline(10, 0)])),
      'competitions/1/clubs' => ok(ClubList()),
      'competitions/1/participants' => ok(ParticipantList(participants: participants)),
      'competitions/1/heats' => ok(HeatsList(disciplines: [disciplineHeats])),
      'competitions/1/results' => ok(ResultList(results: results)),
      _ => http.Response(jsonEncode({'code': 'not_found', 'message': ApiClient.unknownEndpointMessage}), 404),
    };
  }
}

Future<FakeEventStream> pumpPage(WidgetTester tester, [Server? server]) async {
  tester.view.physicalSize = const Size(1400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final events = FakeEventStream();
  await tester.pumpWidget(ProviderScope(
    overrides: [
      clientNameProvider.overrideWithValue('test'),
      apiProvider.overrideWithValue(
          ApiClient(Uri.parse('http://fake'), clientName: 'test', httpClient: MockClient((server ?? Server()).handle))),
      eventStreamProvider.overrideWithValue(events),
    ],
    child: MaterialApp(
      localizationsDelegates: localizationsDelegates,
      theme: AppTheme.light(),
      home: CompetitionPage(competitionId: ours),
    ),
  ));
  await tester.pumpAndSettle();
  return events;
}

/// Records the types of the widgets rebuilt while [body] runs.
Future<Set<Type>> rebuiltDuring(Future<void> Function() body) async {
  final rebuilt = <Type>{};
  debugOnRebuildDirtyWidget = (element, _) => rebuilt.add(element.widget.runtimeType);
  try {
    await body();
  } finally {
    debugOnRebuildDirtyWidget = null;
  }
  return rebuilt;
}

const sections = [
  DisciplinesTab,
  ParticipantsTab,
  RegistrationTab,
  AgeGroupsTab,
  HeatsTab,
  TimesTab,
  ResultsTab,
];

void main() {
  testWidgets('hidden sections wait with live data until they are shown', (tester) async {
    final events = await pumpPage(tester);
    expect(find.text('Disciplines'), findsWidgets);

    var rebuilt = await rebuiltDuring(() async {
      events.send(at(200, Event(resultChanged: ResultChanged(result: result(10, 1, 200, timeMs: 62340)))));
      await tester.pump();
    });
    expect(rebuilt.intersection(sections.toSet()), isEmpty);

    // Shown, the times section catches up; the others are left alone.
    rebuilt = await rebuiltDuring(() async {
      await tester.tap(find.text('Times').first);
      await tester.pumpAndSettle();
    });
    expect(rebuilt.intersection(sections.toSet()).difference({TimesTab}), isEmpty);
    expect(find.widgetWithText(TextField, '1:02.34'), findsOneWidget);

    // Shown, it follows live data right away, without rebuilding the page.
    rebuilt = await rebuiltDuring(() async {
      events.send(at(201, Event(resultChanged: ResultChanged(result: result(10, 1, 201, timeMs: 61000)))));
      await tester.pump();
    });
    expect(find.widgetWithText(TextField, '1:01.00'), findsOneWidget);
    expect(rebuilt, contains(ResultField));
    expect(rebuilt, isNot(contains(TimesTab)));
  });

  testWidgets('a resync while hidden reloads what a section shows', (tester) async {
    final server = Server();
    final events = await pumpPage(tester, server);

    // Disciplines is shown: nothing shows heats and results. Meanwhile the
    // server moves on, and the client is told to reload.
    server
      ..participants = [swimmer(1, 'Anna'), swimmer(2, 'Bea')]
      ..disciplineHeats = heats(10, 7, swimmers: [1, 2])
      ..results = [result(10, 1, 8, timeMs: 62340)];
    events.send(at(10, Event(resyncRequired: ResyncRequired())));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Times').first);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, '1:02.34'), findsOneWidget);
    expect(find.textContaining('Bea'), findsWidgets);
  });
}
