import 'package:fixnum/fixnum.dart';
import 'package:flutter/foundation.dart' show immutable;

import '../generated/tempo/v1/competition.pb.dart';
import '../generated/tempo/v1/heat.pb.dart';
import '../generated/tempo/v1/participant.pb.dart';
import '../generated/tempo/v1/result.pb.dart';
import 'heats.dart';
import 'participants.dart';
import 'results.dart';

// The pages of time entry and the check for mistyped times (requirements §5.5).

/// The [TimeEntryPage.heatNumber] of the swimmers that are in no heat.
const noHeat = 0;

/// Names a page across live changes (its position in the list does not).
typedef TimeEntryKey = ({Int64 disciplineId, int heatNumber});

/// What time entry shows at once: a heat, or the swimmers of a discipline
/// that are in no heat.
@immutable
class TimeEntryPage {
  const TimeEntryPage(this.discipline, this.heat, this.swimmers);

  final Discipline discipline;

  /// Null: the swimmers without a heat.
  final Heat? heat;

  /// By lane in a heat.
  final List<Participant> swimmers;

  int get heatNumber => heat?.number ?? noHeat;
  TimeEntryKey get key => (disciplineId: discipline.id, heatNumber: heatNumber);
}

/// All pages in running order: per discipline its heats, then the swimmers
/// without a heat (everyone registered if there are no heats). A discipline
/// nobody is registered for and that has no heats gets one empty page.
List<TimeEntryPage> timeEntryPages(
  Iterable<Discipline> disciplines,
  List<Heat> Function(Int64 disciplineId) heatsOf,
  List<Participant> Function(Int64 disciplineId) registeredFor,
) {
  final pages = <TimeEntryPage>[];
  for (final discipline in disciplines) {
    final heats = heatsOf(discipline.id);
    final registered = registeredFor(discipline.id);
    final byId = {for (final p in registered) p.id: p};
    for (final heat in heats) {
      final lanes = [...heat.lanes]..sort((a, b) => a.lane.compareTo(b.lane));
      pages.add(TimeEntryPage(discipline, heat, [for (final e in lanes) ?byId[e.participantId]]));
    }
    final unassigned = unassignedSwimmers(heats, registered);
    if (unassigned.isNotEmpty || heats.isEmpty) pages.add(TimeEntryPage(discipline, null, unassigned));
  }
  return pages;
}

/// The page named [key]; if it is gone, the first one of its discipline,
/// else the first one with swimmers. Null only if there are no pages.
TimeEntryPage? findTimeEntryPage(List<TimeEntryPage> pages, TimeEntryKey? key) {
  return pages.where((p) => p.key == key).firstOrNull ??
      pages.where((p) => p.discipline.id == key?.disciplineId).firstOrNull ??
      pages.where((p) => p.swimmers.isNotEmpty).firstOrNull ??
      pages.firstOrNull;
}

/// The next page with swimmers after [current] ([step] 1), or the one before
/// it ([step] -1). Null at either end.
TimeEntryPage? adjacentTimeEntryPage(List<TimeEntryPage> pages, TimeEntryPage current, int step) {
  for (var i = pages.indexWhere((p) => p.key == current.key) + step; i >= 0 && i < pages.length; i += step) {
    if (pages[i].swimmers.isNotEmpty) return pages[i];
  }
  return null;
}

/// The heats still to swim, following the time entry: those after the last
/// heat with a result, in running order (requirements §5.7). All heats while
/// none has a result. [hasResult] tells whether a swimmer has a result in a
/// discipline.
List<TimeEntryPage> upcomingHeats(
  List<TimeEntryPage> pages,
  bool Function(Int64 participantId, Int64 disciplineId) hasResult,
) {
  final heats = [
    for (final p in pages)
      if (p.heat != null && p.swimmers.isNotEmpty) p,
  ];
  final last = heats.lastIndexWhere((p) => p.swimmers.any((s) => hasResult(s.id, p.discipline.id)));
  return heats.sublist(last + 1);
}

/// The page on which [participantId] swims [disciplineId]: their heat, or the
/// swimmers without one. Null if they are not registered for it.
TimeEntryPage? pageOf(List<TimeEntryPage> pages, Int64 disciplineId, Int64 participantId) => pages
    .where((p) => p.discipline.id == disciplineId && p.swimmers.any((s) => s.id == participantId))
    .firstOrNull;

/// With fewer times to compare with, nothing counts as unlikely.
const minTimesToCompare = 2;

/// The median of [others] if [timeMs] is less than half or more than twice of
/// it, which one missing or extra digit easily causes. Null if the time looks
/// plausible or there are fewer than [minTimesToCompare] others.
int? unlikelyAgainst(int timeMs, List<int> others) {
  if (others.length < minTimesToCompare) return null;
  final sorted = [...others]..sort();
  final middle = sorted.length ~/ 2;
  final median = sorted.length.isOdd ? sorted[middle] : (sorted[middle - 1] + sorted[middle]) ~/ 2;
  return 2 * timeMs < median || timeMs > 2 * median ? median : null;
}

/// The times [participant]'s time in [disciplineId] is compared with: those of
/// everyone else in the same category.
List<int> comparableTimes(
  Competition competition,
  Int64 disciplineId,
  Participant participant,
  Iterable<Participant> participants,
  ResultMap results,
) {
  final category = categoryOf(competition, participant);
  return [
    for (final p in participants)
      if (p.id != participant.id && categoryOf(competition, p) == category)
        if (results[(disciplineId, p.id)] case final r? when r.status == ResultStatus.RESULT_STATUS_OK) r.timeMs,
  ];
}
