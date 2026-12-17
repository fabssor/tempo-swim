import 'dart:convert';

import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:protobuf/protobuf.dart';
import 'package:tempo_client/src/api/api_client.dart';
import 'package:tempo_client/src/api/event_stream.dart';
import 'package:tempo_client/src/connection/server_connection.dart';
import 'package:tempo_client/src/features/competition/competition_provider.dart';
import 'package:tempo_client/src/features/participants/participants_tab.dart';
import 'package:tempo_client/src/generated/tempo/v1/api.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/participant.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/result.pb.dart';
import 'package:tempo_client/src/theme/app_theme.dart';

import 'l10n.dart';

final competitionId = Int64(1);
final setup = CompetitionSetup(
  competition: Competition(
      id: competitionId, date: '2027-03-14', ageGroups: [AgeGroup(maxAge: 9), AgeGroup(minAge: 10, maxAge: 11)]),
  disciplines: [
    Discipline(id: Int64(10), competitionId: competitionId, distanceM: 50, stroke: Stroke.STROKE_FREESTYLE, laneCount: 6),
    Discipline(
        id: Int64(11), competitionId: competitionId, distanceM: 50, stroke: Stroke.STROKE_BACKSTROKE, laneCount: 6, position: 1),
  ],
);

/// Keeps the clubs and participants of competition 1; records the writes.
class RosterServer {
  RosterServer({bool empty = false}) {
    if (empty) return;
    clubs.add(Club(id: Int64(5), competitionId: competitionId, name: 'Sharks', revision: Int64(1)));
    participants.addAll([
      Participant(
          id: Int64(1),
          competitionId: competitionId,
          firstName: 'Anna',
          lastName: 'Adler',
          birthYear: 2018,
          gender: Gender.GENDER_FEMALE,
          clubId: Int64(5),
          disciplineIds: [Int64(10)],
          revision: Int64(1)),
      // Age 17: in no age group.
      Participant(
          id: Int64(2),
          competitionId: competitionId,
          firstName: 'Ben',
          lastName: 'Berg',
          birthYear: 2010,
          gender: Gender.GENDER_MALE,
          revision: Int64(1)),
      Participant(
          id: Int64(3),
          competitionId: competitionId,
          firstName: 'Carla',
          lastName: 'Corn',
          birthYear: 2016,
          gender: Gender.GENDER_FEMALE,
          revision: Int64(1)),
    ]);
  }

  final clubs = <Club>[];
  final participants = <Participant>[];
  final results = <Result>[];
  final writes = <String>[];
  var revision = 100;

  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path.replaceFirst('/api/v1/', '');
    http.Response ok(GeneratedMessage m, [int status = 200]) => http.Response(jsonEncode(m.toProto3Json()), status);
    if (request.method != 'GET') writes.add('${request.method} $path ${request.body}'.trim());

    Participant update(String id, void Function(Participant p) change) {
      final index = participants.indexWhere((p) => p.id == Int64.parseInt(id));
      final p = participants[index].deepCopy()..revision = Int64(++revision);
      change(p);
      return participants[index] = p;
    }

    switch ((request.method, path.split('/'))) {
      case ('GET', ['competitions', '1', 'clubs']):
        return ok(ClubList(clubs: clubs));
      case ('GET', ['competitions', '1', 'participants']):
        return ok(ParticipantList(participants: participants));
      case ('GET', ['competitions', '1', 'results']):
        return ok(ResultList(results: results));
      case ('POST', ['competitions', '1', 'clubs']):
        final body = CreateClubRequest()..mergeFromProto3Json(jsonDecode(request.body));
        final club = Club(id: Int64(++revision), competitionId: competitionId, name: body.name, revision: Int64(revision));
        clubs.add(club);
        return ok(club, 201);
      case ('PUT', ['participants', final id]):
        final body = UpdateParticipantRequest()..mergeFromProto3Json(jsonDecode(request.body));
        return ok(update(id, (p) => p
          ..firstName = body.firstName
          ..lastName = body.lastName
          ..birthYear = body.birthYear
          ..gender = body.gender
          ..clubId = body.clubId));
      case ('PUT', ['participants', final id, 'disciplines']):
        final body = SetRegistrationsRequest()..mergeFromProto3Json(jsonDecode(request.body));
        return ok(update(id, (p) => p.disciplineIds
          ..clear()
          ..addAll(body.disciplineIds)));
      case ('DELETE', ['participants', final id]):
        participants.removeWhere((p) => p.id == Int64.parseInt(id));
        return http.Response('', 204);
    }
    return http.Response(jsonEncode({'code': 'not_found', 'message': ApiClient.unknownEndpointMessage}), 404);
  }
}

Future<RosterServer> pumpTab(WidgetTester tester,
    {bool empty = false, bool started = false, List<Result> results = const []}) async {
  tester.view.physicalSize = const Size(1400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final server = RosterServer(empty: empty)..results.addAll(results);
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
        body: ParticipantsTab(
          competitionId: competitionId,
          setup: CompetitionSetup(
              competition: setup.competition.deepCopy()..started = started, disciplines: setup.disciplines),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
  return server;
}

/// Names of the participants listed, in order.
List<String> listed(WidgetTester tester) => [
      for (final text in tester.widgetList<Text>(find.byType(Text)))
        if (text.data case final name? when RegExp(r'^[A-Z][a-z]+, [A-Z][a-z]+$').hasMatch(name)) name,
    ];

/// Delete is in the edit dialog: opened with a click on the row.
Future<void> askToDelete(WidgetTester tester, String name) async {
  await tester.tap(find.text(name));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Delete swimmer…'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('lists every swimmer with category, club and registrations', (tester) async {
    await pumpTab(tester);
    expect(find.text('3 participants from 1 club'), findsOneWidget);
    expect(listed(tester), ['Adler, Anna', 'Berg, Ben', 'Corn, Carla']);
    expect(find.text('Female ≤ 9'), findsOneWidget);
    expect(find.text('Female 10–11'), findsOneWidget);
    expect(find.text('Male, no age group'), findsOneWidget);
    expect(find.text('Sharks'), findsOneWidget);
    // The number of disciplines each is registered for.
    expect(find.text('1'), findsOneWidget);
    expect(find.text('not registered'), findsNWidgets(2));
  });

  testWidgets('search matches names in both orders, birth year and club', (tester) async {
    await pumpTab(tester);
    final search = find.byType(TextField);
    for (final (query, expected) in [
      ('anna adler', ['Adler, Anna']),
      ('Adler, Anna', ['Adler, Anna']),
      ('sharks', ['Adler, Anna']),
      ('2010', ['Berg, Ben']),
      ('  CORN ', ['Corn, Carla']),
    ]) {
      await tester.enterText(search, query);
      await tester.pump();
      expect(listed(tester), expected, reason: query);
    }

    await tester.enterText(search, 'zander');
    await tester.pump();
    expect(listed(tester), isEmpty);
    expect(find.text('No participant matches "zander".'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    expect(listed(tester), hasLength(3));
  });

  testWidgets('editing saves the person, creates a new club and changes registrations', (tester) async {
    final server = await pumpTab(tester);
    await tester.tap(find.text('Adler, Anna'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Club (optional)'), 'Dolphins');
    await tester.tap(find.text('50 m Backstroke'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(server.writes, [
      'POST competitions/1/clubs {"name":"Dolphins"}',
      startsWith('PUT participants/1 {'),
      'PUT participants/1/disciplines {"disciplineIds":["10","11"]}',
    ]);
    expect(server.writes[1], contains('"clubId":"${server.clubs.last.id}"'));
    expect(find.text('Dolphins'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    // Without a change of registrations only the person is saved.
    server.writes.clear();
    await tester.tap(find.text('Corn, Carla'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'First name'), 'Carlotta');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(server.writes, [startsWith('PUT participants/3 {')]);
    expect(find.text('Corn, Carlotta'), findsOneWidget);
  });

  testWidgets('deleting asks first', (tester) async {
    final server = await pumpTab(tester);
    await askToDelete(tester, 'Adler, Anna');
    expect(find.text('Anna Adler will be removed from this competition together with one registration.'),
        findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(server.writes, isEmpty);

    await askToDelete(tester, 'Adler, Anna');
    await tester.tap(find.text('Delete participant'));
    await tester.pumpAndSettle();
    expect(server.writes, ['DELETE participants/1']);
    expect(listed(tester), ['Berg, Ben', 'Corn, Carla']);
  });

  testWidgets('an empty competition offers adding and importing', (tester) async {
    await pumpTab(tester, empty: true);
    expect(find.text('No participants yet'), findsOneWidget);
    expect(find.text('Add participant'), findsOneWidget);
    expect(find.text('Import…'), findsOneWidget);
  });

  testWidgets('an empty, running competition says why nothing can be added', (tester) async {
    await pumpTab(tester, empty: true, started: true);
    expect(find.text('Locked while the competition runs.'), findsWidgets);
    expect(find.text('Back to setup'), findsOneWidget);
    expect(find.text('Add participant'), findsNothing);
  });

  testWidgets('while the competition runs, nothing can be changed', (tester) async {
    final server = await pumpTab(tester, started: true);
    expect(find.text('Locked while the competition runs.'), findsOneWidget);
    expect(find.text('Back to setup'), findsOneWidget);
    for (final label in ['Add participant', 'Import…', 'Clubs']) {
      final button = find.ancestor(of: find.text(label), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton));
      expect(tester.widget<ButtonStyleButton>(button).onPressed, isNull, reason: label);
    }
    await tester.tap(find.text('Adler, Anna'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(server.writes, isEmpty);
  });

  testWidgets('in setup, a swimmer with a time stays', (tester) async {
    final server = await pumpTab(tester, results: [
      Result(competitionId: competitionId, disciplineId: Int64(10), participantId: Int64(1), timeMs: 30000),
    ]);
    await askToDelete(tester, 'Adler, Anna');
    expect(find.textContaining('Anna Adler has a time and cannot be deleted'), findsOneWidget);
    expect(server.writes, isEmpty);

    // Nor does she change category (Female ≤ 9 → Female 10–11).
    await tester.tap(find.text('Adler, Anna'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Birth year'), '2016');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Swimmers with a time stay registered'), findsOneWidget);
    expect(server.writes, isEmpty);
  });
}
