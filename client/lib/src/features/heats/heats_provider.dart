import 'package:fixnum/fixnum.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../api/api_client.dart';
import '../../connection/live_notifier.dart';
import '../../generated/tempo/v1/events.pb.dart';
import '../../generated/tempo/v1/heat.pb.dart';

/// Heats of all disciplines of one competition.
@immutable
class CompetitionHeats {
  const CompetitionHeats(this.byDiscipline);

  final Map<Int64, DisciplineHeats> byDiscipline;

  /// Heats of [disciplineId] in running order; empty if not seeded.
  List<Heat> of(Int64 disciplineId) => byDiscipline[disciplineId]?.heats ?? const [];

  /// True once any discipline has heats.
  bool get any => byDiscipline.values.any((d) => d.heats.isNotEmpty);

  /// True if [participantId] has a lane in [disciplineId]. Such a swimmer
  /// cannot be unregistered from it.
  bool isAssigned(Int64 participantId, Int64 disciplineId) =>
      of(disciplineId).any((h) => h.lanes.any((e) => e.participantId == participantId));

  CompetitionHeats withDiscipline(DisciplineHeats heats) => CompetitionHeats({...byDiscipline, heats.disciplineId: heats});
}

/// Heats of one competition, kept live.
final heatsProvider =
    AsyncNotifierProvider.autoDispose.family<HeatsNotifier, CompetitionHeats, Int64>(HeatsNotifier.new);

class HeatsNotifier extends LiveNotifier<CompetitionHeats> {
  HeatsNotifier(this.competitionId);

  final Int64 competitionId;

  @override
  Future<CompetitionHeats> load(ApiClient api) async {
    final list = await api.listHeats(competitionId);
    return CompetitionHeats({for (final d in list) d.disciplineId: d});
  }

  @override
  CompetitionHeats apply(CompetitionHeats current, Event event) {
    // Heats that the change rewrote on the side (a swimmer was deleted, ...).
    var heats = current;
    for (final changed in event.heats) {
      heats = _withHeats(heats, changed);
    }
    switch (event.whichPayload()) {
      case Event_Payload.heatsChanged:
        return _withHeats(heats, event.heatsChanged.heats);
      case Event_Payload.disciplineDeleted:
        final deleted = event.disciplineDeleted;
        if (deleted.competitionId != competitionId || !heats.byDiscipline.containsKey(deleted.disciplineId)) {
          return heats;
        }
        return CompetitionHeats({...heats.byDiscipline}..remove(deleted.disciplineId));
      default:
        return heats;
    }
  }

  // --- Mutations ---

  /// Replaces the discipline's heats with a random seeding.
  Future<void> seed(Int64 disciplineId) async {
    final heats = await api.seedHeats(disciplineId);
    applyLocal((s) => _withHeats(s, heats));
  }

  /// Replaces the discipline's heats (manual edit). Shown immediately;
  /// reverted (by reloading) if the server rejects it.
  Future<void> set(Int64 disciplineId, List<Heat> heats) async {
    final current = state.value?.byDiscipline[disciplineId];
    applyLocal((s) => s.withDiscipline(DisciplineHeats(
          disciplineId: disciplineId,
          competitionId: competitionId,
          heats: heats,
          revision: current?.revision,
        )));
    try {
      final saved = await api.setHeats(disciplineId, heats);
      applyLocal((s) => _withHeats(s, saved, force: true));
    } catch (_) {
      ref.invalidateSelf();
      rethrow;
    }
  }

  Future<void> clear(Int64 disciplineId) => set(disciplineId, const []);

  /// Clears the heats of every discipline that has some. One request per
  /// discipline.
  Future<void> clearAll() async {
    final seeded = state.value?.byDiscipline.values.where((d) => d.heats.isNotEmpty).map((d) => d.disciplineId).toList();
    for (final id in seeded ?? const <Int64>[]) {
      await clear(id);
    }
  }

  // --- Helpers ---

  /// [force]: replace even with the same revision (after an optimistic
  /// local edit that kept the old revision).
  CompetitionHeats _withHeats(CompetitionHeats s, DisciplineHeats heats, {bool force = false}) {
    if (heats.competitionId != competitionId) return s;
    final existing = s.byDiscipline[heats.disciplineId];
    if (existing != null && existing.revision > heats.revision) return s;
    if (existing != null && existing.revision == heats.revision && !force) return s;
    return s.withDiscipline(heats);
  }
}
