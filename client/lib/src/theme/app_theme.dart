import 'package:material_ui/material_ui.dart';

/// Visual design of the app (docs/ui-review.md §4–5).
///
/// The colours are taken from the lane ropes of a competition pool and always
/// mean a state: blue is structure (Pool, Lane line), yellow is "now", green is
/// "done", red is a problem. Barlow sets the interface and names, Barlow
/// Condensed titles, times, lane numbers and places. Widgets read colours only
/// through [ColorScheme], [StatusColors] and [SidebarColors], never as raw
/// values; every text pair has at least 4.5:1 contrast (test/theme_test.dart).
abstract final class AppTheme {
  // The palette (ui-review §5.1).
  static const _laneLine = Color(0xFF0A2F4F);
  static const _pool = Color(0xFF0B5C8E);
  static const _tile = Color(0xFFF4F6F6);
  static const _ropeYellow = Color(0xFFFFC72C);
  static const _ropeRed = Color(0xFFC8102E);
  static const _ropeGreen = Color(0xFF1E7D4F);

  /// Interface and names.
  static const bodyFont = 'Barlow';

  /// Titles, times, lane numbers and places.
  static const condensedFont = 'Barlow Condensed';

  /// Widest content column; wider windows get margins instead of long lines.
  static const contentMaxWidth = 1120.0;

  static ThemeData light() => _build(_lightScheme(), StatusColors.light, SidebarColors.light);
  static ThemeData dark() => _build(_darkScheme(), StatusColors.dark, SidebarColors.dark);

  /// The public scoreboard: white type on Lane line in a bright hall, the same
  /// whatever the operator's light or dark setting.
  static ThemeData scoreboard() => _build(
        _darkScheme().copyWith(
          surface: _laneLine,
          surfaceContainerLowest: _laneLine,
          surfaceContainerLow: _laneLine,
          onSurface: Colors.white,
          onSurfaceVariant: const Color(0xFFA9C1D6),
          outlineVariant: const Color(0x40FFFFFF),
          // Ranks, names and times are white; red stays readable on blue.
          error: const Color(0xFFFF9AA5),
        ),
        StatusColors.dark,
        SidebarColors.dark,
      );

  static ColorScheme _lightScheme() => ColorScheme.fromSeed(seedColor: _pool).copyWith(
        primary: _pool,
        onPrimary: Colors.white,
        primaryContainer: const Color(0xFFD6E8F6),
        onPrimaryContainer: _laneLine,
        secondaryContainer: const Color(0xFFDCE9F3),
        onSecondaryContainer: const Color(0xFF0E3350),
        error: _ropeRed,
        onError: Colors.white,
        errorContainer: const Color(0xFFFCE4E7),
        onErrorContainer: const Color(0xFF7F0B1E),
        surface: _tile,
        surfaceContainerLowest: Colors.white,
        surfaceContainerLow: _tile,
        surfaceContainer: const Color(0xFFEEF2F3),
        surfaceContainerHigh: const Color(0xFFE6EBEE),
        surfaceContainerHighest: const Color(0xFFDDE3E7),
        onSurface: const Color(0xFF15222C),
        onSurfaceVariant: const Color(0xFF4F5D68),
        outline: const Color(0xFF76838D),
        outlineVariant: const Color(0xFFD5DDE2),
        inverseSurface: const Color(0xFF24313A),
        onInverseSurface: const Color(0xFFEEF2F4),
        inversePrimary: const Color(0xFF9CCBF0),
      );

  static ColorScheme _darkScheme() =>
      ColorScheme.fromSeed(seedColor: _pool, brightness: Brightness.dark).copyWith(
        primary: const Color(0xFF7DBFEB),
        onPrimary: const Color(0xFF04243A),
        primaryContainer: const Color(0xFF0D4469),
        onPrimaryContainer: const Color(0xFFD3E8F8),
        secondaryContainer: const Color(0xFF1C3A50),
        onSecondaryContainer: const Color(0xFFCFE4F3),
        error: const Color(0xFFFF8F9A),
        onError: const Color(0xFF4A0712),
        errorContainer: const Color(0xFF5E0B19),
        onErrorContainer: const Color(0xFFFFD9DD),
        surface: const Color(0xFF0F171D),
        surfaceContainerLowest: const Color(0xFF0A1014),
        surfaceContainerLow: const Color(0xFF0F171D),
        surfaceContainer: const Color(0xFF141D24),
        surfaceContainerHigh: const Color(0xFF1C262E),
        surfaceContainerHighest: const Color(0xFF24303A),
        onSurface: const Color(0xFFE2E8EC),
        onSurfaceVariant: const Color(0xFFA3B1BB),
        outline: const Color(0xFF7A8892),
        outlineVariant: const Color(0xFF2C3943),
        inverseSurface: const Color(0xFFE2E8EC),
        onInverseSurface: const Color(0xFF1B252D),
        inversePrimary: _pool,
      );

  static ThemeData _build(ColorScheme scheme, StatusColors status, SidebarColors sidebar) {
    final base = ThemeData(colorScheme: scheme, useMaterial3: true, fontFamily: bodyFont);
    final text = _textTheme(base.textTheme);
    final border = BorderSide(color: scheme.outlineVariant);

    // Radius 12 for panels and dialogs, 8 for buttons and fields, 0 for rows.
    final panelShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
    final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));

    return base.copyWith(
      textTheme: text,
      // The neutral Tile as page, white panels and fields on it.
      scaffoldBackgroundColor: scheme.surfaceContainerLow,
      canvasColor: scheme.surfaceContainerLow,
      extensions: [status, sidebar],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surfaceContainerLowest,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        shape: Border(bottom: border),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: border),
      ),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(shape: buttonShape)),
      outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(shape: buttonShape)),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(shape: buttonShape)),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(shape: buttonShape),
      ),
      chipTheme: ChipThemeData(shape: buttonShape),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: panelShape,
        titleTextStyle: text.headlineSmall?.copyWith(color: scheme.onSurface),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainerLowest),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          shape: WidgetStatePropertyAll(buttonShape),
          side: WidgetStatePropertyAll(border),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1, thickness: 1),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
      ),
      listTileTheme: const ListTileThemeData(shape: RoundedRectangleBorder()),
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

  /// Sizes from the classic scale (12, 14, 16, 18, 21, 24, 36, 48, 72), no
  /// letter spacing: Material's tracking is tuned for Roboto and spaces Barlow
  /// out. Barlow Condensed for display, headline and page titles; Barlow with
  /// a 1.5 line height for body text.
  static TextTheme _textTheme(TextTheme t) {
    TextStyle? condensed(TextStyle? s, double size) =>
        s?.copyWith(fontFamily: condensedFont, fontWeight: FontWeight.w600, fontSize: size, letterSpacing: 0);
    TextStyle? body(TextStyle? s, double size) => s?.copyWith(fontSize: size, height: 1.5, letterSpacing: 0);
    TextStyle? label(TextStyle? s, double size, FontWeight weight) =>
        s?.copyWith(fontSize: size, fontWeight: weight, letterSpacing: 0);
    return t.copyWith(
      displayLarge: condensed(t.displayLarge, 72),
      displayMedium: condensed(t.displayMedium, 48),
      displaySmall: condensed(t.displaySmall, 36),
      headlineLarge: condensed(t.headlineLarge, 36),
      headlineMedium: condensed(t.headlineMedium, 24),
      headlineSmall: condensed(t.headlineSmall, 24),
      // Page titles.
      titleLarge: condensed(t.titleLarge, 24),
      titleMedium: label(t.titleMedium, 16, FontWeight.w600),
      titleSmall: label(t.titleSmall, 14, FontWeight.w600),
      // Names and body text.
      bodyLarge: body(t.bodyLarge, 16),
      // Details: clubs, birth years, counts.
      bodyMedium: body(t.bodyMedium, 14),
      bodySmall: body(t.bodySmall, 12),
      labelLarge: label(t.labelLarge, 14, FontWeight.w600),
      labelMedium: label(t.labelMedium, 12, FontWeight.w500),
      labelSmall: label(t.labelSmall, 12, FontWeight.w500),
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

/// Colours with a fixed meaning that [ColorScheme] does not cover: the states
/// "done" (success), "now" and warnings, and the lane tile. Always shown
/// together with an icon or text, never as the only signal.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.success,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.now,
    required this.onNow,
    required this.laneTile,
    required this.onLaneTile,
  });

  /// Done: a complete heat, the live connection.
  final Color success;
  final Color successContainer;
  final Color onSuccessContainer;

  /// Amber, never the yellow of [now].
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;

  /// Rope yellow: the current heat, row or entry, the latest result. A fill
  /// only, with [onNow] on it.
  final Color now;
  final Color onNow;

  /// The lane number, like the number on a starting block.
  final Color laneTile;
  final Color onLaneTile;

  static const light = StatusColors(
    success: AppTheme._ropeGreen,
    successContainer: Color(0xFFDDF1E5),
    onSuccessContainer: Color(0xFF0D4A2C),
    warning: Color(0xFFB45309),
    warningContainer: Color(0xFFFEF3C7),
    onWarningContainer: Color(0xFF78350F),
    now: AppTheme._ropeYellow,
    onNow: AppTheme._laneLine,
    laneTile: AppTheme._laneLine,
    onLaneTile: Colors.white,
  );

  static const dark = StatusColors(
    success: Color(0xFF5ECB91),
    successContainer: Color(0xFF123F2A),
    onSuccessContainer: Color(0xFFCDEFDB),
    warning: Color(0xFFFBBF24),
    warningContainer: Color(0xFF78350F),
    onWarningContainer: Color(0xFFFEF3C7),
    now: AppTheme._ropeYellow,
    onNow: AppTheme._laneLine,
    // Lighter than Lane line, so that the tile stands out on dark surfaces.
    laneTile: Color(0xFF1B4F7A),
    onLaneTile: Colors.white,
  );

  @override
  StatusColors copyWith() => this;

  @override
  StatusColors lerp(StatusColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return StatusColors(
      success: mix(success, other.success),
      successContainer: mix(successContainer, other.successContainer),
      onSuccessContainer: mix(onSuccessContainer, other.onSuccessContainer),
      warning: mix(warning, other.warning),
      warningContainer: mix(warningContainer, other.warningContainer),
      onWarningContainer: mix(onWarningContainer, other.onWarningContainer),
      now: mix(now, other.now),
      onNow: mix(onNow, other.onNow),
      laneTile: mix(laneTile, other.laneTile),
      onLaneTile: mix(onLaneTile, other.onLaneTile),
    );
  }
}

extension StatusColorsContext on BuildContext {
  StatusColors get statusColors => Theme.of(this).extension<StatusColors>()!;
}

/// Colours of the navigation sidebar: Lane line, so that the frame stands
/// apart from the content and stays quiet. The selected entry is white with a
/// yellow marker ("now"). Text tones keep at least 4.5:1 contrast.
@immutable
class SidebarColors extends ThemeExtension<SidebarColors> {
  const SidebarColors({
    required this.background,
    required this.text,
    required this.muted,
    required this.strong,
    required this.selected,
    required this.onSelected,
    required this.marker,
    required this.hover,
    required this.focus,
    required this.divider,
  });

  final Color background;
  final Color text;
  final Color muted;
  final Color strong;

  /// Background of the selected entry: a light band.
  final Color selected;
  final Color onSelected;

  /// The bar on the left of the selected entry.
  final Color marker;
  final Color hover;
  final Color focus;
  final Color divider;

  static const light = SidebarColors(
    background: AppTheme._laneLine,
    text: Color(0xFFD7E4EF),
    muted: Color(0xFFA9C1D6),
    strong: Colors.white,
    selected: Color(0x1AFFFFFF),
    onSelected: Colors.white,
    marker: AppTheme._ropeYellow,
    hover: Color(0x14FFFFFF),
    focus: Color(0x33FFFFFF),
    divider: Color(0x26FFFFFF),
  );

  /// Lighter than the dark page, so that the frame keeps its edge.
  static const dark = SidebarColors(
    background: Color(0xFF123D63),
    text: Color(0xFFD7E4EF),
    muted: Color(0xFFA9C1D6),
    strong: Colors.white,
    selected: Color(0x1AFFFFFF),
    onSelected: Colors.white,
    marker: AppTheme._ropeYellow,
    hover: Color(0x14FFFFFF),
    focus: Color(0x33FFFFFF),
    divider: Color(0x26FFFFFF),
  );

  @override
  SidebarColors copyWith() => this;

  @override
  SidebarColors lerp(SidebarColors? other, double t) => t < 0.5 || other == null ? this : other;
}

extension SidebarColorsContext on BuildContext {
  SidebarColors get sidebarColors => Theme.of(this).extension<SidebarColors>()!;
}
