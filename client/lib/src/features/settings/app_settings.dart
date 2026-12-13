import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/l10n.dart';

/// Preferences of this client, kept between app starts.
@immutable
class AppSettings {
  const AppSettings({this.locale, this.themeMode = ThemeMode.system});

  /// Language of the UI; null follows the system language.
  final Locale? locale;
  final ThemeMode themeMode;
}

/// Reads and writes [AppSettings]. Replaced in tests.
class AppSettingsStore {
  const AppSettingsStore();

  static const _language = 'settings.language';
  static const _themeMode = 'settings.themeMode';

  Future<AppSettings> load() async {
    try {
      final values = await SharedPreferencesAsync().getAll(allowList: {_language, _themeMode});
      final language = values[_language];
      return AppSettings(
        locale: AppLocalizations.supportedLocales
            .where((l) => l.languageCode == language)
            .firstOrNull,
        themeMode: ThemeMode.values.asNameMap()[values[_themeMode]] ?? ThemeMode.system,
      );
    } catch (_) {
      // Unreadable settings are not worth failing the app start over.
      return const AppSettings();
    }
  }

  Future<void> save(AppSettings settings) async {
    try {
      final prefs = SharedPreferencesAsync();
      if (settings.locale case final locale?) {
        await prefs.setString(_language, locale.languageCode);
      } else {
        await prefs.remove(_language);
      }
      await prefs.setString(_themeMode, settings.themeMode.name);
    } catch (_) {
      // Not remembering the choice is acceptable.
    }
  }
}

final appSettingsStoreProvider = Provider<AppSettingsStore>((ref) => const AppSettingsStore());

/// The settings read before the app starts (see main.dart).
final initialAppSettingsProvider = Provider<AppSettings>((ref) => const AppSettings());

final appSettingsProvider =
    NotifierProvider<AppSettingsNotifier, AppSettings>(AppSettingsNotifier.new);

class AppSettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(initialAppSettingsProvider);

  void setLocale(Locale? locale) => _set(AppSettings(locale: locale, themeMode: state.themeMode));

  void setThemeMode(ThemeMode mode) => _set(AppSettings(locale: state.locale, themeMode: mode));

  void _set(AppSettings next) {
    state = next;
    ref.read(appSettingsStoreProvider).save(next);
  }
}
