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
import 'package:tempo_client/src/features/competition/competition_page.dart';
import 'package:tempo_client/src/features/competitions/competitions_page.dart';
import 'package:tempo_client/src/generated/tempo/v1/api.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';
import 'package:tempo_client/src/l10n/app_localizations.dart';
import 'package:tempo_client/src/theme/app_theme.dart';

import 'l10n.dart';

/// Serves the competition list; [failures] requests fail first.
class ListServer {
  ListServer(this.competitions, {this.failures = 0});

  final List<Competition> competitions;
  int failures;
  final writes = <String>[];

  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path.replaceFirst('/api/v1/', '');
    if (request.method == 'GET' && path == 'competitions') {
      if (failures > 0) {
        failures--;
        return http.Response(jsonEncode({'code': 'internal', 'message': 'disk I/O error'}), 500);
      }
      return http.Response(jsonEncode(CompetitionList(competitions: competitions).toProto3Json()), 200);
    }
    if (request.method == 'POST' && path == 'competitions') {
      writes.add(request.body);
      final body = CreateCompetitionRequest()..mergeFromProto3Json(jsonDecode(request.body));
      final created = Competition(id: Int64(99), name: body.name, date: body.date, revision: Int64(7));
      return http.Response(jsonEncode(created.toProto3Json()), 201);
    }
    final id = Int64.tryParseInt(path.replaceFirst('competitions/', ''));
    final index = competitions.indexWhere((c) => c.id == id);
    if (request.method == 'PUT' && index >= 0) {
      writes.add(request.body);
      final body = UpdateCompetitionRequest()..mergeFromProto3Json(jsonDecode(request.body));
      final updated = Competition(
          id: id!, name: body.name, date: body.date, location: body.location, revision: Int64(8));
      competitions[index] = updated;
      return http.Response(jsonEncode(updated.toProto3Json()), 200);
    }
    if (request.method == 'DELETE' && index >= 0) {
      writes.add('DELETE $path');
      competitions.removeAt(index);
      return http.Response('', 204);
    }
    return http.Response(jsonEncode({'code': 'not_found', 'message': ApiClient.unknownEndpointMessage}), 404);
  }
}

Future<void> pumpPage(WidgetTester tester, ListServer server, {Duration? Function(int, Object)? retry, Size size = const Size(1400, 1000), Locale? locale}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    retry: retry,
    overrides: [
      clientNameProvider.overrideWithValue('test'),
      apiProvider.overrideWithValue(
          ApiClient(Uri.parse('http://fake'), clientName: 'test', httpClient: MockClient(server.handle))),
      eventStreamProvider.overrideWithValue(EventStream(Uri.parse('http://fake/events'))),
    ],
    child: MaterialApp(
      localizationsDelegates: localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      theme: AppTheme.light(),
      home: const CompetitionsPage(),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('an empty server invites to create the first competition', (tester) async {
    await pumpPage(tester, ListServer([]));
    expect(find.text('No competitions yet'), findsOneWidget);
    expect(find.text('Create a competition, then add its disciplines and age groups.'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'New competition'), findsOneWidget);
  });

  testWidgets('lists the competitions newest first with date and location', (tester) async {
    await pumpPage(
        tester,
        ListServer([
          Competition(id: Int64(1), name: 'Undated meet'),
          Competition(id: Int64(2), name: 'Spring meet', date: '2027-03-14', location: 'City pool'),
          Competition(id: Int64(3), name: 'Autumn meet', date: '2026-10-03'),
        ]));
    expect(find.text('3 on this server, newest first'), findsOneWidget);
    double y(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(y('Spring meet'), lessThan(y('Autumn meet')));
    expect(y('Autumn meet'), lessThan(y('Undated meet')));
    expect(find.text('14 Mar 2027'), findsOneWidget);
    expect(find.text('City pool'), findsOneWidget);
    expect(find.text('No date'), findsOneWidget);
  });

  testWidgets('a failed load can be tried again', (tester) async {
    // Without Riverpod's automatic retry, which would load again by itself.
    await pumpPage(tester, ListServer([Competition(id: Int64(1), name: 'Spring meet')], failures: 1),
        retry: (_, _) => null);
    // In plain words; the server's own text only under Details (§5.13).
    expect(find.text('Could not load the data'), findsOneWidget);
    expect(find.textContaining('Something went wrong on the server'), findsOneWidget);
    expect(find.text('disk I/O error'), findsNothing);
    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    expect(find.text('disk I/O error'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Spring meet'), findsOneWidget);
  });

  testWidgets('a new competition is created and opened', (tester) async {
    final server = ListServer([]);
    await pumpPage(tester, server);
    await tester.tap(find.text('New competition'));
    await tester.pumpAndSettle();
    // Create is enabled once there is a name.
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Create')).onPressed, isNull);
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), '  Winter meet ');
    await tester.pump();
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(jsonDecode(server.writes.single), containsPair('name', 'Winter meet'));
    expect(find.byType(CompetitionPage), findsOneWidget);
  });

  testWidgets('a competition is edited from the list', (tester) async {
    final server = ListServer([Competition(id: Int64(1), name: 'Spring meet', location: 'City pool')]);
    await pumpPage(tester, server);
    await tester.tap(find.text('Edit competition'));
    await tester.pumpAndSettle();
    // The dialog, not the competition itself.
    expect(find.byType(CompetitionPage), findsNothing);
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Summer meet');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(jsonDecode(server.writes.single),
        allOf(containsPair('name', 'Summer meet'), containsPair('location', 'City pool')));
    expect(find.text('Summer meet'), findsOneWidget);
    expect(find.text('Spring meet'), findsNothing);
  });

  testWidgets('a competition is deleted from the list after asking', (tester) async {
    final server = ListServer(
        [Competition(id: Int64(1), name: 'Spring meet'), Competition(id: Int64(2), name: 'Autumn meet')]);
    await pumpPage(tester, server);

    Future<void> askToDelete() async {
      // The button in Spring meet's row.
      final row = tester.getCenter(find.text('Spring meet')).dy;
      final buttons = find.text('Edit competition').evaluate().toList();
      await tester.tap(find.byElementPredicate((e) =>
          buttons.contains(e) && (tester.getCenter(find.byElementPredicate((x) => x == e)).dy - row).abs() < 10));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Delete competition'));
      await tester.pumpAndSettle();
      expect(find.text('Delete competition?'), findsOneWidget);
    }

    await askToDelete();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(server.writes, isEmpty);
    expect(find.text('Spring meet'), findsOneWidget);

    await askToDelete();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete competition'));
    await tester.pumpAndSettle();
    expect(server.writes, ['DELETE competitions/1']);
    expect(find.text('Spring meet'), findsNothing);
    expect(find.text('Autumn meet'), findsOneWidget);
  });

  testWidgets('the list fits a narrow window in German', (tester) async {
    await pumpPage(
        tester,
        ListServer([
          Competition(
              id: Int64(1),
              name: 'Offene Vereinsmeisterschaften der Schwimmabteilung',
              date: '2027-03-14',
              location: 'Hallenbad an der Stadthalle'),
        ]),
        size: const Size(700, 600),
        locale: const Locale('de'));
    expect(find.text('Wettkampf bearbeiten'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
