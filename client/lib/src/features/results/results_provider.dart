import 'package:fixnum/fixnum.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../api/api_client.dart';
import '../../connection/live_notifier.dart';
import '../../domain/results.dart';
import '../../generated/tempo/v1/api.pb.dart';
import '../../generated/tempo/v1/events.pb.dart';
import '../../generated/tempo/v1/result.pb.dart';

/// Results of one competition.
@immutable
class CompetitionResults {
  const CompetitionResults(this.all);

  final ResultMap all;

  Result? of(Int64 disciplineId, Int64 participantId) => all[(disciplineId, participantId)];

  /// True if [participantId] has a result in [disciplineId]. Such a swimmer
  /// cannot be unregistered from it.
  bool has(Int64 participantId, Int64 disciplineId) => all.containsKey((disciplineId, participantId));

  /// Discipline of the most recently entered result, or null if there is none.
  Int64? get latestDisciplineId => latest()?.disciplineId;

  /// The most recently entered result, of [disciplineId] if given.
  Result? latest([Int64? disciplineId]) {
    Result? latest;
    for (final r in all.values) {
      if (disciplineId != null && r.disciplineId != disciplineId) continue;
      if (latest == null || r.revision > latest.revision) latest = r;
    }
    return latest;
  }
}

/// Results of one competition, kept live.
final resultsProvider =
    AsyncNotifierProvider.autoDispose.family<ResultsNotifier, CompetitionResults, Int64>(ResultsNotifier.new);

class ResultsNotifier extends LiveNotifier<CompetitionResults> {
  ResultsNotifier(this.competitionId);

  final Int64 competitionId;

  @override
  Future<CompetitionResults> load(ApiClient api) async {
    final list = await api.listResults(competitionId);
    return CompetitionResults({for (final r in list) (r.disciplineId, r.participantId): r});
  }

  @override
  CompetitionResults apply(CompetitionResults current, Event event) {
    switch (event.whichPayload()) {
      case Event_Payload.resultChanged:
        return _with(current, event.resultChanged.result);
      case Event_Payload.resultDeleted:
        final deleted = event.resultDeleted;
        if (deleted.competitionId != competitionId) return current;
        final existing = current.of(deleted.disciplineId, deleted.participantId);
        // Entered again in the meantime: the older deletion does not apply.
        if (existing == null || existing.revision > event.revision) return current;
        return _without(current, deleted.disciplineId, deleted.participantId);
      default:
        return current;
    }
  }

  // --- Mutations ---

  Future<void> enter(Int64 disciplineId, Int64 participantId, ResultEntry entry, {String dsqReason = ''}) async {
    final result = await api.setResult(disciplineId, participantId,
        SetResultRequest(status: entry.status, timeMs: entry.timeMs, dsqReason: dsqReason));
    applyLocal((s) => _with(s, result));
  }

  Future<void> clear(Int64 disciplineId, Int64 participantId) async {
    await api.deleteResult(disciplineId, participantId);
    applyLocal((s) => _without(s, disciplineId, participantId));
  }

  // --- Helpers ---

  CompetitionResults _with(CompetitionResults s, Result r) {
    if (r.competitionId != competitionId) return s;
    final existing = s.of(r.disciplineId, r.participantId);
    if (existing != null && existing.revision >= r.revision) return s;
    return CompetitionResults({...s.all, (r.disciplineId, r.participantId): r});
  }

  CompetitionResults _without(CompetitionResults s, Int64 disciplineId, Int64 participantId) =>
      CompetitionResults({...s.all}..remove((disciplineId, participantId)));
}
