import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo_client/src/connection/server_connection.dart';
import 'package:tempo_client/src/theme/app_theme.dart';
import 'package:tempo_client/src/widgets/app_shell.dart';

import 'l10n.dart';

Future<List<String>> pumpShell(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final tapped = <String>[];
  SidebarEntry entry(String label, {bool selected = false, String? heading}) => SidebarEntry(
      icon: Icons.pool, label: label, selected: selected, heading: heading, onTap: () => tapped.add(label));
  await tester.pumpWidget(ProviderScope(
    overrides: [clientNameProvider.overrideWithValue('test')],
    child: MaterialApp(
      localizationsDelegates: localizationsDelegates,
      theme: AppTheme.light(),
      home: AppShell(
        back: entry('All competitions'),
        entries: [
          entry('Disciplines', heading: 'Setup'),
          entry('Participants', selected: true),
          entry('Times', heading: 'Execution'),
        ],
        body: const SizedBox(),
      ),
    ),
  ));
  return tapped;
}

void main() {
  testWidgets('a wide window shows the sidebar with labels', (tester) async {
    final tapped = await pumpShell(tester, const Size(1280, 800));
    // Outside a competition the sidebar shows the wordmark.
    expect(find.text('TEMPO'), findsOneWidget);
    expect(find.byTooltip('Settings'), findsOneWidget);
    // Each group's name stands above its first entry.
    double y(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(y('Setup'), lessThan(y('Disciplines')));
    expect(y('Execution'), inExclusiveRange(y('Participants'), y('Times')));
    await tester.tap(find.text('Disciplines'));
    await tester.tap(find.text('All competitions'));
    expect(tapped, ['Disciplines', 'All competitions']);
  });

  testWidgets('a narrow window shows icons with tooltips only', (tester) async {
    await pumpShell(tester, const Size(800, 600));
    expect(find.text('Disciplines'), findsNothing);
    expect(find.text('Setup'), findsNothing);
    // Lines: below "back", between the groups and above the connection.
    expect(find.byType(Divider), findsNWidgets(3));
    expect(find.byTooltip('Disciplines'), findsOneWidget);
    expect(find.byTooltip('Settings'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('inside a competition the sidebar shows its name, date and place', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [clientNameProvider.overrideWithValue('test')],
      child: MaterialApp(
        localizationsDelegates: localizationsDelegates,
        theme: AppTheme.light(),
        home: AppShell(
          head: const SidebarHead(title: 'Summer meet', details: ['1 June 2026', 'Pool']),
          entries: [
            SidebarEntry(icon: Icons.pool, label: 'Disciplines', heading: 'Setup', headingLock: 'Locked', onTap: () {}),
          ],
          body: const SizedBox(),
        ),
      ),
    ));
    expect(find.text('Summer meet'), findsOneWidget);
    expect(find.text('Pool'), findsOneWidget);
    expect(find.text('TEMPO'), findsNothing);
    expect(find.byTooltip('Locked'), findsOneWidget);
  });

  testWidgets('every entry fits on a laptop screen without scrolling', (tester) async {
    // 1366 x 768 without the taskbar and the window's title bar.
    tester.view.physicalSize = const Size(1366, 690);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SidebarEntry entry(String label, {String? heading}) =>
        SidebarEntry(icon: Icons.pool, label: label, heading: heading, onTap: () {});
    await tester.pumpWidget(ProviderScope(
      overrides: [clientNameProvider.overrideWithValue('test')],
      child: MaterialApp(
        localizationsDelegates: localizationsDelegates,
        theme: AppTheme.light(),
        home: AppShell(
          head: const SidebarHead(
              title: 'Autumn Club Championship of the Swimming Clubs 2026', details: ['17 Oct 2026', 'Hallenbad Gütersloh']),
          back: entry('All competitions'),
          entries: [
            entry('Disciplines', heading: 'Setup'),
            entry('Participants'),
            entry('Registration'),
            entry('Age groups'),
            entry('Heats'),
            entry('Times', heading: 'Execution'),
            entry('Results'),
          ],
          body: const SizedBox(),
        ),
      ),
    ));
    final navigation = tester.state<ScrollableState>(find.byType(Scrollable).first);
    // Room to spare for the "Other devices" entry of a shared data folder.
    expect(navigation.position.maxScrollExtent, 0);
    expect(navigation.position.viewportDimension - tester.getBottomLeft(find.text('Results')).dy + tester.getTopLeft(find.byType(Scrollable).first).dy,
        greaterThan(42));
  });

  testWidgets('a shared data folder shows other devices the address to enter', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        clientNameProvider.overrideWithValue('test'),
        connectionProvider.overrideWith(_Sharing.new),
        networkAddressesProvider.overrideWith((ref) async => ['192.168.1.20']),
      ],
      child: MaterialApp(
        localizationsDelegates: localizationsDelegates,
        theme: AppTheme.light(),
        home: const AppShell(entries: [], body: SizedBox()),
      ),
    ));
    await tester.tap(find.text('Other devices'));
    await tester.pumpAndSettle();
    expect(find.text('192.168.1.20'), findsOneWidget);
    expect(find.text('8080'), findsOneWidget);
    expect(find.text('Data folder: /data/tempo'), findsOneWidget);
  });
}

class _Sharing extends ConnectionNotifier {
  @override
  ServerConnection build() => const ServerConnection(
      status: ConnectionStatus.connected,
      local: LocalHosting(dataFolder: '/data/tempo', shareOnNetwork: true, port: 8080));
}
