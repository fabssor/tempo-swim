import 'dart:convert';
import 'dart:ui' show AppExitResponse;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo_client/src/api/api_client.dart';
import 'package:tempo_client/src/app.dart';
import 'package:tempo_client/src/connection/server_connection.dart';
import 'package:tempo_client/src/features/settings/app_settings.dart';

// Closing the app that hosts the data asks first while other devices are
// connected (requirements §5.14).

late int connections;
var disconnected = 0;

class _Hosting extends ConnectionNotifier {
  _Hosting(this.share);

  final bool share;

  @override
  ServerConnection build() => ServerConnection(
        status: ConnectionStatus.connected,
        api: ApiClient(Uri.parse('http://fake'),
            clientName: 'test',
            httpClient: MockClient((request) async {
              if (request.url.path == '/api/v1/connections') {
                return http.Response(jsonEncode({'count': connections}), 200,
                    headers: {'content-type': 'application/json'});
              }
              return http.Response('{"competitions":[]}', 200, headers: {'content-type': 'application/json'});
            })),
        local: LocalHosting(dataFolder: '/data', shareOnNetwork: share, port: 8080),
      );

  @override
  Future<void> disconnect() async => disconnected++;
}

Future<void> pumpApp(WidgetTester tester, {required bool share}) async {
  tester.view.physicalSize = const Size(1280, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  disconnected = 0;
  await tester.pumpWidget(ProviderScope(
    overrides: [
      clientNameProvider.overrideWithValue('test'),
      initialAppSettingsProvider.overrideWithValue(const AppSettings()),
      connectionProvider.overrideWith(() => _Hosting(share)),
    ],
    child: const TempoApp(),
  ));
  await tester.pump();
}

void main() {
  testWidgets('with other devices connected, closing asks first and can be cancelled', (tester) async {
    connections = 3; // this app and two others
    await pumpApp(tester, share: true);
    WidgetsBinding.instance.handleRequestAppExit().then((_) {});
    await tester.pumpAndSettle();
    expect(find.text('Close for everyone?'), findsOneWidget);
    expect(find.textContaining('2 other devices are connected'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Close for everyone?'), findsNothing);
    expect(disconnected, 0);
  });

  testWidgets('confirming closes and ends the data', (tester) async {
    connections = 2;
    await pumpApp(tester, share: true);
    AppExitResponse? response;
    WidgetsBinding.instance.handleRequestAppExit().then((r) => response = r);
    await tester.pumpAndSettle();
    expect(find.textContaining('1 other device is connected'), findsOneWidget);
    await tester.tap(find.text('Close Tempo'));
    await tester.pumpAndSettle();
    expect(response, AppExitResponse.exit);
    expect(disconnected, 1);
  });

  testWidgets('with no other device it closes right away', (tester) async {
    connections = 1;
    await pumpApp(tester, share: true);
    AppExitResponse? response;
    WidgetsBinding.instance.handleRequestAppExit().then((r) => response = r);
    await tester.pumpAndSettle();
    expect(find.text('Close for everyone?'), findsNothing);
    expect(response, AppExitResponse.exit);
  });

  testWidgets('data that is not shared closes right away', (tester) async {
    connections = 5;
    await pumpApp(tester, share: false);
    AppExitResponse? response;
    WidgetsBinding.instance.handleRequestAppExit().then((r) => response = r);
    await tester.pumpAndSettle();
    expect(find.text('Close for everyone?'), findsNothing);
    expect(response, AppExitResponse.exit);
  });
}
