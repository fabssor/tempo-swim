import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo_client/src/api/api_client.dart';
import 'package:tempo_client/src/api/event_stream.dart';
import 'package:tempo_client/src/connection/server_connection.dart';
import 'package:tempo_client/src/features/competition/competition_page.dart';
import 'package:tempo_client/src/generated/tempo/v1/api.pb.dart';
import 'package:tempo_client/src/theme/app_theme.dart';

import 'heats_ui_test.dart' show FakeServer, competition, competitionId, discipline;
import 'l10n.dart';

void main() {
  testWidgets('switching sections and leaving the competition', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final fake = FakeServer();
    Future<http.Response> handle(http.Request request) async {
      if (request.url.path.endsWith('/competitions/$competitionId')) {
        final details = CompetitionDetails(competition: competition, disciplines: [discipline]);
        return http.Response(jsonEncode(details.toProto3Json()), 200);
      }
      return fake.handle(request);
    }

    await tester.pumpWidget(ProviderScope(
      overrides: [
        clientNameProvider.overrideWithValue('test'),
        apiProvider.overrideWithValue(
            ApiClient(Uri.parse('http://fake'), clientName: 'test', httpClient: MockClient(handle))),
        eventStreamProvider.overrideWithValue(EventStream(Uri.parse('http://fake/events'))),
      ],
      child: MaterialApp(
        localizationsDelegates: localizationsDelegates,
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(CompetitionPage.route(competitionId)),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // All sections stay built, including both "add" buttons.
    expect(find.byType(FloatingActionButton, skipOffstage: false), findsNWidgets(2));
    await tester.tap(find.text('Participants'));
    await tester.pumpAndSettle();
    expect(find.text('Participants'), findsNWidgets(2));

    // Deleting is offered in the edit dialog, and asks first.
    await tester.tap(find.widgetWithText(OutlinedButton, 'Edit competition'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Delete competition'));
    await tester.pumpAndSettle();
    expect(find.text('Delete competition?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('All competitions'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('open'), findsOneWidget);
  });
}
