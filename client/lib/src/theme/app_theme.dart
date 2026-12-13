import 'package:material_ui/material_ui.dart';

/// Visual design of the app.
///
/// Based on the ui-ux-pro-max design system for a "sports competition
/// management desktop tool": calm indigo primary, green for live/success,
/// high-contrast neutral surfaces with crisp 1 px borders, Barlow (body) and
/// Barlow Condensed (headings). Colors come from a Material 3 tonal palette
/// generated from the seed, so every foreground/background pair meets the
/// contrast targets in light and dark mode. Widgets read colors only through
/// [ColorScheme] and [StatusColors], never as raw values.
abstract final class AppTheme {
  static const _seed = Color(0xFF6366F1); // indigo
  static const _bodyFont = 'Barlow';
  static const _headingFont = 'Barlow Condensed';

  /// Widest content column; wider windows get margins instead of long lines.
  static const contentMaxWidth = 960.0;

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(seedColor: _seed, brightness: brightness);
    final base = ThemeData(colorScheme: scheme, useMaterial3: true, fontFamily: _bodyFont);
    final text = _textTheme(base.textTheme);
    final border = BorderSide(color: scheme.outlineVariant);

    return base.copyWith(
      textTheme: text,
      // Tinted background, white cards (design system: background / card).
      scaffoldBackgroundColor: scheme.surfaceContainerLow,
      extensions: [StatusColors.of(brightness)],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surfaceContainerLowest,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 1,
        shape: Border(bottom: border),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: border),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1, thickness: 1),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating, width: 560),
      tooltipTheme: const TooltipThemeData(waitDuration: Duration(milliseconds: 400)),
      // Same short timing for every page transition on desktop.
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
      }),
    );
  }

  /// Barlow Condensed for display, headline and large titles; Barlow with a
  /// 1.5 line height for body text.
  static TextTheme _textTheme(TextTheme t) {
    TextStyle? heading(TextStyle? s, FontWeight w) => s?.copyWith(fontFamily: _headingFont, fontWeight: w);
    TextStyle? body(TextStyle? s) => s?.copyWith(height: 1.5);
    return t.copyWith(
      displayLarge: heading(t.displayLarge, FontWeight.w600),
      displayMedium: heading(t.displayMedium, FontWeight.w600),
      displaySmall: heading(t.displaySmall, FontWeight.w600),
      headlineLarge: heading(t.headlineLarge, FontWeight.w600),
      headlineMedium: heading(t.headlineMedium, FontWeight.w600),
      headlineSmall: heading(t.headlineSmall, FontWeight.w600),
      titleLarge: heading(t.titleLarge, FontWeight.w600),
      titleMedium: t.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      titleSmall: t.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      bodyLarge: body(t.bodyLarge),
      bodyMedium: body(t.bodyMedium),
      bodySmall: body(t.bodySmall),
      labelLarge: t.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}

/// Spacing scale (4/8 dp rhythm). Use these instead of ad-hoc numbers.
abstract final class Space {
  static const xs = 4.0;
  static const s = 8.0;
  static const m = 16.0;
  static const l = 24.0;
  static const xl = 32.0;
}

/// Numbers that line up in columns (ages, lane counts, positions).
const tabularFigures = [FontFeature.tabularFigures()];

/// Semantic status colors not covered by [ColorScheme]. Always shown together
/// with an icon or text, never as the only signal.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.success,
    required this.onSuccessContainer,
    required this.successContainer,
    required this.warning,
    required this.onWarningContainer,
    required this.warningContainer,
  });

  final Color success;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;

  // Tones chosen for at least 4.5:1 text contrast on their container.
  static StatusColors of(Brightness brightness) => brightness == Brightness.light
      ? const StatusColors(
          success: Color(0xFF047857), // emerald 700
          successContainer: Color(0xFFD1FAE5),
          onSuccessContainer: Color(0xFF064E3B),
          warning: Color(0xFFB45309), // amber 700
          warningContainer: Color(0xFFFEF3C7),
          onWarningContainer: Color(0xFF78350F),
        )
      : const StatusColors(
          success: Color(0xFF34D399), // emerald 400
          successContainer: Color(0xFF064E3B),
          onSuccessContainer: Color(0xFFD1FAE5),
          warning: Color(0xFFFBBF24), // amber 400
          warningContainer: Color(0xFF78350F),
          onWarningContainer: Color(0xFFFEF3C7),
        );

  @override
  StatusColors copyWith() => this;

  @override
  StatusColors lerp(StatusColors? other, double t) {
    if (other == null) return this;
    return StatusColors(
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer: Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer: Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
    );
  }
}

extension StatusColorsContext on BuildContext {
  StatusColors get statusColors => Theme.of(this).extension<StatusColors>()!;
}
