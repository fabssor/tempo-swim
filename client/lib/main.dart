import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'src/app.dart';
import 'src/features/settings/app_settings.dart';

Future<void> main() async {
  // Read the settings first, so the app starts in the chosen language and theme.
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await const AppSettingsStore().load();
  runApp(ProviderScope(
    overrides: [initialAppSettingsProvider.overrideWithValue(settings)],
    child: const TempoApp(),
  ));
}
