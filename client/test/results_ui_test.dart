import 'dart:convert';

import 'package:fixnum/fixnum.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo_client/src/api/api_client.dart';
import 'package:tempo_client/src/api/event_stream.dart';
import 'package:tempo_client/src/connection/server_connection.dart';
import 'package:tempo_client/src/features/competition/competition_provider.dart';
import 'package:tempo_client/src/features/competition/disciplines_tab.dart';
import 'package:tempo_client/src/features/results/full_screen.dart';
import 'package:tempo_client/src/features/results/results_tab.dart';
import 'package:tempo_client/src/features/results/scoreboard_page.dart';
import 'package:tempo_client/src/features/results/times_tab.dart';
import 'package:tempo_client/src/generated/tempo/v1/api.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/heat.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/participant.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/result.pb.dart';
import 'package:tempo_client/src/theme/app_theme.dart';

import 'l10n.dart';

final competitionId = Int64(1);
final disciplineId = Int64(10);
final competition = Competition(id: competitionId, name: 'Summer meet', date: '2026-06-01', started: true);
final _competition = competition;
final discipline = Discipline(
    id: disciplineId, competitionId: competitionId, distanceM: 50, stroke: Stroke.STROKE_FREESTYLE, laneCount: 3);
final setup = CompetitionSetup(competition: competition, disciplines: [discipline]);

Participant swimmer(int id, String first) => Participant(
    id: Int64(id),
    competitionId: competitionId,
    firstName: first,
    lastName: 'Test',
    birthYear: 2015,
    gender: Gender.GENDER_FEMALE,
    disciplineIds: [disciplineId]);

/// Anna (lane 1) and Berta (lane 2) swim in heat 1; Carla has no lane.
final participants = [swimmer(1, 'Anna'), swimmer(2, 'Berta'), swimmer(3, 'Carla')];
final heats = DisciplineHeats(disciplineId: disciplineId, competitionId: competitionId, revision: Int64(1), heats: [
  Heat(number: 1, gender: Gender.GENDER_FEMALE, lanes: [
    LaneAssignment(lane: 1, participantId: Int64(1)),
    LaneAssignment(lane: 2, participantId: Int64(2)),
  ]),
]);

/// A fake server that keeps results and records the writes.
class FakeServer {
  final results = <Int64, Result>{};
  final writes = <String>[];
  var revision = 100;
  var fail = false;
  var competition = _competition;
  var swimmers = participants;
  var seeded = heats;
  var disciplines = [discipline];

  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path;
    String json(Object message) => jsonEncode((message as dynamic).toProto3Json());
    if (request.method == 'GET') {
      if (path.endsWith('/heats')) return http.Response(json(HeatsList(disciplines: [seeded])), 200);
      if (path.endsWith('/clubs')) return http.Response(json(ClubList()), 200);
      if (path.endsWith('/participants')) {
        return http.Response(json(ParticipantList(participants: swimmers)), 200);
      }
      if (path.endsWith('/results')) return http.Response(json(ResultList(results: results.values)), 200);
      return http.Response(json(CompetitionDetails(competition: competition, disciplines: disciplines)), 200);
    }
    if (path.endsWith('/started')) {
      final body = SetStartedRequest()..mergeFromProto3Json(jsonDecode(request.body));
      writes.add('started ${body.started}');
      competition = competition.deepCopy()
        ..started = body.started
        ..wasStarted = competition.wasStarted || body.started
        ..revision = Int64(++revision);
      return http.Response(json(competition), 200);
    }
    final id = Int64.parseInt(request.url.pathSegments.last);
    if (fail) return http.Response('{"code":"invalid_argument","message":"rejected"}', 400);
    if (request.method == 'DELETE') {
      writes.add('clear $id');
      results.remove(id);
      return http.Response('', 204);
    }
    final body = SetResultRequest()..mergeFromProto3Json(jsonDecode(request.body));
    writes.add('set $id ${body.status.name.split('_').last} ${body.timeMs} ${body.dsqReason}'.trim());
    final result = results[id] = Result(
        competitionId: competitionId,
        disciplineId: Int64.parseInt(request.url.pathSegments[request.url.pathSegments.length - 3]),
        participantId: id,
        status: body.status,
        timeMs: body.timeMs,
        dsqReason: body.dsqReason,
        revision: Int64(++revision));
    return http.Response(json(result), 200);
  }
}

class FakeFullScreen implements FullScreen {
  @override
  var isOn = false;

  @override
  void set(bool on) => isOn = on;
}

final window = FakeFullScreen();

/// The time entry of the competition as the server has it now, like the competition page.
class _Live extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setup = ref.watch(competitionProvider(competitionId)).value;
    return setup == null ? const SizedBox() : TimesTab(competitionId: competitionId, setup: setup);
  }
}

Future<FakeServer> pump(WidgetTester tester, Widget page, [FakeServer? fake, Size size = const Size(1400, 1000), Locale? locale]) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final server = fake ?? FakeServer();
  final api = ApiClient(Uri.parse('http://fake'), clientName: 'test', httpClient: MockClient(server.handle));
  await tester.pumpWidget(ProviderScope(
    overrides: [
      fullScreenProvider.overrideWithValue(window),
      apiProvider.overrideWithValue(api),
      eventStreamProvider.overrideWithValue(EventStream(Uri.parse('http://fake/events'))),
    ],
    child: MaterialApp(
      localizationsDelegates: localizationsDelegates,
      supportedLocales: const [Locale('en'), Locale('de')],
      locale: locale,
      theme: AppTheme.light(),
      home: Scaffold(body: page),
    ),
  ));
  await tester.pumpAndSettle();
  return server;
}

Finder get fields => find.byType(TextField);
String text(WidgetTester tester, int field) => tester.widget<TextField>(fields.at(field)).controller!.text;
bool focused(WidgetTester tester, int field) => tester.widget<TextField>(fields.at(field)).focusNode!.hasFocus;

/// The keys behave differently on a phone, the default of tests.
final desktop = TargetPlatformVariant({TargetPlatform.linux, TargetPlatform.windows});

void main() {
  testWidgets('typing times: Enter saves and moves on', variant: desktop, (tester) async {
    final server = await pump(tester, TimesTab(competitionId: competitionId, setup: setup));
    expect(find.text('50 m Freestyle\u2002Heat 1 of 1'), findsOneWidget);
    expect(find.byTooltip('50 m Freestyle, Not in a heat'), findsOneWidget);
    expect(find.text('0 of 2 entered'), findsOneWidget);
    expect(fields, findsNWidgets(2));

    await tester.tap(fields.at(0));
    await tester.enterText(fields.at(0), '10245');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(server.writes, ['set 1 OK 62450']);
    expect(text(tester, 0), '1:02.45');
    expect(focused(tester, 1), isTrue);
    expect(find.text('1 of 2 entered'), findsOneWidget);

    // Invalid input is not sent and keeps the focus.
    await tester.enterText(fields.at(1), '99');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Not a time'), findsOneWidget);
    expect(focused(tester, 1), isTrue);
    expect(server.writes, hasLength(1));

    // Leaving the field saves too.
    await tester.enterText(fields.at(1), 'dns');
    await tester.tap(fields.at(0));
    await tester.pumpAndSettle();
    expect(server.writes.last, 'set 2 DNS 0');
    expect(text(tester, 1), 'DNS');

    // An emptied field clears the result.
    await tester.enterText(fields.at(0), '');
    await tester.tap(fields.at(1));
    await tester.pumpAndSettle();
    expect(server.writes.last, 'clear 1');
  });

  testWidgets('disqualifying with a reason; retyping DSQ keeps it', (tester) async {
    final server = await pump(tester, TimesTab(competitionId: competitionId, setup: setup));
    await tester.tap(find.byTooltip('Status of Anna Test'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Disqualify (DSQ)…'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Reason (optional)'), 'False start');
    await tester.tap(find.text('Disqualify'));
    await tester.pumpAndSettle();
    expect(server.writes, ['set 1 DSQ 0 False start']);
    expect(text(tester, 0), 'DSQ');
    expect(find.textContaining('False start'), findsOneWidget);

    await tester.enterText(fields.at(0), 'dsq');
    await tester.tap(fields.at(1));
    await tester.pumpAndSettle();
    expect(server.writes, hasLength(1));
  });

  testWidgets('a rejected time is taken back', (tester) async {
    final server = await pump(tester, TimesTab(competitionId: competitionId, setup: setup));
    server.fail = true;
    await tester.tap(fields.at(0));
    await tester.enterText(fields.at(0), '30.00');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not save the result'), findsOneWidget);
    expect(text(tester, 0), '');
  });

  testWidgets('one heat per page: Enter, buttons and keys move through them', variant: desktop, (tester) async {
    final butterfly = Discipline(
        id: Int64(11), competitionId: competitionId, distanceM: 50, stroke: Stroke.STROKE_BUTTERFLY, laneCount: 3);
    final server = FakeServer()
      ..disciplines = [discipline, butterfly]
      ..swimmers = [for (final p in participants) p.deepCopy()..disciplineIds.add(butterfly.id)];
    final both = CompetitionSetup(competition: competition, disciplines: server.disciplines);
    await pump(tester, TimesTab(competitionId: competitionId, setup: both), server);

    Future<void> enter(int field, String value) async {
      await tester.enterText(fields.at(field), value);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
    }

    await tester.tap(fields.at(0));
    await enter(0, '30.00');
    // After the last swimmer of the heat: the next page, first field.
    await enter(1, '31.00');
    expect(find.text('50 m Freestyle\u2002Not in a heat'), findsOneWidget);
    expect(focused(tester, 0), isTrue);
    await enter(0, '32.00');
    // After the discipline's last page: the next discipline.
    expect(find.text('50 m Butterfly\u2002Registered swimmers'), findsOneWidget);
    expect(fields, findsNWidgets(3));
    expect(focused(tester, 0), isTrue);

    // What was typed is saved when a button or key leaves the page.
    await tester.enterText(fields.at(0), '40.00');
    await tester.tap(find.text('Previous heat'));
    await tester.pumpAndSettle();
    expect(server.writes.last, 'set 1 OK 40000');
    expect(find.text('50 m Freestyle\u2002Not in a heat'), findsOneWidget);

    await tester.enterText(fields.at(0), '33.00');
    await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
    await tester.pumpAndSettle();
    expect(server.writes.last, 'set 3 OK 33000');
    expect(find.text('50 m Freestyle\u2002Heat 1 of 1'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await tester.pumpAndSettle();
    expect(find.text('50 m Freestyle\u2002Not in a heat'), findsOneWidget);

    // Any heat opens directly; invalid input keeps the page.
    await tester.enterText(fields.at(0), '99');
    await tester.tap(find.byTooltip('50 m Freestyle, Heat 1'));
    await tester.pumpAndSettle();
    expect(find.text('50 m Freestyle\u2002Not in a heat'), findsOneWidget);
    expect(find.text('Not a time'), findsOneWidget);
    await tester.enterText(fields.at(0), '33.00');
    await tester.tap(find.byTooltip('50 m Freestyle, Heat 1'));
    await tester.pumpAndSettle();
    expect(find.text('50 m Freestyle\u2002Heat 1 of 1'), findsOneWidget);
  });

  testWidgets('an unlikely time is saved only after a confirmation', variant: desktop, (tester) async {
    final server = FakeServer();
    for (final id in [2, 3]) {
      server.results[Int64(id)] = Result(
          competitionId: competitionId,
          disciplineId: disciplineId,
          participantId: Int64(id),
          status: ResultStatus.RESULT_STATUS_OK,
          timeMs: 31000,
          revision: Int64(id));
    }
    await pump(tester, TimesTab(competitionId: competitionId, setup: setup), server);

    await tester.tap(fields.at(0));
    await tester.enterText(fields.at(0), '31225');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Is 3:12.25 right?'), findsOneWidget);
    expect(server.writes, isEmpty);

    // Enter again takes "Correct it": back to the field, nothing saved.
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(server.writes, isEmpty);
    expect(focused(tester, 0), isTrue);
    expect(text(tester, 0), '31225');

    // Leaving the field asks too, once; so does leaving the page.
    await tester.tap(find.text('Next heat'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('Correct it'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('50 m Freestyle\u2002Heat 1 of 1'), findsOneWidget);

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save anyway'));
    await tester.pumpAndSettle();
    expect(server.writes, ['set 1 OK 192250']);
    expect(text(tester, 0), '3:12.25');
    expect(focused(tester, 1), isTrue);
  });

  testWidgets('times are entered once the competition is started; setup can always be reopened', (tester) async {
    final server = FakeServer()..competition = (competition.deepCopy()..started = false);
    await pump(tester, _Live(), server);
    expect(find.text('The competition has not started'), findsOneWidget);
    expect(fields, findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Start competition'));
    await tester.pumpAndSettle();
    expect(find.text('Start the competition?'), findsOneWidget);
    // Cancel has the focus: nothing is sent.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(server.writes, isEmpty);
    await tester.tap(find.widgetWithText(FilledButton, 'Start competition'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Start competition')));
    await tester.pumpAndSettle();
    expect(server.writes, ['started true']);
    expect(fields, findsNWidgets(2));

    // Back to setup also after the first time: the times are kept.
    expect(find.text('Back to setup'), findsOneWidget);
    await tester.tap(fields.at(0));
    await tester.enterText(fields.at(0), '30.00');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Back to setup'), findsOneWidget);
    await tester.tap(find.text('Back to setup'));
    await tester.pumpAndSettle();
    expect(find.text('Go back to setup?'), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Back to setup')));
    await tester.pumpAndSettle();
    expect(server.writes.last, 'started false');
    expect(find.text('The competition is paused for setup changes'), findsOneWidget);
    expect(find.text('The competition has not started'), findsNothing);
    await tester.tap(find.widgetWithText(FilledButton, 'Resume competition'));
    await tester.pumpAndSettle();
    expect(find.text('Resume the competition?'), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Resume competition')));
    await tester.pumpAndSettle();
    expect(server.writes.last, 'started true');
    expect(fields, findsNWidgets(2));
  });

  testWidgets('started without swimmers, the way back to setup is offered', (tester) async {
    final server = FakeServer()..swimmers = const [];
    await pump(tester, _Live(), server);
    expect(find.text('No results yet'), findsOneWidget);
    await tester.tap(find.text('Back to setup'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Back to setup')));
    await tester.pumpAndSettle();
    expect(server.writes, ['started false']);
    expect(find.text('The competition has not started'), findsOneWidget);
  });

  testWidgets('the disciplines are locked while the competition runs', (tester) async {
    DisciplinesTab tab({required bool started}) => DisciplinesTab(
        competitionId: competitionId,
        setup: CompetitionSetup(
            competition: competition.deepCopy()..started = started, disciplines: [discipline]));

    await pump(tester, tab(started: false));
    expect(find.text('Locked while the competition runs.'), findsNothing);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Add discipline')).onPressed, isNotNull);
    expect(find.byTooltip('Drag to reorder'), findsOneWidget);
    expect(find.byTooltip('More actions for 50 m Freestyle'), findsOneWidget);

    // Locked: the add button stays where it is, the row controls are gone.
    await pump(tester, tab(started: true));
    expect(find.text('Locked while the competition runs.'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Add discipline')).onPressed, isNull);
    expect(find.byTooltip('Drag to reorder'), findsNothing);
    expect(find.byTooltip('More actions for 50 m Freestyle'), findsNothing);
    await tester.tap(find.text('50 m Freestyle'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('leaderboard, overall ranking and scoreboard', (tester) async {
    final server = FakeServer();
    for (final (id, ms) in [(1, 31000), (2, 30000)]) {
      server.results[Int64(id)] = Result(
          competitionId: competitionId,
          disciplineId: disciplineId,
          participantId: Int64(id),
          status: ResultStatus.RESULT_STATUS_OK,
          timeMs: ms,
          revision: Int64(id));
    }
    await pump(tester, ResultsTab(competitionId: competitionId, setup: setup), server);

    double y(String name) => tester.getTopLeft(find.text('Test, $name')).dy;
    expect(y('Berta'), lessThan(y('Anna')));
    // Anna is a second behind Berta.
    expect(find.text('+1.00'), findsOneWidget);
    // Carla has no time yet: listed, without a rank.
    expect(find.text('–'), findsOneWidget);

    await tester.tap(find.text('Overall'));
    await tester.pumpAndSettle();
    expect(find.text('0:30.00'), findsWidgets);
    expect(find.text('50 Free'), findsOneWidget);
    // Carla, without a time, below the ranked swimmers in a group of her own.
    expect(find.text('Missing 1 discipline'), findsOneWidget);
    expect(y('Carla'), greaterThan(tester.getTopLeft(find.text('Missing 1 discipline')).dy));

    await tester.tap(find.text('Scoreboard'));
    await tester.pumpAndSettle();
    // Follows the latest result; swimmers without one are left out.
    expect(find.byType(ScoreboardPage), findsOneWidget);
    expect(find.text('Summer meet'), findsOneWidget);
    expect(find.text('50 m Freestyle'), findsOneWidget);
    expect(find.text('Test, Berta'), findsOneWidget);
    expect(find.text('Test, Carla'), findsNothing);

    expect(window.isOn, isTrue);
    // The controls are hidden from the audience until a key or the mouse moves.
    final controls = find.ancestor(of: find.byTooltip('Close scoreboard'), matching: find.byType(IgnorePointer)).first;
    expect(tester.widget<IgnorePointer>(controls).ignoring, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.f11);
    await tester.pumpAndSettle();
    expect(window.isOn, isFalse);
    expect(tester.widget<IgnorePointer>(controls).ignoring, isFalse);
    await tester.tap(find.byTooltip('Full screen'));
    await tester.pumpAndSettle();
    expect(window.isOn, isTrue);
    // They hide again after a few seconds.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(tester.widget<IgnorePointer>(controls).ignoring, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(ScoreboardPage), findsNothing);
    expect(window.isOn, isFalse);
  });

  testWidgets('the scoreboard alternates between the latest results and the next heat', (tester) async {
    final server = FakeServer()
      ..seeded = DisciplineHeats(disciplineId: disciplineId, competitionId: competitionId, revision: Int64(1), heats: [
        heats.heats.single,
        Heat(number: 2, gender: Gender.GENDER_FEMALE, lanes: [LaneAssignment(lane: 2, participantId: Int64(3))]),
      ]);
    for (final (id, ms) in [(1, 31000), (2, 30000)]) {
      server.results[Int64(id)] = Result(
          competitionId: competitionId,
          disciplineId: disciplineId,
          participantId: Int64(id),
          status: ResultStatus.RESULT_STATUS_OK,
          timeMs: ms,
          revision: Int64(id));
    }
    await pump(tester, ScoreboardPage(competitionId: competitionId), server, const Size(1280, 720));
    bool nextHeat() => find.text('Test, Carla').evaluate().isNotEmpty;

    // The latest results, with the gap to the swimmer ahead.
    expect(find.text('Test, Berta'), findsOneWidget);
    expect(find.text('+1.00'), findsOneWidget);
    expect(find.textContaining('Latest: heat 1'), findsOneWidget);
    expect(nextHeat(), isFalse);

    // After the last page of results: who swims next, for two turns.
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(nextHeat(), isTrue);
    expect(find.text('Heat 2 of 2'), findsOneWidget);
    expect(find.text('Test, Berta'), findsNothing);
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(nextHeat(), isTrue);
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(nextHeat(), isFalse);

    // Chosen in the hidden menu, the next heat stays.
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Latest results and next heats'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next heats').last);
    await tester.pumpAndSettle();
    expect(nextHeat(), isTrue);
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    expect(nextHeat(), isTrue);

    await tester.pumpWidget(const SizedBox());
  });
}
