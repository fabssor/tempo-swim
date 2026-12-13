import 'package:fixnum/fixnum.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../api/api_client.dart';
import '../../connection/live_notifier.dart';
import '../../generated/tempo/v1/api.pb.dart';
import '../../generated/tempo/v1/competition.pb.dart';
import '../../generated/tempo/v1/events.pb.dart';

/// One competition with its disciplines.
@immutable
class CompetitionSetup {
  const CompetitionSetup({required this.competition, required this.disciplines, this.deleted = false});

  final Competition competition;

  /// In running order.
  final List<Discipline> disciplines;

  /// Set when another client deleted the competition while it was open.
  final bool deleted;

  CompetitionSetup copyWith({Competition? competition, List<Discipline>? disciplines, bool? deleted}) =>
      CompetitionSetup(
        competition: competition ?? this.competition,
        disciplines: disciplines ?? this.disciplines,
        deleted: deleted ?? this.deleted,
      );
}

/// Setup of one competition, kept live.
final competitionProvider = AsyncNotifierProvider.autoDispose
    .family<CompetitionNotifier, CompetitionSetup, Int64>(CompetitionNotifier.new);

class CompetitionNotifier extends LiveNotifier<CompetitionSetup> {
  CompetitionNotifier(this.competitionId);

  final Int64 competitionId;

  @override
  Future<CompetitionSetup> load(ApiClient api) async {
    final details = await api.getCompetition(competitionId);
    return CompetitionSetup(competition: details.competition, disciplines: details.disciplines);
  }

  @override
  CompetitionSetup apply(CompetitionSetup current, Event event) {
    switch (event.whichPayload()) {
      case Event_Payload.competitionChanged:
        return _withCompetition(current, event.competitionChanged.competition);
      case Event_Payload.competitionDeleted:
        return event.competitionDeleted.competitionId == competitionId && !current.deleted
            ? current.copyWith(deleted: true)
            : current;
      case Event_Payload.disciplineChanged:
        return _withDiscipline(current, event.disciplineChanged.discipline);
      case Event_Payload.disciplineDeleted:
        final deleted = event.disciplineDeleted;
        if (deleted.competitionId != competitionId) return current;
        return _withoutDiscipline(current, deleted.disciplineId);
      case Event_Payload.disciplinesReordered:
        final reordered = event.disciplinesReordered;
        if (reordered.competitionId != competitionId ||
            listEquals(reordered.disciplineIds, [for (final d in current.disciplines) d.id])) {
          return current;
        }
        return current.copyWith(disciplines: _ordered(current.disciplines, reordered.disciplineIds));
      default:
        return current;
    }
  }

  // --- Mutations. The server's answer is applied right away; the matching
  // live event arrives shortly after and is ignored as already applied. ---

  Future<void> updateDetails({required String name, required String date, required String location}) async {
    final updated = await api.updateCompetition(
        competitionId, UpdateCompetitionRequest(name: name, date: date, location: location));
    applyLocal((s) => _withCompetition(s, updated));
  }

  Future<void> delete() => api.deleteCompetition(competitionId);

  Future<void> setAgeGroups(List<AgeGroup> groups) async {
    final updated = await api.setAgeGroups(competitionId, groups);
    applyLocal((s) => _withCompetition(s, updated));
  }

  Future<void> addDiscipline({required int distanceM, required Stroke stroke, required int laneCount}) async {
    final created = await api.createDiscipline(competitionId,
        CreateDisciplineRequest(distanceM: distanceM, stroke: stroke, laneCount: laneCount));
    applyLocal((s) => _withDiscipline(s, created));
  }

  Future<void> updateDiscipline(Int64 disciplineId,
      {required int distanceM, required Stroke stroke, required int laneCount}) async {
    final updated = await api.updateDiscipline(disciplineId,
        UpdateDisciplineRequest(distanceM: distanceM, stroke: stroke, laneCount: laneCount));
    applyLocal((s) => _withDiscipline(s, updated));
  }

  Future<void> deleteDiscipline(Int64 disciplineId) async {
    await api.deleteDiscipline(disciplineId);
    applyLocal((s) => _withoutDiscipline(s, disciplineId));
  }

  /// Moves a discipline in the running order. Shown immediately; reverted
  /// (by reloading) if the server rejects it.
  Future<void> moveDiscipline(int oldIndex, int newIndex) async {
    final current = state.value;
    if (current == null) return;
    final ids = current.disciplines.map((d) => d.id).toList();
    ids.insert(newIndex, ids.removeAt(oldIndex));
    applyLocal((s) => s.copyWith(disciplines: _ordered(s.disciplines, ids)));
    try {
      await api.setDisciplineOrder(competitionId, ids);
    } catch (_) {
      ref.invalidateSelf();
      rethrow;
    }
  }

  // --- Helpers ---

  CompetitionSetup _withCompetition(CompetitionSetup s, Competition c) {
    if (c.id != competitionId || c.revision <= s.competition.revision) return s;
    return s.copyWith(competition: c);
  }

  CompetitionSetup _withDiscipline(CompetitionSetup s, Discipline d) {
    if (d.competitionId != competitionId) return s;
    final existing = s.disciplines.where((x) => x.id == d.id).firstOrNull;
    if (existing != null && existing.revision >= d.revision) return s;
    final list = [...s.disciplines.where((x) => x.id != d.id), d]
      ..sort((a, b) => a.position.compareTo(b.position));
    return s.copyWith(disciplines: list);
  }

  CompetitionSetup _withoutDiscipline(CompetitionSetup s, Int64 disciplineId) {
    if (!s.disciplines.any((d) => d.id == disciplineId)) return s;
    return s.copyWith(disciplines: _renumber(s.disciplines.where((d) => d.id != disciplineId)));
  }

  static List<Discipline> _ordered(List<Discipline> disciplines, List<Int64> ids) {
    final byId = {for (final d in disciplines) d.id: d};
    return _renumber(ids.map((id) => byId[id]).nonNulls);
  }

  /// Copies the disciplines with positions 0..n-1 in iteration order.
  static List<Discipline> _renumber(Iterable<Discipline> disciplines) {
    var i = 0;
    return [
      for (final d in disciplines) d.deepCopy()..position = i++,
    ];
  }
}
