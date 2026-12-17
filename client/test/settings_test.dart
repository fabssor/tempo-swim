import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:tempo_client/src/app.dart';
import 'package:tempo_client/src/connection/server_connection.dart';
import 'package:tempo_client/src/features/settings/app_settings.dart';
import 'package:tempo_client/src/features/settings/settings_dialog.dart';

import 'l10n.dart';

void main() {
  setUp(() => SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty());

  test('settings are remembered, and the system language can be chosen again', () async {
    const store = AppSettingsStore();
    expect((await store.load()).locale, isNull);
    expect((await store.load()).themeMode, ThemeMode.system);

    await store.save(const AppSettings(locale: Locale('de'), themeMode: ThemeMode.dark));
    expect((await store.load()).locale, const Locale('de'));
    expect((await store.load()).themeMode, ThemeMode.dark);

    await store.save(const AppSettings());
    expect((await store.load()).locale, isNull);
  });

  testWidgets('choosing a language and a theme changes the app at once', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [clientNameProvider.overrideWithValue('test')],
      child: const TempoApp(),
    ));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Scaffold).first);
    showDialog<void>(context: context, builder: (_) => const SettingsDialog());
    await tester.pumpAndSettle();
    expect(find.text(en.settingsLanguage), findsOneWidget);

    // The dropdown in the dialog (the start page behind it has one too).
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.byType(DropdownButton<String>)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deutsch').last);
    await tester.pumpAndSettle();
    expect(find.text('Sprache'), findsOneWidget);
    // Material's own texts follow too.
    expect(find.text('Schließen'), findsOneWidget);

    await tester.tap(find.text('Dunkel'));
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(find.text('Sprache'))).brightness, Brightness.dark);
    expect((await const AppSettingsStore().load()).locale, const Locale('de'));
  });
}
