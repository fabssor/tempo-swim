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
  const Roster({required this.clubs, required this.participants});

  /// Sorted by name.
  final List<Club> clubs;

  /// Sorted by last name, first name. `disciplineIds` are in running order as
  /// loaded; after the running order changes they may not be (reordering
  /// does not touch participants). Sort by discipline position for display.
  final List<Participant> participants;

  Club? club(Int64 id) => id == 0 ? null : clubs.where((c) => c.id == id).firstOrNull;

  Participant? participant(Int64 id) => participants.where((p) => p.id == id).firstOrNull;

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
        return current.copyWith(clubs: current.clubs.where((c) => c.id != deleted.clubId).toList());
      case Event_Payload.participantChanged:
        return _withParticipant(current, event.participantChanged.participant);
      case Event_Payload.participantDeleted:
        final deleted = event.participantDeleted;
        if (deleted.competitionId != competitionId) return current;
        return _withoutParticipant(current, deleted.participantId);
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
    applyLocal((r) => r.copyWith(clubs: r.clubs.where((c) => c.id != clubId).toList()));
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

  Roster _withoutParticipant(Roster r, Int64 participantId) =>
      r.copyWith(participants: r.participants.where((p) => p.id != participantId).toList());

  Roster _withImport(Roster r, List<Club> clubs, List<Participant> participants) =>
      participants.fold(clubs.fold(r, _withClub), _withParticipant);
}
