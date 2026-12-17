import 'dart:convert';

import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo_client/src/api/api_client.dart';
import 'package:tempo_client/src/api/event_stream.dart';
import 'package:tempo_client/src/connection/server_connection.dart';
import 'package:tempo_client/src/features/competition/competition_provider.dart';
import 'package:tempo_client/src/features/heats/heats_tab.dart';
import 'package:tempo_client/src/generated/tempo/v1/api.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/heat.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/participant.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/result.pb.dart';
import 'package:tempo_client/src/theme/app_theme.dart';

import 'l10n.dart';

final competitionId = Int64(1);
final disciplineId = Int64(10);
final competition = Competition(id: competitionId, date: '2026-06-01', ageGroups: [AgeGroup(maxAge: 9), AgeGroup(minAge: 10)]);
final discipline = Discipline(
    id: disciplineId, competitionId: competitionId, distanceM: 50, stroke: Stroke.STROKE_FREESTYLE, laneCount: 3);

Participant swimmer(int id, String first, int birthYear, Gender gender) => Participant(
    id: Int64(id),
    competitionId: competitionId,
    firstName: first,
    lastName: 'Test',
    birthYear: birthYear,
    gender: gender,
    disciplineIds: [disciplineId]);

// Anna and Berta: female 8 (age group ≤ 9); Carl: male 12 (10+).
final participants = [
  swimmer(1, 'Anna', 2018, Gender.GENDER_FEMALE),
  swimmer(2, 'Berta', 2018, Gender.GENDER_FEMALE),
  swimmer(3, 'Carl', 2014, Gender.GENDER_MALE),
];

/// Seeding result: Anna and Berta in heat 1, Carl in heat 2.
DisciplineHeats seeded(int revision) => DisciplineHeats(
      disciplineId: disciplineId,
      competitionId: competitionId,
      revision: Int64(revision),
      heats: [
        Heat(number: 1, ageGroupIndex: 0, gender: Gender.GENDER_FEMALE, lanes: [
          LaneAssignment(lane: 1, participantId: Int64(1)),
          LaneAssignment(lane: 2, participantId: Int64(2)),
        ]),
        Heat(number: 2, ageGroupIndex: 1, gender: Gender.GENDER_MALE, lanes: [
          LaneAssignment(lane: 2, participantId: Int64(3)),
        ]),
      ],
    );

/// A fake server: answers the requests of the heats tab and records writes.
class FakeServer {
  DisciplineHeats heats = DisciplineHeats(disciplineId: disciplineId, competitionId: competitionId);
  final results = <Result>[];
  final writes = <String>[];
  var revision = 100;

  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path;
    String json(Object message) => jsonEncode((message as dynamic).toProto3Json());
    if (request.method == 'GET' && path.endsWith('/heats')) {
      return http.Response(json(HeatsList(disciplines: [heats])), 200);
    }
    if (path.endsWith('/results')) return http.Response(json(ResultList(results: results)), 200);
    if (path.endsWith('/clubs')) return http.Response(json(ClubList()), 200);
    if (path.endsWith('/participants')) return http.Response(json(ParticipantList(participants: participants)), 200);
    if (path.endsWith('/heats/seed')) {
      writes.add('seed');
      heats = seeded(++revision);
      return http.Response(json(heats), 200);
    }
    if (request.method == 'PUT' && path.endsWith('/heats')) {
      final body = SetHeatsRequest()..mergeFromProto3Json(jsonDecode(request.body));
      writes.add('set ${body.heats.map((h) => h.lanes.map((e) => '${e.lane}:${e.participantId}').join(',')).join(' | ')}');
      heats = DisciplineHeats(
          disciplineId: disciplineId, competitionId: competitionId, revision: Int64(++revision), heats: body.heats);
      return http.Response(json(heats), 200);
    }
    return http.Response('{"code":"not_found","message":"unknown endpoint"}', 404);
  }
}

Future<FakeServer> pumpTab(WidgetTester tester, {FakeServer? server, bool started = false}) async {
  tester.view.physicalSize = const Size(1400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  server ??= FakeServer();
  final api = ApiClient(Uri.parse('http://fake'), clientName: 'test', httpClient: MockClient(server.handle));
  await tester.pumpWidget(ProviderScope(
    overrides: [
      apiProvider.overrideWithValue(api),
      eventStreamProvider.overrideWithValue(EventStream(Uri.parse('http://fake/events'))),
    ],
    child: MaterialApp(
      localizationsDelegates: localizationsDelegates,
      theme: AppTheme.light(),
      home: Scaffold(
        body: HeatsTab(
          competitionId: competitionId,
          setup: CompetitionSetup(competition: competition.deepCopy()..started = started, disciplines: [discipline]),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
  return server;
}

/// The lane row "Lane [lane]: ..." of heat [heat] (1-based).
Finder lane(int heat, int lane) => find
    .descendant(
      of: find.ancestor(of: find.text('Heat $heat'), matching: find.byType(Card)),
      matching: find.bySemanticsLabel(RegExp('^Lane $lane:')),
    )
    .first;

void main() {
  testWidgets('seeding, then moving swimmers by tapping', (tester) async {
    final server = await pumpTab(tester);

    // Not seeded yet: every swimmer is unassigned.
    expect(find.text('3 swimmers are registered. Seed the heats to assign lanes.'), findsOneWidget);
    expect(find.text('Not in a heat (3)'), findsOneWidget);

    await tester.tap(find.text('Seed heats'));
    await tester.pumpAndSettle();
    expect(server.writes, ['seed']);
    expect(find.text('Heat 1'), findsOneWidget);
    expect(find.text('Heat 2'), findsOneWidget);
    expect(find.text('Female ≤ 9'), findsOneWidget);
    expect(find.text('Not in a heat (0)'), findsOneWidget);

    // Tap Anna (lane 1), then the free lane 3 of her heat.
    await tester.tap(lane(1, 1));
    await tester.pump();
    expect(find.textContaining('Anna Test selected'), findsOneWidget);
    await tester.tap(lane(1, 3));
    await tester.pumpAndSettle();
    expect(server.writes.last, 'set 2:2,3:1 | 2:3');

    // Anna onto Berta's lane: they swap.
    await tester.tap(lane(1, 3));
    await tester.pump();
    await tester.tap(lane(1, 2));
    await tester.pumpAndSettle();
    expect(server.writes.last, 'set 2:1,3:2 | 2:3');

    // A heat of another category is no target: tapping Carl selects him instead.
    final writes = server.writes.length;
    await tester.tap(lane(1, 2));
    await tester.pump();
    await tester.tap(lane(2, 2));
    await tester.pump();
    expect(server.writes.length, writes);
    expect(find.textContaining('Carl Test selected'), findsOneWidget);

    // Removing a swimmer puts them back to the unassigned list.
    await tester.tap(find.descendant(of: lane(2, 2), matching: find.byTooltip('Remove from heat')));
    await tester.pumpAndSettle();
    expect(server.writes.last, 'set 2:1,3:2 | ');
    expect(find.text('Not in a heat (1)'), findsOneWidget);
  });

  testWidgets('the discipline is only checked while swimmers are in its heats', (tester) async {
    final server = await pumpTab(tester);
    ChoiceChip chip() => tester.widget<ChoiceChip>(find.byType(ChoiceChip));

    // Selected, but not seeded: no checkmark of any kind.
    expect(chip().selected, isTrue);
    expect(chip().showCheckmark, isFalse);
    expect(chip().avatar, isNull);

    await tester.tap(find.text('Seed heats'));
    await tester.pumpAndSettle();
    expect(chip().avatar, isNotNull);

    await tester.tap(find.text('Clear heats'));
    await tester.pumpAndSettle();
    expect(find.text('This discipline'), findsOneWidget);
    expect(find.text('All disciplines'), findsOneWidget);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();

    // Heats without swimmers do not count.
    while (find.byTooltip('Remove from heat').evaluate().isNotEmpty) {
      await tester.tap(find.byTooltip('Remove from heat').first);
      await tester.pumpAndSettle();
    }
    expect(server.heats.heats, hasLength(2));
    expect(chip().avatar, isNull);
  });

  testWidgets('while the competition runs, the heats are fixed', (tester) async {
    final server = await pumpTab(tester, server: FakeServer()..heats = seeded(1), started: true);
    expect(find.text('Locked while the competition runs.'), findsOneWidget);
    // The actions stay in place, disabled.
    for (final label in ['Reseed', 'Add heat', 'Clear heats']) {
      final button = find.ancestor(of: find.text(label), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton));
      expect(tester.widget<ButtonStyleButton>(button.first).onPressed, isNull, reason: label);
    }
    expect(find.byTooltip('Remove from heat'), findsNothing);
    expect(find.byType(Draggable<Int64>), findsNothing);
    await tester.tap(lane(1, 1));
    await tester.pumpAndSettle();
    expect(find.textContaining('selected'), findsNothing);
    expect(server.writes, isEmpty);
  });

  testWidgets('in setup, a swimmer with a time keeps a lane', (tester) async {
    final server = FakeServer()
      ..heats = seeded(1)
      ..results.add(Result(competitionId: competitionId, disciplineId: disciplineId, participantId: Int64(1)));
    await pumpTab(tester, server: server);
    // Anna (with a time) cannot be taken out; Berta can.
    expect(find.byTooltip('Remove from heat'), findsNWidgets(2));
    await tester.tap(find.text('Clear heats'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('This discipline'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Swimmers with a time stay registered'), findsOneWidget);
    expect(server.writes, isEmpty);
    // Moving her is fine.
    await tester.tap(lane(1, 1));
    await tester.pumpAndSettle();
    await tester.tap(lane(1, 3));
    await tester.pumpAndSettle();
    expect(server.writes, ['set 2:2,3:1 | 2:3']);
  });
}
