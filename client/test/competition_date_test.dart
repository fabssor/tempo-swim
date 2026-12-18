import 'dart:convert';

import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:tempo_client/src/generated/tempo/v1/api.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/heat.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/participant.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/result.pb.dart';

import 'competitions_page_test.dart' show ListServer, pumpPage;

/// A competition with one swimmer (born 2015, age group 10-11 in 2026, 12-13
/// in 2027) in lane 1 of a heat; optionally with a time.
class SetupServer extends ListServer {
  SetupServer({bool started = false, this.withTime = false})
      : super([
          Competition(
            id: Int64(1),
            name: 'Spring meet',
            date: '2026-06-01',
            started: started,
            ageGroups: [AgeGroup(minAge: 10, maxAge: 11), AgeGroup(minAge: 12, maxAge: 13)],
          ),
        ]);

  final bool withTime;

  @override
  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path.replaceFirst('/api/v1/', '');
    Object? json(dynamic message) => jsonEncode(message.toProto3Json());
    if (request.method == 'GET') {
      switch (path) {
        case 'competitions/1':
          return http.Response(
              json(CompetitionDetails(competition: competitions.single, disciplines: [Discipline(id: Int64(10), laneCount: 8)]))
                  as String,
              200);
        case 'competitions/1/clubs':
          return http.Response(json(ClubList()) as String, 200);
        case 'competitions/1/participants':
          return http.Response(
              json(ParticipantList(participants: [
                Participant(
                    id: Int64(5),
                    firstName: 'Ida',
                    lastName: 'Fischer',
                    birthYear: 2015,
                    gender: Gender.GENDER_FEMALE,
                    disciplineIds: [Int64(10)]),
              ])) as String,
              200);
        case 'competitions/1/heats':
          return http.Response(
              json(HeatsList(disciplines: [
                DisciplineHeats(disciplineId: Int64(10), heats: [
                  Heat(number: 1, ageGroupIndex: 0, gender: Gender.GENDER_FEMALE, lanes: [
                    LaneAssignment(lane: 1, participantId: Int64(5)),
                  ]),
                ]),
              ])) as String,
              200);
        case 'competitions/1/results':
          return http.Response(
              json(ResultList(results: [
                if (withTime)
                  Result(competitionId: Int64(1), disciplineId: Int64(10), participantId: Int64(5), timeMs: 31000),
              ])) as String,
              200);
      }
    }
    return super.handle(request);
  }
}

/// Opens the edit dialog and types [date] (mm/dd/yyyy) into the date picker.
Future<void> changeDate(WidgetTester tester, String date) async {
  await tester.tap(find.text('Edit competition'));
  await tester.pumpAndSettle();
  await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('1 Jun 2026')));
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.edit_outlined).last);
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(EditableText).last, date);
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a new year that takes lanes asks first, and saves after confirming', (tester) async {
    final server = SetupServer();
    await pumpPage(tester, server);
    await changeDate(tester, '03/14/2027');
    expect(find.text('Take swimmers out of their heats?'), findsOneWidget);
    expect(find.textContaining('1 swimmer loses their lane'), findsOneWidget);
    expect(server.writes, isEmpty);
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(jsonDecode(server.writes.single), containsPair('date', '2027-03-14'));
  });

  testWidgets('cancelling the question saves nothing', (tester) async {
    final server = SetupServer();
    await pumpPage(tester, server);
    await changeDate(tester, '03/14/2027');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(server.writes, isEmpty);
  });

  testWidgets('a date in the same year saves without asking', (tester) async {
    final server = SetupServer();
    await pumpPage(tester, server);
    await changeDate(tester, '09/20/2026');
    expect(find.text('Take swimmers out of their heats?'), findsNothing);
    expect(jsonDecode(server.writes.single), containsPair('date', '2026-09-20'));
  });

  testWidgets('a new year is refused when a swimmer with a time would change category', (tester) async {
    final server = SetupServer(withTime: true);
    await pumpPage(tester, server);
    await changeDate(tester, '03/14/2027');
    expect(find.textContaining('Ida Fischer'), findsOneWidget);
    expect(find.text('Take swimmers out of their heats?'), findsNothing);
    expect(server.writes, isEmpty);
    // The dialog is open again with what was entered.
    expect(find.text('14 Mar 2027'), findsOneWidget);
  });

  testWidgets('a new year is refused once the competition has started', (tester) async {
    final server = SetupServer(started: true);
    await pumpPage(tester, server);
    await changeDate(tester, '03/14/2027');
    expect(find.textContaining('cannot change while the competition has started'), findsOneWidget);
    expect(server.writes, isEmpty);
  });
}
