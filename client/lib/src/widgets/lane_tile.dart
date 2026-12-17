import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// A lane number as on a starting block: white Barlow Condensed 700 on Lane
/// line, in a square. The strongest element of every row that has a lane
/// (time entry, heats, the scoreboard's next heats). Screen readers get the
/// lane from the row, so the tile itself is not announced.
class LaneTile extends StatelessWidget {
  const LaneTile(this.lane, {super.key, this.size = 32});

  final int lane;

  /// Side of the square; the number takes three quarters of it.
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.statusColors;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: colors.laneTile, borderRadius: BorderRadius.circular(size / 8)),
        child: Text(
          '$lane',
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontFamily: AppTheme.condensedFont,
            fontWeight: FontWeight.w700,
            fontSize: size * 0.75,
            height: 1,
            letterSpacing: 0,
            fontFeatures: tabularFigures,
            color: colors.onLaneTile,
          ),
        ),
      ),
    );
  }
}
