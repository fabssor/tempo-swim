import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo_client/src/theme/app_theme.dart';

/// WCAG contrast ratio of two opaque colours.
double contrast(Color a, Color b) {
  final (la, lb) = (a.computeLuminance(), b.computeLuminance());
  return (la > lb ? la + 0.05 : lb + 0.05) / (la > lb ? lb + 0.05 : la + 0.05);
}

/// [color] painted over [background].
Color over(Color color, Color background) => Color.alphaBlend(color, background);

void main() {
  test('the palette of ui-review §5.1', () {
    final light = AppTheme.light();
    expect(light.colorScheme.primary, const Color(0xFF0B5C8E));
    expect(light.colorScheme.error, const Color(0xFFC8102E));
    expect(light.scaffoldBackgroundColor, const Color(0xFFF4F6F6));
    expect(light.extension<SidebarColors>()!.background, const Color(0xFF0A2F4F));
    expect(light.extension<StatusColors>()!.now, const Color(0xFFFFC72C));
    expect(light.extension<StatusColors>()!.success, const Color(0xFF1E7D4F));
    expect(AppTheme.scoreboard().colorScheme.surface, const Color(0xFF0A2F4F));
  });

  test('no letter spacing on Barlow', () {
    final text = AppTheme.light().textTheme;
    for (final style in [
      text.displayLarge, text.displayMedium, text.displaySmall, text.headlineLarge, text.headlineMedium,
      text.headlineSmall, text.titleLarge, text.titleMedium, text.titleSmall, text.bodyLarge, text.bodyMedium,
      text.bodySmall, text.labelLarge, text.labelMedium, text.labelSmall,
    ]) {
      expect(style!.letterSpacing, 0);
    }
    expect(text.titleLarge!.fontFamily, AppTheme.condensedFont);
    expect(text.titleLarge!.fontSize, 24);
  });

  for (final (name, theme) in [('light', AppTheme.light()), ('dark', AppTheme.dark()), ('scoreboard', AppTheme.scoreboard())]) {
    test('every text pair has at least 4.5:1 contrast ($name)', () {
      final s = theme.colorScheme;
      final status = theme.extension<StatusColors>()!;
      final sidebar = theme.extension<SidebarColors>()!;
      final page = theme.scaffoldBackgroundColor;
      final pairs = {
        'onSurface on page': (s.onSurface, page),
        'onSurface on panel': (s.onSurface, s.surfaceContainerLowest),
        'muted on page': (s.onSurfaceVariant, page),
        'muted on panel': (s.onSurfaceVariant, s.surfaceContainerLowest),
        'muted on header': (s.onSurfaceVariant, s.surfaceContainerHigh),
        'onPrimary on primary': (s.onPrimary, s.primary),
        'primary on page': (s.primary, page),
        'primary on panel': (s.primary, s.surfaceContainerLowest),
        'onPrimaryContainer': (s.onPrimaryContainer, s.primaryContainer),
        'onSecondaryContainer': (s.onSecondaryContainer, s.secondaryContainer),
        'error on panel': (s.error, s.surfaceContainerLowest),
        'onError on error': (s.onError, s.error),
        'onErrorContainer': (s.onErrorContainer, s.errorContainer),
        'onSuccessContainer': (status.onSuccessContainer, status.successContainer),
        'onWarningContainer': (status.onWarningContainer, status.warningContainer),
        'onNow on now': (status.onNow, status.now),
        'lane number': (status.onLaneTile, status.laneTile),
        'sidebar text': (sidebar.text, sidebar.background),
        'sidebar muted': (sidebar.muted, sidebar.background),
        'sidebar selected': (sidebar.onSelected, over(sidebar.selected, sidebar.background)),
      };
      for (final MapEntry(key: what, value: (fg, bg)) in pairs.entries) {
        expect(contrast(fg, bg), greaterThanOrEqualTo(4.5), reason: '$what ($name)');
      }
      // Field borders and other controls: 3:1.
      expect(contrast(s.outline, s.surfaceContainerLowest), greaterThanOrEqualTo(3), reason: 'outline ($name)');
    });
  }

  test('the dark sidebar keeps its edge against the page', () {
    final dark = AppTheme.dark();
    expect(contrast(dark.extension<SidebarColors>()!.background, dark.scaffoldBackgroundColor), greaterThan(1.5));
  });
}
