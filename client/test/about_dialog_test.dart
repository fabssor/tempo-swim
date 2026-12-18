import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo_client/src/connection/server_connection.dart';
import 'package:tempo_client/src/features/about/about_dialog.dart';
import 'package:tempo_client/src/features/about/about_providers.dart';
import 'package:tempo_client/src/generated/tempo/v1/api.pb.dart';
import 'package:tempo_client/src/theme/app_theme.dart';
import 'package:tempo_client/src/widgets/app_shell.dart';

import 'l10n.dart';

class FakeConnection extends ConnectionNotifier {
  FakeConnection(this.info);
  final ServerInfo? info;

  @override
  ServerConnection build() => info == null
      ? const ServerConnection.disconnected()
      : ServerConnection(status: ConnectionStatus.connected, info: info);
}

class FakeOpener extends LinkOpener {
  FakeOpener(this.result);
  final bool result;
  final opened = <String>[];

  @override
  Future<bool> open(String url) async {
    opened.add(url);
    return result;
  }
}

Future<FakeOpener> pumpAbout(
  WidgetTester tester, {
  String? serverVersion,
  bool opens = true,
}) async {
  tester.view.physicalSize = const Size(1280, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final opener = FakeOpener(opens);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clientNameProvider.overrideWithValue('test'),
        clientVersionProvider.overrideWith((ref) => '0.0.1'),
        linkOpenerProvider.overrideWithValue(opener),
        connectionProvider.overrideWith(
          () => FakeConnection(
            serverVersion == null
                ? null
                : ServerInfo(serverName: 'pool', version: serverVersion),
          ),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: localizationsDelegates,
        theme: AppTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<void>(context: context, builder: (_) => const TempoAboutDialog()),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return opener;
}

void main() {
  testWidgets('shows client and server version and opens the links', (
    tester,
  ) async {
    final opener = await pumpAbout(tester, serverVersion: '0.0.1');
    expect(
      tester
          .widget<SelectableText>(find.byKey(const Key('about-client-version')))
          .data,
      '0.0.1',
    );
    expect(
      tester
          .widget<SelectableText>(find.byKey(const Key('about-server-version')))
          .data,
      '0.0.1',
    );
    expect(find.textContaining('different versions'), findsNothing);
    expect(find.textContaining('GNU Affero'), findsOneWidget);

    await tester.tap(find.text('Report a bug'));
    await tester.tap(find.text('Open repository'));
    expect(opener.opened, [issuesUrl, repositoryUrl]);
    expect(issuesUrl, startsWith('https://github.com/'));
  });

  testWidgets('says plainly when there is no server ', (tester) async {
    await pumpAbout(tester);
    expect(find.text('Not connected to a server'), findsOneWidget);
  });

  testWidgets('warns when the versions differ', (tester) async {
    await pumpAbout(tester, serverVersion: '0.0.2');
    expect(find.textContaining('different versions'), findsOneWidget);
  });

  testWidgets('tells where to copy the address when it cannot be opened', (
    tester,
  ) async {
    await pumpAbout(tester, serverVersion: '0.0.1', opens: false);
    await tester.tap(find.text('Report a bug'));
    await tester.pump();
    expect(find.textContaining('Could not open'), findsOneWidget);
  });

  testWidgets('the sidebar of every page opens the About dialog', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clientNameProvider.overrideWithValue('test'),
          clientVersionProvider.overrideWith((ref) => '0.0.1'),
          connectionProvider.overrideWith(() => FakeConnection(null)),
        ],
        child: MaterialApp(
          localizationsDelegates: localizationsDelegates,
          theme: AppTheme.light(),
          home: const AppShell(entries: [], body: SizedBox()),
        ),
      ),
    );
    await tester.tap(find.byTooltip('About'));
    await tester.pumpAndSettle();
    expect(find.text('Report a bug'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Report a bug'), findsNothing);
  });
}
