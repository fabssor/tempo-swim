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
        title: 'Heats',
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
    expect(find.text('Tempo'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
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
}
