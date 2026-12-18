import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tempo_client/src/app.dart';
import 'package:tempo_client/src/connection/platform_support.dart';
import 'package:tempo_client/src/connection/server_connection.dart';
import 'package:tempo_client/src/features/connect/start_settings.dart';

/// Keeps settings in memory instead of the platform storage.
class FakeStartSettingsStore extends StartSettingsStore {
  FakeStartSettingsStore([this.settings = const StartSettings()]);

  StartSettings settings;

  @override
  Future<StartSettings> load() async => settings;

  @override
  Future<void> save(StartSettings settings) async => this.settings = settings;
}

Future<FakeStartSettingsStore> pumpApp(WidgetTester tester,
    {StartSettings settings = const StartSettings(), String? serverBinary = '/opt/tempo_server'}) async {
  final store = FakeStartSettingsStore(settings);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      clientNameProvider.overrideWithValue('test'),
      startSettingsStoreProvider.overrideWithValue(store),
      // flutter test runs as Android by default, which cannot host: these tests are desktop.
      canHostServerProvider.overrideWithValue(true),
      serverBinaryProvider.overrideWithValue(serverBinary),
    ],
    child: const TempoApp(),
  ));
  await tester.pumpAndSettle();
  return store;
}

void main() {
  testWidgets('starts with the data on this computer', (tester) async {
    await pumpApp(tester);

    expect(find.text('On this computer'), findsOneWidget);
    expect(find.text('Data on this computer'), findsOneWidget);
    expect(find.text('Allow other devices to connect'), findsOneWidget);
    expect(find.text('Choose folder and open'), findsOneWidget);
    // No server address in the local mode.
    expect(find.text('Host or IP address'), findsNothing);
  });

  testWidgets('shows the remembered folder and sharing choice', (tester) async {
    final store = await pumpApp(tester,
        settings: const StartSettings(dataFolder: '/data/tempo', shareOnNetwork: true));

    // The main action names the folder; the path is below it.
    expect(find.text('Open tempo'), findsOneWidget);
    expect(find.text('/data/tempo'), findsOneWidget);
    expect(find.text('Choose another folder…'), findsOneWidget);

    // Below the fold in the small test window.
    await tester.ensureVisible(find.text('Allow other devices to connect'));
    await tester.tap(find.text('Allow other devices to connect'));
    await tester.pump();
    expect(store.settings.shareOnNetwork, isFalse);
    expect(store.settings.dataFolder, '/data/tempo');
  });

  testWidgets('switches to connecting to a server and remembers it', (tester) async {
    final store = await pumpApp(tester);

    await tester.tap(find.text('Connect to server'));
    await tester.pumpAndSettle();

    expect(find.text('Host or IP address'), findsOneWidget);
    expect(find.text('localhost'), findsOneWidget);
    expect(find.text('8080'), findsOneWidget);
    expect(store.settings.mode, StartMode.remote);
  });

  testWidgets('without the server program only connecting is possible', (tester) async {
    await pumpApp(tester, serverBinary: null);

    expect(find.text('Not available in this installation'), findsOneWidget);
    expect(find.text('Choose folder and open'), findsNothing);
  });
}
