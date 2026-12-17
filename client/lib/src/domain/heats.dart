import 'package:fixnum/fixnum.dart';

import '../generated/tempo/v1/competition.pb.dart';
import '../generated/tempo/v1/heat.pb.dart';
import '../generated/tempo/v1/participant.pb.dart';
import '../l10n/app_localizations.dart';
import 'participants.dart';

// Heat rules and the edits of the heats tab. Same rules as the server
// (server/src/domain/heats.cpp). All functions return new lists; the input
// heats are not changed.

/// Lanes from the center outwards, e.g. 8 lanes: 4 5 3 6 2 7 1 8.
List<int> laneOrder(int laneCount) {
  int distance(int lane) => (2 * lane - laneCount - 1).abs();
  return [for (var lane = 1; lane <= laneCount; lane++) lane]
    ..sort((a, b) => distance(a) != distance(b) ? distance(a).compareTo(distance(b)) : a.compareTo(b));
}

/// Running order of categories: age group ascending, female before male.
int compareCategories(Category a, Category b) {
  if (a.ageGroupIndex != b.ageGroupIndex) return a.ageGroupIndex.compareTo(b.ageGroupIndex);
  int rank(Gender g) => g == Gender.GENDER_FEMALE ? 0 : 1;
  return rank(a.gender).compareTo(rank(b.gender));
}

/// [participants] by category, in running order; those without one (null) last.
Map<Category?, List<Participant>> groupByCategory(Competition competition, Iterable<Participant> participants) {
  final groups = <Category?, List<Participant>>{};
  for (final p in participants) {
    groups.putIfAbsent(categoryOf(competition, p), () => []).add(p);
  }
  final categories = groups.keys.toList()
    ..sort((a, b) => a == null ? 1 : (b == null ? -1 : compareCategories(a, b)));
  return {for (final c in categories) c: groups[c]!};
}

/// The category of [heat] in [competition].
Category heatCategory(Competition competition, Heat heat) {
  final groups = competition.ageGroups;
  final group = heat.ageGroupIndex < groups.length ? groups[heat.ageGroupIndex] : AgeGroup();
  return Category(heat.ageGroupIndex, group, heat.gender);
}

bool heatHasCategory(Heat heat, Category category) =>
    heat.ageGroupIndex == category.ageGroupIndex && heat.gender == category.gender;

/// Where [participantId] swims, or null if they are in no heat.
({int heat, int lane})? findSwimmer(List<Heat> heats, Int64 participantId) {
  for (var h = 0; h < heats.length; h++) {
    for (final entry in heats[h].lanes) {
      if (entry.participantId == participantId) return (heat: h, lane: entry.lane);
    }
  }
  return null;
}

/// The swimmer in [lane] of [heat], or null if the lane is free.
Int64? swimmerInLane(Heat heat, int lane) => heat.lanes.where((e) => e.lane == lane).firstOrNull?.participantId;

/// Swimmers of [registered] that are in no heat, in the order given.
List<Participant> unassignedSwimmers(List<Heat> heats, Iterable<Participant> registered) {
  final assigned = {for (final h in heats) for (final e in h.lanes) e.participantId};
  return registered.where((p) => !assigned.contains(p.id)).toList();
}

/// Moves [participantId] into [lane] of heat [heatIndex]. A swimmer already
/// in that lane swaps places with them, or becomes unassigned if
/// [participantId] came from the unassigned list. The caller checks that the
/// heat's category fits.
List<Heat> placeSwimmer(List<Heat> heats, Int64 participantId, {required int heatIndex, required int lane}) {
  final source = findSwimmer(heats, participantId);
  if (source != null && source.heat == heatIndex && source.lane == lane) return heats;
  final occupant = swimmerInLane(heats[heatIndex], lane);
  final result = [for (final h in heats) h.deepCopy()];

  void clear(int h, int lane) => result[h].lanes.removeWhere((e) => e.lane == lane);
  void put(int h, int lane, Int64 id) {
    result[h].lanes
      ..add(LaneAssignment(lane: lane, participantId: id))
      ..sort((a, b) => a.lane.compareTo(b.lane));
  }

  if (source != null) clear(source.heat, source.lane);
  clear(heatIndex, lane);
  if (occupant != null && source != null) put(source.heat, source.lane, occupant);
  put(heatIndex, lane, participantId);
  return result;
}

/// Takes [participantId] out of their heat (they become unassigned).
List<Heat> removeSwimmer(List<Heat> heats, Int64 participantId) => [
      for (final h in heats)
        h.lanes.any((e) => e.participantId == participantId)
            ? (h.deepCopy()..lanes.removeWhere((e) => e.participantId == participantId))
            : h,
    ];

/// Adds an empty heat for [category] after the last heat of that category,
/// or where the category belongs in the running order.
List<Heat> addHeat(List<Heat> heats, Category category) {
  final heat = Heat(ageGroupIndex: category.ageGroupIndex, gender: category.gender);
  var index = heats.lastIndexWhere((h) => heatHasCategory(h, category)) + 1;
  if (index == 0) {
    index = heats.indexWhere((h) => compareCategories(Category(h.ageGroupIndex, AgeGroup(), h.gender), category) > 0);
    if (index < 0) index = heats.length;
  }
  return _renumbered([...heats]..insert(index, heat));
}

/// Removes heat [index]; only meant for empty heats.
List<Heat> removeHeat(List<Heat> heats, int index) => _renumbered([...heats]..removeAt(index));

List<Heat> _renumbered(List<Heat> heats) => [
      for (var i = 0; i < heats.length; i++) heats[i].number == i + 1 ? heats[i] : (heats[i].deepCopy()..number = i + 1),
    ];

/// How many swimmers would lose their lane if the setup were as given: the
/// competition's age groups and date, the disciplines' lane counts, the
/// participants' registrations and categories. The same rule as the server's
/// `pruneHeats`, which removes these lanes. [heatsOf] are the heats as they
/// are now.
int lanesLost({
  required Competition competition,
  required List<Discipline> disciplines,
  required Iterable<Participant> participants,
  required List<Heat> Function(Int64 disciplineId) heatsOf,
}) {
  final groupCount = competition.ageGroups.isEmpty ? 1 : competition.ageGroups.length;
  var lost = 0;
  for (final discipline in disciplines) {
    final categories = {
      for (final p in participants)
        if (p.disciplineIds.contains(discipline.id)) p.id: categoryOf(competition, p),
    };
    for (final heat in heatsOf(discipline.id)) {
      for (final entry in heat.lanes) {
        final category = categories[entry.participantId];
        final fits = heat.ageGroupIndex < groupCount &&
            entry.lane <= discipline.laneCount &&
            category != null &&
            heatHasCategory(heat, category);
        if (!fits) lost++;
      }
    }
  }
  return lost;
}

/// Swimmers with a time whose time a change of the setup would put at stake:
/// they would be deleted, unregistered from the discipline, moved to another
/// category or lose their lane to a lower lane count. The server refuses such a
/// change (times are never lost, requirements §4.5).
///
/// [before] and [participants] are as they are now; [after], [changes] (id →
/// the participant as they would be, null: deleted; the others stay) and
/// [disciplines] (a deleted one missing) as they would be. [heatsOf] are the
/// heats as they are now. Returns the participants, each once.
List<Participant> timesAtStake({
  required Competition before,
  Competition? after,
  required Iterable<Participant> participants,
  Map<Int64, Participant?> changes = const {},
  required List<Discipline> disciplines,
  required List<Heat> Function(Int64 disciplineId) heatsOf,
  required bool Function(Int64 participantId, Int64 disciplineId) hasTime,
}) {
  final changedCompetition = after ?? before;
  final byId = {for (final d in disciplines) d.id: d};
  final result = <Participant>[];
  for (final p in participants) {
    final changed = changes.containsKey(p.id) ? changes[p.id] : p;
    final stake = p.disciplineIds.where((d) => hasTime(p.id, d)).any((disciplineId) {
      final discipline = byId[disciplineId];
      if (changed == null || discipline == null || !changed.disciplineIds.contains(disciplineId)) return true;
      if (categoryOf(before, p) != categoryOf(changedCompetition, changed)) return true;
      final lane = findSwimmer(heatsOf(disciplineId), p.id)?.lane;
      return lane != null && lane > discipline.laneCount;
    });
    if (stake) result.add(p);
  }
  return result;
}

/// Swimmers with a time in the discipline who have a lane in [before] but
/// none in [after]. The same rule as the server's `requireTimedLanesKept`.
List<Int64> timedLanesLost(List<Heat> before, List<Heat> after, bool Function(Int64 participantId) hasTime) {
  final kept = {for (final h in after) for (final e in h.lanes) e.participantId};
  return [
    for (final h in before)
      for (final e in h.lanes)
        if (hasTime(e.participantId) && !kept.contains(e.participantId)) e.participantId,
  ];
}

/// Checks heats before they are sent (SetHeatsRequest). [registered] maps
/// every participant registered for the discipline to their category (null:
/// no category). Returns an error message or null.
String? validateHeats(
  AppLocalizations l,
  List<Heat> heats, {
  required int laneCount,
  required int ageGroupCount,
  required Map<Int64, Category?> registered,
}) {
  final groupCount = ageGroupCount < 1 ? 1 : ageGroupCount;
  final seen = <Int64>{};
  for (var h = 0; h < heats.length; h++) {
    final heat = heats[h];
    final number = h + 1;
    if (heat.ageGroupIndex < 0 ||
        heat.ageGroupIndex >= groupCount ||
        !selectableGenders.contains(heat.gender)) {
      return l.errorHeatCategory(number);
    }
    final lanes = <int>{};
    for (final entry in heat.lanes) {
      if (entry.lane < 1 || entry.lane > laneCount) return l.errorHeatLaneRange(number, entry.lane, laneCount);
      if (!lanes.add(entry.lane)) return l.errorHeatLaneTwice(number, entry.lane);
      if (!registered.containsKey(entry.participantId)) return l.errorHeatNotRegistered(number);
      if (!seen.add(entry.participantId)) return l.errorHeatSwimmerTwice(number);
      final category = registered[entry.participantId];
      if (category == null || !heatHasCategory(heat, category)) return l.errorHeatCategory(number);
    }
  }
  return null;
}
