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
import 'package:tempo_client/src/features/competition/discipline_dialog.dart';
import 'package:tempo_client/src/features/participants/clubs_dialog.dart';
import 'package:tempo_client/src/features/participants/import_dialog.dart';
import 'package:tempo_client/src/features/participants/participants_provider.dart';
import 'package:tempo_client/src/generated/tempo/v1/api.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/events.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/participant.pb.dart';
import 'package:tempo_client/src/theme/app_theme.dart';

import 'l10n.dart';
import 'support.dart' show FakeEventStream, at;

// The dialogs of the competition setup: disciplines, clubs, importing
// participants from another competition.

final target = Int64(1);
final source = Int64(2);

Participant person(int id, Int64 competitionId, String first, String last, int birthYear, {int club = 0}) =>
    Participant(
        id: Int64(id),
        competitionId: competitionId,
        firstName: first,
        lastName: last,
        birthYear: birthYear,
        gender: Gender.GENDER_FEMALE,
        clubId: Int64(club),
        revision: Int64(1));

/// Answers the requests of the dialogs; records the writes.
class SetupServer {
  final competitions = [
    Competition(id: target, name: 'Spring meet', date: '2027-03-14', revision: Int64(1)),
    Competition(id: source, name: 'Last year', revision: Int64(1)),
  ];
  final clubs = <Int64, List<Club>>{
    target: [
      Club(id: Int64(1), competitionId: target, name: 'Sharks', revision: Int64(1)),
      Club(id: Int64(2), competitionId: target, name: 'Unused', revision: Int64(1)),
    ],
    source: [Club(id: Int64(3), competitionId: source, name: 'Dolphins', revision: Int64(1))],
  };
  final participants = <Int64, List<Participant>>{
    target: [person(1, target, 'Anna', 'Adler', 2015, club: 1)],
    source: [
      person(11, source, 'Anna', 'Adler', 2015, club: 3), // already in the target
      person(12, source, 'Ben', 'Berg', 2014, club: 3),
      person(13, source, 'Carla', 'Corn', 2013),
    ],
  };
  final writes = <String>[];
  var revision = 100;

  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path.replaceFirst('/api/v1/', '');
    final segments = path.split('/');
    http.Response ok(GeneratedMessage m, [int status = 200]) => http.Response(jsonEncode(m.toProto3Json()), status);
    Map<String, dynamic> body() => jsonDecode(request.body) as Map<String, dynamic>;

    if (request.method != 'GET') writes.add('${request.method} $path ${request.body}'.trim());
    switch ((request.method, segments)) {
      case ('GET', ['competitions']):
        return ok(CompetitionList(competitions: competitions));
      case ('GET', ['competitions', final id, 'clubs']):
        return ok(ClubList(clubs: clubs[Int64.parseInt(id)]));
      case ('GET', ['competitions', final id, 'participants']):
        return ok(ParticipantList(participants: participants[Int64.parseInt(id)]));
      case ('POST', ['competitions', '1', 'clubs']):
        return ok(Club(id: Int64(++revision), competitionId: target, name: body()['name'], revision: Int64(revision)), 201);
      case ('PUT', ['clubs', final id]):
        return ok(Club(id: Int64.parseInt(id), competitionId: target, name: body()['name'], revision: Int64(++revision)));
      case ('DELETE', ['clubs', _]):
        return http.Response('', 204);
      case ('POST', ['competitions', '1', 'participant-import']):
        final ids = (body()['participantIds'] as List).map((id) => Int64.parseInt(id as String)).toSet();
        final copied = [
          for (final p in participants[source]!)
            if (ids.contains(p.id)) p.deepCopy()..competitionId = target..id = p.id + 100..clubId = Int64.ZERO,
        ];
        return ok(ImportParticipantsResponse(participants: copied, skipped: 0));
    }
    return http.Response(jsonEncode({'code': 'not_found', 'message': ApiClient.unknownEndpointMessage}), 404);
  }
}

/// Shows [dialog] over a page and collects what it returns.
/// With [keepRoster] the page watches the roster, like the participants page.
Future<(SetupServer, List<T?>)> open<T>(WidgetTester tester, Widget Function() dialog,
    {bool keepRoster = true, EventStream? events}) async {
  tester.view.physicalSize = const Size(1200, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final server = SetupServer();
  final results = <T?>[];
  await tester.pumpWidget(ProviderScope(
    overrides: [
      apiProvider.overrideWithValue(
          ApiClient(Uri.parse('http://fake'), clientName: 'test', httpClient: MockClient(server.handle))),
      eventStreamProvider.overrideWithValue(events ?? EventStream(Uri.parse('http://fake/events'))),
    ],
    child: MaterialApp(
      localizationsDelegates: localizationsDelegates,
      theme: AppTheme.light(),
      home: Scaffold(
        body: Consumer(
          builder: (context, ref, _) {
            if (keepRoster) ref.watch(rosterProvider(target));
            return TextButton(
              onPressed: () async => results.add(await showDialog<T>(context: context, builder: (_) => dialog())),
              child: const Text('Open'),
            );
          },
        ),
      ),
    ),
  ));
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
  return (server, results);
}

VoidCallback? onPressed<T extends ButtonStyleButton>(WidgetTester tester, String label) =>
    tester.widget<T>(find.widgetWithText(T, label)).onPressed;

Future<void> choose(WidgetTester tester, String current, String option) async {
  await tester.tap(find.text(current));
  await tester.pumpAndSettle();
  await tester.tap(find.text(option).last);
  await tester.pumpAndSettle();
}

void main() {
  group('discipline dialog', () {
    final lanes = find.widgetWithText(TextFormField, 'Number of lanes');

    testWidgets('catches duplicates and impossible lane counts before saving', (tester) async {
      final freestyle = Discipline(id: Int64(10), distanceM: 50, stroke: Stroke.STROKE_FREESTYLE, laneCount: 6);
      final (_, results) = await open<DisciplineInput>(
          tester, () => DisciplineDialog(initialLaneCount: 8, existing: [freestyle]));

      expect(find.text('50 m Freestyle already exists in this competition.'), findsOneWidget);
      expect(onPressed<FilledButton>(tester, 'Add'), isNull);

      await choose(tester, 'Freestyle', 'Backstroke');
      expect(find.textContaining('already exists'), findsNothing);
      expect(tester.widget<TextFormField>(lanes).controller!.text, '8');

      // Said while typing; Add stays disabled (requirements §5.12).
      for (final invalid in ['0', '21']) {
        await tester.enterText(lanes, invalid);
        await tester.pumpAndSettle();
        expect(find.text('Enter a number from 1 to 20'), findsOneWidget);
        expect(onPressed<FilledButton>(tester, 'Add'), isNull);
      }
      expect(results, isEmpty);

      await tester.enterText(lanes, '10');
      await tester.pump();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      final input = results.single!;
      expect((input.distanceM, input.stroke, input.laneCount), (50, Stroke.STROKE_BACKSTROKE, 10));
    });

    testWidgets('editing a discipline offers distance, stroke and lanes', (tester) async {
      final breast = Discipline(id: Int64(10), distanceM: 100, stroke: Stroke.STROKE_BREASTSTROKE, laneCount: 6);
      final (_, results) =
          await open<DisciplineInput>(tester, () => DisciplineDialog(initial: breast, existing: [breast]));

      expect(find.text('Edit discipline'), findsOneWidget);
      expect(tester.widget<DropdownButton<int>>(find.byType(DropdownButton<int>)).onChanged, isNotNull);
      expect(tester.widget<DropdownButton<Stroke>>(find.byType(DropdownButton<Stroke>)).onChanged, isNotNull);
      expect(find.textContaining('already exists'), findsNothing); // not a duplicate of itself

      await tester.enterText(lanes, '8');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final input = results.single!;
      expect((input.distanceM, input.stroke, input.laneCount), (100, Stroke.STROKE_BREASTSTROKE, 8));
    });

    testWidgets('cancel returns nothing', (tester) async {
      final (_, results) = await open<DisciplineInput>(tester, () => const DisciplineDialog());
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(results, [null]);
    });
  });

  group('clubs dialog', () {
    testWidgets('lists clubs with their swimmers; only unused clubs can be deleted', (tester) async {
      final (server, _) = await open<void>(tester, () => ClubsDialog(competitionId: target));

      expect(find.text('Sharks'), findsOneWidget);
      expect(find.text('1 swimmer'), findsOneWidget);
      expect(find.text('0 swimmers'), findsOneWidget);
      expect(find.byTooltip('Clubs with swimmers cannot be deleted'), findsOneWidget);
      expect(tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.delete_outline).first).onPressed, isNull);

      await tester.tap(find.byTooltip('Delete Unused'));
      await tester.pumpAndSettle();
      expect(find.text('"Unused" will be deleted.'), findsOneWidget);
      await tester.tap(find.text('Delete club'));
      await tester.pumpAndSettle();
      expect(server.writes, ['DELETE clubs/2']);
      expect(find.text('Unused'), findsNothing);
    });

    testWidgets('adds new clubs, but no second one with the same name', (tester) async {
      final (server, _) = await open<void>(tester, () => ClubsDialog(competitionId: target));
      final name = find.widgetWithText(TextField, 'New club');

      await tester.enterText(name, ' sharks ');
      await tester.pump();
      expect(find.text('This club already exists'), findsOneWidget);
      expect(onPressed<FilledButton>(tester, 'Add'), isNull);

      await tester.enterText(name, 'Dolphins');
      await tester.pump();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(server.writes.single, startsWith('POST competitions/1/clubs'));
      expect(find.text('Dolphins'), findsOneWidget);
      expect(tester.widget<TextField>(name).controller!.text, isEmpty);
    });

    testWidgets('renames a club unless the name is taken', (tester) async {
      final (server, _) = await open<void>(tester, () => ClubsDialog(competitionId: target));
      await tester.tap(find.byTooltip('Rename Unused'));
      await tester.pumpAndSettle();
      final field = find.descendant(of: find.byType(AlertDialog).last, matching: find.byType(TextField));

      await tester.enterText(field, 'SHARKS');
      await tester.pump();
      expect(find.text('This club already exists'), findsOneWidget);
      expect(onPressed<FilledButton>(tester, 'Rename'), isNull);

      await tester.enterText(field, 'Orcas');
      await tester.pump();
      await tester.tap(find.text('Rename'));
      await tester.pumpAndSettle();
      expect(server.writes.single, 'PUT clubs/2 {"name":"Orcas"}');
      expect(find.text('Orcas'), findsOneWidget);
    });
  });

  group('import dialog', () {
    CheckboxListTile tile(WidgetTester tester, String title) =>
        tester.widget<CheckboxListTile>(find.widgetWithText(CheckboxListTile, title));

    Future<void> chooseSource(WidgetTester tester) async {
      await tester.tap(find.byType(DropdownButtonFormField<Int64>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Last year').last);
      await tester.pumpAndSettle();
    }

    testWidgets('swimmers already in the competition cannot be chosen', (tester) async {
      final (server, results) = await open<({int added, int skipped})>(
          tester, () => ImportDialog(competitionId: target));
      expect(find.text('Choose the competition to copy from.'), findsOneWidget);
      expect(onPressed<FilledButton>(tester, 'Import 0 participants'), isNull);

      // Only other competitions are offered.
      await tester.tap(find.byType(DropdownButtonFormField<Int64>));
      await tester.pumpAndSettle();
      expect(find.textContaining('Spring meet'), findsNothing);
      await tester.tap(find.text('Last year').last);
      await tester.pumpAndSettle();

      expect(find.text('Select all (2)'), findsOneWidget);
      expect(find.text('1 already in this competition'), findsOneWidget);
      expect(tile(tester, 'Adler, Anna').value, isFalse);
      expect(tile(tester, 'Adler, Anna').onChanged, isNull);
      expect(find.text('2015, Female, Dolphins\u2002already in this competition'), findsOneWidget);
      expect(tile(tester, 'Berg, Ben').value, isTrue);

      await tester.tap(find.text('Berg, Ben'));
      await tester.pump();
      expect(tile(tester, 'Select all (2)').value, isNull, reason: 'some selected');
      await tester.tap(find.text('Import 1 participant'));
      await tester.pumpAndSettle();

      expect(server.writes.single, 'POST competitions/1/participant-import {"sourceCompetitionId":"2","participantIds":["13"]}');
      expect(results.single, (added: 1, skipped: 0));
    });

    testWidgets('imports without the page behind keeping the roster', (tester) async {
      final (_, results) = await open<({int added, int skipped})>(
          tester, () => ImportDialog(competitionId: target),
          keepRoster: false);
      await chooseSource(tester);
      await tester.tap(find.text('Import 2 participants'));
      await tester.pumpAndSettle();
      expect(results.single, (added: 2, skipped: 0));
    });

    testWidgets('swimmers added elsewhere meanwhile are marked as already there', (tester) async {
      final events = FakeEventStream();
      await open<void>(tester, () => ImportDialog(competitionId: target), events: events);
      await chooseSource(tester);
      expect(tile(tester, 'Berg, Ben').value, isTrue);

      events.send(at(200, Event(participantChanged: ParticipantChanged(
          participant: person(2, target, 'Ben', 'Berg', 2014)..revision = Int64(200)))));
      await tester.pumpAndSettle();
      expect(tile(tester, 'Berg, Ben').onChanged, isNull);
      expect(find.text('Import 1 participant'), findsOneWidget);
    });

    testWidgets('select all toggles every selectable swimmer', (tester) async {
      await open<({int added, int skipped})>(tester, () => ImportDialog(competitionId: target));
      await tester.tap(find.byType(DropdownButtonFormField<Int64>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Last year').last);
      await tester.pumpAndSettle();

      expect(tile(tester, 'Select all (2)').value, isTrue);
      await tester.tap(find.text('Select all (2)'));
      await tester.pump();
      expect(tile(tester, 'Select all (2)').value, isFalse);
      expect(tile(tester, 'Berg, Ben').value, isFalse);
      expect(onPressed<FilledButton>(tester, 'Import 0 participants'), isNull);

      await tester.tap(find.text('Select all (2)'));
      await tester.pump();
      expect(find.text('Import 2 participants'), findsOneWidget);
    });
  });
}
