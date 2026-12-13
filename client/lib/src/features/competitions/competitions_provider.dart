import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../api/api_client.dart';
import '../../connection/live_notifier.dart';
import '../../generated/tempo/v1/api.pb.dart';
import '../../generated/tempo/v1/competition.pb.dart';
import '../../generated/tempo/v1/events.pb.dart';

/// All competitions on the server, newest first, kept live.
final competitionsProvider =
    AsyncNotifierProvider.autoDispose<CompetitionsNotifier, List<Competition>>(
        CompetitionsNotifier.new);

class CompetitionsNotifier extends LiveNotifier<List<Competition>> {
  @override
  Future<List<Competition>> load(ApiClient api) async => _sorted(await api.listCompetitions());

  @override
  List<Competition> apply(List<Competition> current, Event event) {
    if (event.hasCompetitionChanged()) return _upsert(current, event.competitionChanged.competition);
    if (event.hasCompetitionDeleted()) {
      final id = event.competitionDeleted.competitionId;
      if (!current.any((c) => c.id == id)) return current;
      return current.where((c) => c.id != id).toList();
    }
    return current;
  }

  Future<Competition> create({required String name, String date = '', String location = ''}) async {
    final created = await api.createCompetition(
        CreateCompetitionRequest(name: name, date: date, location: location));
    applyLocal((current) => _upsert(current, created));
    return created;
  }

  Future<void> updateDetails(Int64 id,
      {required String name, required String date, required String location}) async {
    final updated = await api.updateCompetition(
        id, UpdateCompetitionRequest(name: name, date: date, location: location));
    // Not added again if another device has deleted it in the meantime.
    applyLocal((current) => current.any((c) => c.id == id) ? _upsert(current, updated) : current);
  }

  Future<void> delete(Int64 id) async {
    await api.deleteCompetition(id);
    applyLocal((current) => current.where((c) => c.id != id).toList());
  }

  static List<Competition> _upsert(List<Competition> current, Competition competition) {
    final existing = current.where((c) => c.id == competition.id).firstOrNull;
    if (existing != null && existing.revision >= competition.revision) return current;
    return _sorted([...current.where((c) => c.id != competition.id), competition]);
  }

  static List<Competition> _sorted(List<Competition> list) => list
    ..sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      return byDate != 0 ? byDate : b.id.compareTo(a.id);
    });
}
