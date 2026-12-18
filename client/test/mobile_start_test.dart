import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tempo_client/src/app.dart';
import 'package:tempo_client/src/connection/platform_support.dart';
import 'package:tempo_client/src/connection/server_connection.dart';
import 'package:tempo_client/src/features/connect/start_settings.dart';

import 'widget_test.dart' show FakeStartSettingsStore;

Future<void> pumpStart(WidgetTester tester, {required bool canHost, StartSettings? settings}) async {
  await tester.pumpWidget(ProviderScope(
    overrides: [
      clientNameProvider.overrideWithValue('test'),
      startSettingsStoreProvider.overrideWithValue(FakeStartSettingsStore(settings ?? const StartSettings())),
      canHostServerProvider.overrideWithValue(canHost),
      if (canHost) serverBinaryProvider.overrideWithValue('/opt/tempo_server'),
    ],
    child: const TempoApp(),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a phone only offers to connect to a server', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Saved by an earlier desktop-style session: still no local mode on a phone.
    await pumpStart(tester, canHost: false, settings: const StartSettings(shareOnNetwork: true));

    expect(find.text('On this computer'), findsNothing);
    expect(find.text('Data on this computer'), findsNothing);
    expect(find.textContaining('other devices'), findsNothing);
    expect(find.byType(Checkbox), findsNothing);
    expect(find.text('Server on the network'), findsOneWidget);
    expect(find.text('Connect'), findsOneWidget);
    // Fits the phone width: nothing overflows.
    expect(tester.takeException(), isNull);
  });

  testWidgets('a desktop still offers both modes', (tester) async {
    await pumpStart(tester, canHost: true);

    expect(find.text('On this computer'), findsOneWidget);
    expect(find.text('Connect to server'), findsOneWidget);
    expect(find.text('Data on this computer'), findsOneWidget);
    expect(find.byType(Checkbox), findsOneWidget);
  });

  test('Android and iOS are mobile, desktop systems are not', () {
    expect(isMobilePlatform(TargetPlatform.android), isTrue);
    expect(isMobilePlatform(TargetPlatform.iOS), isTrue);
    for (final p in [TargetPlatform.linux, TargetPlatform.windows, TargetPlatform.macOS]) {
      expect(isMobilePlatform(p), isFalse);
    }
  });
}
