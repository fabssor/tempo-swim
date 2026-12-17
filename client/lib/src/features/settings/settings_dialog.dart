import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../widgets/language_dropdown.dart';
import 'app_settings.dart';

/// Language and appearance of this client. Changes apply immediately.
class SettingsDialog extends ConsumerWidget {
  const SettingsDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);
    final l = context.l10n;
    final heading = Theme.of(context).textTheme.titleSmall;
    return AlertDialog(
      title: Text(l.settingsTitle),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const LanguageDropdown(expanded: true),
              const SizedBox(height: Space.l),
              Semantics(header: true, child: Text(l.settingsAppearance, style: heading)),
              const SizedBox(height: Space.s),
              SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(value: ThemeMode.system, label: Text(l.settingsSystem)),
                  ButtonSegment(value: ThemeMode.light, label: Text(l.settingsLight)),
                  ButtonSegment(value: ThemeMode.dark, label: Text(l.settingsDark)),
                ],
                selected: {settings.themeMode},
                showSelectedIcon: false,
                onSelectionChanged: (s) => notifier.setThemeMode(s.single),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).closeButtonLabel),
        ),
      ],
    );
  }
}
