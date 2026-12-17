import 'package:material_ui/material_ui.dart';

import '../domain/results.dart';
import '../generated/tempo/v1/result.pb.dart';
import '../theme/app_theme.dart';

/// How a [TimeText] is coloured.
enum TimeTone {
  /// A time that counts.
  normal,

  /// No time: nothing entered, DNS, DNF.
  muted,

  /// DSQ.
  problem,
}

/// A time, a gap ("+0.45"), a total or a status word (DNS, DNF, DSQ), set the
/// same way everywhere: Barlow Condensed 600 with tabular figures, right
/// aligned, so that times line up in columns. The time entry field uses
/// [TimeText.style] too.
class TimeText extends StatelessWidget {
  const TimeText(this.text, {super.key, this.size = operatorSize, this.tone = TimeTone.normal, this.color});

  /// [ms] as m:ss.hh.
  TimeText.ms(int ms, {Key? key, double size = operatorSize, Color? color})
      : this(formatTime(ms), key: key, size: size, color: color);

  /// A result: the time, or the status word; DNS and DNF muted, DSQ in red.
  /// Null (nothing entered) is a muted dash.
  TimeText.result(Result? result, {Key? key, double size = operatorSize})
      : this(result == null ? '–' : resultText(result), key: key, size: size, tone: toneOf(result));

  /// Times on operator screens (time entry, results).
  static const operatorSize = 21.0;

  /// Gaps and running totals next to or under a time.
  static const smallSize = 16.0;

  final String text;
  final double size;
  final TimeTone tone;

  /// Overrides the colour of [tone].
  final Color? color;

  static TimeTone toneOf(Result? result) => switch (result?.status) {
        ResultStatus.RESULT_STATUS_OK => TimeTone.normal,
        ResultStatus.RESULT_STATUS_DSQ => TimeTone.problem,
        _ => TimeTone.muted,
      };

  static TextStyle style(BuildContext context, {double size = operatorSize, TimeTone tone = TimeTone.normal, Color? color}) {
    final scheme = Theme.of(context).colorScheme;
    return TextStyle(
      fontFamily: AppTheme.condensedFont,
      fontWeight: FontWeight.w600,
      fontSize: size,
      height: 1.2,
      letterSpacing: 0,
      fontFeatures: tabularFigures,
      color: color ??
          switch (tone) {
            TimeTone.normal => scheme.onSurface,
            TimeTone.muted => scheme.onSurfaceVariant,
            TimeTone.problem => scheme.error,
          },
    );
  }

  @override
  Widget build(BuildContext context) => Text(text,
      maxLines: 1, softWrap: false, textAlign: TextAlign.end, style: style(context, size: size, tone: tone, color: color));
}
