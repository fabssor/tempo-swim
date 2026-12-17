import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/settings/app_settings.dart';
import '../l10n/l10n.dart';
import '../theme/app_theme.dart';

/// The language of this client: the system's, English or German, each with
/// its flag (requirements §5.15). Used in the settings and on the start page.
class LanguageDropdown extends ConsumerWidget {
  const LanguageDropdown({super.key, this.expanded = false});

  /// Fills the width, as a form field with a label; otherwise a compact
  /// button.
  final bool expanded;

  /// Each language is named in itself, so that it can be found from any other.
  static const names = {'de': 'Deutsch', 'en': 'English'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final selected = ref.watch(appSettingsProvider.select((s) => s.locale?.languageCode ?? ''));
    final notifier = ref.read(appSettingsProvider.notifier);
    Widget item(String code) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: Flag.width, child: Center(child: Flag(code))),
            const SizedBox(width: Space.s + Space.xs),
            Text(code.isEmpty ? l.languageSystem : names[code] ?? code),
          ],
        );
    final dropdown = DropdownButton<String>(
      value: selected,
      isDense: true,
      isExpanded: expanded,
      borderRadius: BorderRadius.circular(8),
      // '' stands for the system language.
      items: [
        for (final code in ['', for (final locale in AppLocalizations.supportedLocales) locale.languageCode])
          DropdownMenuItem(value: code, child: item(code)),
      ],
      onChanged: (code) {
        if (code != null) notifier.setLocale(code.isEmpty ? null : Locale(code));
      },
    );
    final hidden = DropdownButtonHideUnderline(child: dropdown);
    if (!expanded) {
      return Semantics(label: l.settingsLanguage, child: hidden);
    }
    return InputDecorator(
      decoration: InputDecoration(
        labelText: l.settingsLanguage,
        contentPadding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: Space.m),
      ),
      child: hidden,
    );
  }
}

/// A small flag, painted (Windows shows flag emoji as two letters): the
/// Union flag for English, the German flag for German, a screen for the
/// system language.
class Flag extends StatelessWidget {
  const Flag(this.languageCode, {super.key});

  final String languageCode;

  static const width = 24.0;
  static const height = 16.0;

  @override
  Widget build(BuildContext context) {
    final painter = switch (languageCode) {
      'en' => const _UnionFlagPainter(),
      'de' => const _GermanFlagPainter(),
      _ => null,
    };
    if (painter == null) {
      return Icon(Icons.computer_outlined, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant);
    }
    final edge = Theme.of(context).colorScheme.outlineVariant;
    return ExcludeSemantics(
      child: Container(
        width: width,
        height: height,
        foregroundDecoration: BoxDecoration(
          border: Border.all(color: edge, width: 0.5),
          borderRadius: BorderRadius.circular(2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: CustomPaint(painter: painter, size: const Size(width, height)),
        ),
      ),
    );
  }
}

class _GermanFlagPainter extends CustomPainter {
  const _GermanFlagPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final third = size.height / 3;
    for (final (i, color) in const [Color(0xFF000000), Color(0xFFDD0000), Color(0xFFFFCE00)].indexed) {
      canvas.drawRect(Rect.fromLTWH(0, third * i, size.width, third + 0.5), Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// The Union flag, simplified for its size: the red diagonals are centred,
/// not counterchanged.
class _UnionFlagPainter extends CustomPainter {
  const _UnionFlagPainter();

  static const _blue = Color(0xFF012169);
  static const _red = Color(0xFFC8102E);
  static const _white = Color(0xFFFFFFFF);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // Proportions of the 30 × 60 flag, scaled by height.
    final unit = h / 30;
    canvas.drawRect(Offset.zero & size, Paint()..color = _blue);

    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..strokeWidth = width
      ..style = PaintingStyle.stroke;
    for (final (from, to) in [(Offset.zero, Offset(w, h)), (Offset(w, 0), Offset(0, h))]) {
      canvas.drawLine(from, to, stroke(_white, 6 * unit));
      canvas.drawLine(from, to, stroke(_red, 2 * unit));
    }
    final centre = Offset(w / 2, h / 2);
    canvas.drawRect(Rect.fromCenter(center: centre, width: w, height: 10 * unit), Paint()..color = _white);
    canvas.drawRect(Rect.fromCenter(center: centre, width: 10 * unit, height: h), Paint()..color = _white);
    canvas.drawRect(Rect.fromCenter(center: centre, width: w, height: 6 * unit), Paint()..color = _red);
    canvas.drawRect(Rect.fromCenter(center: centre, width: 6 * unit, height: h), Paint()..color = _red);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
