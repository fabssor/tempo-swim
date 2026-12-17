import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_theme.dart';

/// The name of the app as its mark: set in Barlow Condensed Bold, nothing
/// around it (ui-review 6.1, 6.9).
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 28, this.color});

  final double size;

  /// Defaults to the text colour around it.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final name = context.l10n.appTitle;
    return Semantics(
      label: name,
      excludeSemantics: true,
      child: Text(
        name.toUpperCase(),
        style: TextStyle(
          fontFamily: AppTheme.condensedFont,
          fontWeight: FontWeight.w700,
          fontSize: size,
          height: 1,
          letterSpacing: 0,
          color: color,
        ),
      ),
    );
  }
}
