import 'package:fixnum/fixnum.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../api/api_client.dart';
import '../../connection/live_notifier.dart';
import '../../domain/participants.dart';
import '../../generated/tempo/v1/api.pb.dart';
import '../../generated/tempo/v1/events.pb.dart';
import '../../generated/tempo/v1/participant.pb.dart';

/// Clubs and participants (with their registrations) of one competition.
@immutable
class Roster {
  Roster({required this.clubs, required this.participants});

  /// Sorted by name.
  final List<Club> clubs;

  /// Sorted by last name, first name. `disciplineIds` are in running order as
  /// loaded; after the running order changes they may not be (reordering
  /// does not touch participants). Sort by discipline position for display.
  final List<Participant> participants;

  late final _clubsById = {for (final c in clubs) c.id: c};
  late final _participantsById = {for (final p in participants) p.id: p};

  /// Null for 0 ("no club").
  Club? club(Int64 id) => _clubsById[id];

  Participant? participant(Int64 id) => _participantsById[id];

  /// Those registered for [disciplineId], by name.
  List<Participant> registeredFor(Int64 disciplineId) =>
      participants.where((p) => p.disciplineIds.contains(disciplineId)).toList();

  /// True once anyone is registered for any discipline.
  bool get hasRegistrations => participants.any((p) => p.disciplineIds.isNotEmpty);

  Roster copyWith({List<Club>? clubs, List<Participant>? participants}) =>
      Roster(clubs: clubs ?? this.clubs, participants: participants ?? this.participants);
}

/// Roster of one competition, kept live.
final rosterProvider = AsyncNotifierProvider.autoDispose.family<RosterNotifier, Roster, Int64>(RosterNotifier.new);

class RosterNotifier extends LiveNotifier<Roster> {
  RosterNotifier(this.competitionId);

  final Int64 competitionId;

  @override
  Future<Roster> load(ApiClient api) async {
    // One after the other, so a failure surfaces as the request's own error
    // (not wrapped in a ParallelWaitError).
    final clubs = await api.listClubs(competitionId);
    final participants = await api.listParticipants(competitionId);
    return Roster(clubs: clubs, participants: participants);
  }

  @override
  Roster apply(Roster current, Event event) {
    switch (event.whichPayload()) {
      case Event_Payload.clubChanged:
        return _withClub(current, event.clubChanged.club);
      case Event_Payload.clubDeleted:
        final deleted = event.clubDeleted;
        if (deleted.competitionId != competitionId) return current;
        return _withoutClub(current, deleted.clubId);
      case Event_Payload.participantChanged:
        return _withParticipant(current, event.participantChanged.participant);
      case Event_Payload.participantDeleted:
        final deleted = event.participantDeleted;
        if (deleted.competitionId != competitionId) return current;
        return _withoutParticipant(current, deleted.participantId);
      case Event_Payload.disciplineDeleted:
        final deleted = event.disciplineDeleted;
        if (deleted.competitionId != competitionId) return current;
        return _withoutDiscipline(current, deleted.disciplineId);
      case Event_Payload.participantsImported:
        final imported = event.participantsImported;
        if (imported.competitionId != competitionId) return current;
        return _withImport(current, imported.clubs, imported.participants);
      default:
        return current;
    }
  }

  // --- Mutations. The server's answer is applied right away; the matching
  // live event arrives shortly after and is ignored as already applied. ---

  Future<Club> addClub(String name) async {
    final club = await api.createClub(competitionId, name);
    applyLocal((r) => _withClub(r, club));
    return club;
  }

  Future<void> renameClub(Int64 clubId, String name) async {
    final club = await api.updateClub(clubId, name);
    applyLocal((r) => _withClub(r, club));
  }

  /// Fails while the club has participants.
  Future<void> deleteClub(Int64 clubId) async {
    await api.deleteClub(clubId);
    applyLocal((r) => _withoutClub(r, clubId));
  }

  /// [clubId] 0 means no club. [disciplineIds] registers right away.
  Future<Participant> addParticipant({
    required String firstName,
    required String lastName,
    required int birthYear,
    required Gender gender,
    Int64? clubId,
    List<Int64> disciplineIds = const [],
  }) async {
    final participant = await api.createParticipant(
      competitionId,
      CreateParticipantRequest(
        firstName: firstName,
        lastName: lastName,
        birthYear: birthYear,
        gender: gender,
        clubId: clubId ?? Int64.ZERO,
        disciplineIds: disciplineIds,
      ),
    );
    applyLocal((r) => _withParticipant(r, participant));
    return participant;
  }

  Future<void> updateParticipant(
    Int64 participantId, {
    required String firstName,
    required String lastName,
    required int birthYear,
    required Gender gender,
    Int64? clubId,
  }) async {
    final participant = await api.updateParticipant(
      participantId,
      UpdateParticipantRequest(
        firstName: firstName,
        lastName: lastName,
        birthYear: birthYear,
        gender: gender,
        clubId: clubId ?? Int64.ZERO,
      ),
    );
    applyLocal((r) => _withParticipant(r, participant));
  }

  Future<void> deleteParticipant(Int64 participantId) async {
    await api.deleteParticipant(participantId);
    applyLocal((r) => _withoutParticipant(r, participantId));
  }

  Future<void> setRegistrations(Int64 participantId, List<Int64> disciplineIds) async {
    final participant = await api.setRegistrations(participantId, disciplineIds);
    applyLocal((r) => _withParticipant(r, participant));
  }

  /// Registers or unregisters one participant for one discipline.
  Future<void> setRegistered(Int64 participantId, Int64 disciplineId, {required bool registered}) async {
    final current = state.value?.participant(participantId);
    if (current == null) return;
    final ids = [...current.disciplineIds.where((id) => id != disciplineId), if (registered) disciplineId];
    await setRegistrations(participantId, ids);
  }

  /// Copies participants from [sourceCompetitionId] (all if
  /// [participantIds] is empty). Returns how many were added and skipped.
  Future<({int added, int skipped})> importFrom(
    Int64 sourceCompetitionId, {
    List<Int64> participantIds = const [],
  }) async {
    final response = await api.importParticipants(
      competitionId,
      sourceCompetitionId: sourceCompetitionId,
      participantIds: participantIds,
    );
    applyLocal((r) => _withImport(r, response.clubs, response.participants));
    return (added: response.participants.length, skipped: response.skipped);
  }

  // --- Helpers ---

  Roster _withClub(Roster r, Club club) {
    if (club.competitionId != competitionId) return r;
    final existing = r.club(club.id);
    if (existing != null && existing.revision >= club.revision) return r;
    return r.copyWith(clubs: [...r.clubs.where((c) => c.id != club.id), club]..sort(compareClubs));
  }

  Roster _withParticipant(Roster r, Participant p) {
    if (p.competitionId != competitionId) return r;
    final existing = r.participant(p.id);
    if (existing != null && existing.revision >= p.revision) return r;
    return r.copyWith(participants: [...r.participants.where((x) => x.id != p.id), p]..sort(compareParticipants));
  }

  /// Its registrations go with a deleted discipline (the participants keep
  /// their revision: the server does not touch them).
  Roster _withoutDiscipline(Roster r, Int64 disciplineId) {
    if (!r.participants.any((p) => p.disciplineIds.contains(disciplineId))) return r;
    return r.copyWith(participants: [
      for (final p in r.participants)
        p.disciplineIds.contains(disciplineId)
            ? (p.deepCopy()..disciplineIds.removeWhere((id) => id == disciplineId))
            : p,
    ]);
  }

  Roster _withoutClub(Roster r, Int64 clubId) {
    if (r.club(clubId) == null) return r;
    return r.copyWith(clubs: r.clubs.where((c) => c.id != clubId).toList());
  }

  Roster _withoutParticipant(Roster r, Int64 participantId) {
    if (r.participant(participantId) == null) return r;
    return r.copyWith(participants: r.participants.where((p) => p.id != participantId).toList());
  }

  /// Like [_withClub] and [_withParticipant] for all of them, sorting once.
  Roster _withImport(Roster r, List<Club> clubs, List<Participant> participants) {
    final newClubs = _merged(r.clubs, clubs.where((c) => c.competitionId == competitionId),
        (c) => c.id, (c) => c.revision);
    final newParticipants = _merged(r.participants, participants.where((p) => p.competitionId == competitionId),
        (p) => p.id, (p) => p.revision);
    if (newClubs == null && newParticipants == null) return r;
    return r.copyWith(clubs: newClubs?..sort(compareClubs), participants: newParticipants?..sort(compareParticipants));
  }

  /// [current] with every entry of [incoming] that is new or newer, unsorted;
  /// null if none is.
  static List<T>? _merged<T>(List<T> current, Iterable<T> incoming, Int64 Function(T) id, Int64 Function(T) revision) {
    final byId = {for (final x in current) id(x): x};
    var changed = false;
    for (final x in incoming) {
      final existing = byId[id(x)];
      if (existing != null && revision(existing) >= revision(x)) continue;
      byId[id(x)] = x;
      changed = true;
    }
    return changed ? byId.values.toList() : null;
  }
}
