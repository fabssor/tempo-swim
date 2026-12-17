import '../generated/tempo/v1/competition.pb.dart';
import '../l10n/app_localizations.dart';

/// Strokes that can be selected (without the "unspecified" placeholder).
const selectableStrokes = [
  Stroke.STROKE_FREESTYLE,
  Stroke.STROKE_BACKSTROKE,
  Stroke.STROKE_BREASTSTROKE,
  Stroke.STROKE_BUTTERFLY,
  Stroke.STROKE_MEDLEY,
];

/// Distances offered in the discipline dialog.
const commonDistances = [25, 50, 100, 200, 400, 800, 1500];

const defaultLaneCount = 6;
const maxLaneCount = 20;

String strokeLabel(AppLocalizations l, Stroke stroke) => switch (stroke) {
      Stroke.STROKE_FREESTYLE => l.strokeFreestyle,
      Stroke.STROKE_BACKSTROKE => l.strokeBackstroke,
      Stroke.STROKE_BREASTSTROKE => l.strokeBreaststroke,
      Stroke.STROKE_BUTTERFLY => l.strokeButterfly,
      Stroke.STROKE_MEDLEY => l.strokeMedley,
      _ => l.strokeUnknown,
    };

/// E.g. "50 m Freestyle".
String disciplineName(AppLocalizations l, Discipline d) => l.disciplineName(d.distanceM, strokeLabel(l, d.stroke));

/// E.g. "50 Free", for column headings.
String disciplineShortName(AppLocalizations l, Discipline d) => l.disciplineShort(
    d.distanceM,
    switch (d.stroke) {
      Stroke.STROKE_FREESTYLE => l.strokeShortFreestyle,
      Stroke.STROKE_BACKSTROKE => l.strokeShortBackstroke,
      Stroke.STROKE_BREASTSTROKE => l.strokeShortBreaststroke,
      Stroke.STROKE_BUTTERFLY => l.strokeShortButterfly,
      Stroke.STROKE_MEDLEY => l.strokeShortMedley,
      _ => '?',
    });
