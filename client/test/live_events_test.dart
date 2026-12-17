import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tempo_client/src/features/competition/competition_provider.dart';
import 'package:tempo_client/src/features/competitions/competitions_provider.dart';
import 'package:tempo_client/src/features/heats/heats_provider.dart';
import 'package:tempo_client/src/features/participants/participants_provider.dart';
import 'package:tempo_client/src/features/results/results_provider.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/events.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/heat.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/participant.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/result.pb.dart';

import 'support.dart';

// How live events change the data on this client: apply() of every provider.
// Events arrive for every competition, and after a reload the events received
// during it are applied again, so apply() must skip what belongs elsewhere and
// what is not newer than what it has.

void main() {
  group('competition list', () {
    final notifier = CompetitionsNotifier();
    List<String> names(List<Competition> list) => list.map((c) => c.name).toList();

    test('keeps the server order: latest date first, then newest, undated last', () {
      var list = <Competition>[];
      for (final c in [
        competition(1, date: '2026-06-01', name: 'June'),
        competition(2, name: 'Undated'),
        competition(3, date: '2027-01-15', name: 'January'),
        competition(4, date: '2026-06-01', name: 'June again'),
      ]) {
        list = notifier.apply(list, Event(competitionChanged: CompetitionChanged(competition: c)));
      }
      expect(names(list), ['January', 'June again', 'June', 'Undated']);
    });

    test('takes only newer versions', () {
      final list = [competition(1, revision: 5, name: 'Old name')];
      Event changed(int revision, String name) =>
          Event(competitionChanged: CompetitionChanged(competition: competition(1, revision: revision, name: name)));

      expect(notifier.apply(list, changed(5, 'Same revision')), same(list));
      expect(notifier.apply(list, changed(4, 'Older')), same(list));
      expect(names(notifier.apply(list, changed(6, 'New name'))), ['New name']);
    });

    test('deletions, and events of other kinds', () {
      final list = [competition(1), competition(2)];
      final deleted = notifier.apply(list, Event(competitionDeleted: CompetitionDeleted(competitionId: Int64(1))));
      expect(deleted.map((c) => c.id), [Int64(2)]);
      expect(notifier.apply(list, Event(clubChanged: ClubChanged(club: club(1, 'Sharks')))), same(list));
    });

    test('deleting a competition that is not listed keeps the same list', () {
      final list = [competition(1)];
      expect(notifier.apply(list, Event(competitionDeleted: CompetitionDeleted(competitionId: Int64(9)))), same(list));
    });
  });

  group('competition setup', () {
    final notifier = CompetitionNotifier(ours);
    final setup = CompetitionSetup(
      competition: competition(1, revision: 5),
      disciplines: [discipline(10, 0), discipline(11, 1), discipline(12, 2)],
    );
    List<Int64> order(CompetitionSetup s) => s.disciplines.map((d) => d.id).toList();
    List<int> positions(CompetitionSetup s) => s.disciplines.map((d) => d.position).toList();

    test('competition details: only newer ones of this competition', () {
      Event changed(Competition c) => Event(competitionChanged: CompetitionChanged(competition: c));
      expect(notifier.apply(setup, changed(competition(1, revision: 6, name: 'Renamed'))).competition.name,
          'Renamed');
      expect(notifier.apply(setup, changed(competition(1, revision: 4, name: 'Older'))), same(setup));
      expect(notifier.apply(setup, changed(competition(2, revision: 9, name: 'Other'))), same(setup));
    });

    test('deleting the competition marks it, others do not', () {
      expect(notifier.apply(setup, Event(competitionDeleted: CompetitionDeleted(competitionId: ours))).deleted, isTrue);
      expect(notifier.apply(setup, Event(competitionDeleted: CompetitionDeleted(competitionId: other))), same(setup));
    });

    test('disciplines are added and updated in running order', () {
      Event changed(Discipline d) => Event(disciplineChanged: DisciplineChanged(discipline: d));
      final added = notifier.apply(setup, changed(discipline(13, 3, revision: 7)));
      expect(order(added), [Int64(10), Int64(11), Int64(12), Int64(13)]);

      final updated = notifier.apply(setup, changed(discipline(10, 0, revision: 8, distance: 100)));
      expect(updated.disciplines.first.distanceM, 100);
      expect(notifier.apply(setup, changed(discipline(10, 0, revision: 1, distance: 400))), same(setup));
      expect(notifier.apply(setup, changed(discipline(20, 0, revision: 9, competitionId: other))), same(setup));
    });

    test('deleting a discipline closes the gap in the running order', () {
      final event = Event(disciplineDeleted: DisciplineDeleted(competitionId: ours, disciplineId: Int64(11)));
      final after = notifier.apply(setup, event);
      expect(order(after), [Int64(10), Int64(12)]);
      expect(positions(after), [0, 1]);
      // The state is not changed in place.
      expect(positions(setup), [0, 1, 2]);

      final elsewhere = Event(disciplineDeleted: DisciplineDeleted(competitionId: other, disciplineId: Int64(11)));
      expect(notifier.apply(setup, elsewhere), same(setup));
    });

    test('reordering renumbers; unknown ids are skipped', () {
      final event = Event(
          disciplinesReordered:
              DisciplinesReordered(competitionId: ours, disciplineIds: [Int64(12), Int64(99), Int64(10), Int64(11)]));
      final after = notifier.apply(setup, event);
      expect(order(after), [Int64(12), Int64(10), Int64(11)]);
      expect(positions(after), [0, 1, 2]);
    });

    // Such as the echo of this client's own change, which it applied already.
    // Every section of the competition page is rebuilt for a new setup.
    test('an event that changes nothing keeps the same state', () {
      for (final event in [
        Event(competitionChanged: CompetitionChanged(competition: competition(1, revision: 5))),
        Event(disciplineDeleted: DisciplineDeleted(competitionId: ours, disciplineId: Int64(99))),
        Event(disciplinesReordered: DisciplinesReordered(competitionId: ours, disciplineIds: order(setup))),
      ]) {
        expect(notifier.apply(setup, event), same(setup), reason: '${event.whichPayload()}');
      }
      final gone = setup.copyWith(deleted: true);
      expect(notifier.apply(gone, Event(competitionDeleted: CompetitionDeleted(competitionId: ours))), same(gone));
    });
  });

  group('roster', () {
    final notifier = RosterNotifier(ours);
    final roster = Roster(
      clubs: [club(1, 'Alpha'), club(2, 'charlie')],
      participants: [participant(1, 'Anna', 'Adler'), participant(2, 'Ben', 'Berg')],
    );
    List<String> clubNames(Roster r) => r.clubs.map((c) => c.name).toList();
    List<String> people(Roster r) => r.participants.map((p) => '${p.firstName} ${p.lastName}').toList();

    test('clubs are kept sorted by name, ignoring case', () {
      Event changed(Club c) => Event(clubChanged: ClubChanged(club: c));
      expect(clubNames(notifier.apply(roster, changed(club(3, 'beta')))), ['Alpha', 'beta', 'charlie']);
      expect(clubNames(notifier.apply(roster, changed(club(1, 'Delta', revision: 2)))), ['charlie', 'Delta']);
      expect(notifier.apply(roster, changed(club(1, 'Delta', revision: 1))), same(roster));
      expect(notifier.apply(roster, changed(club(3, 'Other', competitionId: other))), same(roster));

      final deleted = notifier.apply(roster, Event(clubDeleted: ClubDeleted(competitionId: ours, clubId: Int64(1))));
      expect(clubNames(deleted), ['charlie']);
      expect(notifier.apply(roster, Event(clubDeleted: ClubDeleted(competitionId: other, clubId: Int64(1)))),
          same(roster));
    });

    test('participants are kept sorted by last and first name', () {
      Event changed(Participant p) => Event(participantChanged: ParticipantChanged(participant: p));
      expect(people(notifier.apply(roster, changed(participant(3, 'Anton', 'berg')))),
          ['Anna Adler', 'Anton berg', 'Ben Berg']);
      expect(people(notifier.apply(roster, changed(participant(1, 'Anna', 'Zander', revision: 2)))),
          ['Ben Berg', 'Anna Zander']);
      expect(notifier.apply(roster, changed(participant(1, 'Anna', 'Zander', revision: 1))), same(roster));
      expect(notifier.apply(roster, changed(participant(3, 'Other', 'Meet', competitionId: other))), same(roster));

      final deleted = notifier.apply(
          roster, Event(participantDeleted: ParticipantDeleted(competitionId: ours, participantId: Int64(1))));
      expect(people(deleted), ['Ben Berg']);
    });

    test('an import adds clubs and participants in order', () {
      final event = Event(
        participantsImported: ParticipantsImported(
          competitionId: ours,
          clubs: [club(3, 'Bravo')],
          participants: [participant(3, 'Carl', 'Corn'), participant(4, 'Aaron', 'Adler'), participant(1, 'Anna', 'Adler')],
        ),
      );
      final after = notifier.apply(roster, event);
      expect(clubNames(after), ['Alpha', 'Bravo', 'charlie']);
      expect(people(after), ['Aaron Adler', 'Anna Adler', 'Ben Berg', 'Carl Corn']);
      // The echo of this client's own import.
      expect(notifier.apply(after, event), same(after));

      final elsewhere = event.deepCopy()..participantsImported.competitionId = other;
      expect(notifier.apply(roster, elsewhere), same(roster));
    });

    test('deleting what is already gone keeps the same state', () {
      final gone = Int64(9);
      expect(notifier.apply(roster, Event(clubDeleted: ClubDeleted(competitionId: ours, clubId: gone))), same(roster));
      expect(notifier.apply(roster, Event(participantDeleted: ParticipantDeleted(competitionId: ours, participantId: gone))),
          same(roster));
    });

    test('deleting a discipline unregisters everybody from it', () {
      final registered = Roster(clubs: [], participants: [
        participant(1, 'Anna', 'Berg', revision: 3)..disciplineIds.addAll([Int64(10), Int64(11)]),
        participant(2, 'Ben', 'Berg')..disciplineIds.add(Int64(11)),
      ]);
      final after = notifier.apply(
          registered, Event(disciplineDeleted: DisciplineDeleted(competitionId: ours, disciplineId: Int64(10))));
      expect(after.participant(Int64(1))!.disciplineIds, [Int64(11)]);
      expect(after.participant(Int64(1))!.revision, Int64(3));
      expect(after.participant(Int64(2)), same(registered.participant(Int64(2))));
      final elsewhere =
          Event(disciplineDeleted: DisciplineDeleted(competitionId: other, disciplineId: Int64(10)));
      expect(notifier.apply(registered, elsewhere), same(registered));
      expect(
          notifier.apply(
              registered, Event(disciplineDeleted: DisciplineDeleted(competitionId: ours, disciplineId: Int64(99)))),
          same(registered));
    });

    test('lookups', () {
      expect(roster.club(Int64(2))?.name, 'charlie');
      expect(roster.club(Int64.ZERO), isNull);
      expect(roster.participant(Int64(2))?.firstName, 'Ben');
      expect(roster.participant(Int64(9)), isNull);
      expect(roster.hasRegistrations, isFalse);
    });
  });

  group('heats', () {
    final notifier = HeatsNotifier(ours);
    final current = CompetitionHeats({Int64(10): heats(10, 5, swimmers: [1, 2]), Int64(11): heats(11, 6)});
    Event changed(DisciplineHeats h) => Event(heatsChanged: HeatsChanged(heats: h));

    test('only newer heats of this competition replace the old ones', () {
      final after = notifier.apply(current, changed(heats(10, 7, swimmers: [2])));
      expect(after.of(Int64(10)).single.lanes.map((l) => l.participantId), [Int64(2)]);
      expect(notifier.apply(current, changed(heats(10, 5, swimmers: [3]))), same(current));
      expect(notifier.apply(current, changed(heats(10, 4, swimmers: [3]))), same(current));
      expect(notifier.apply(current, changed(heats(10, 9, swimmers: [3], competitionId: other))), same(current));
      expect(notifier.apply(current, changed(heats(12, 8, swimmers: [3]))).of(Int64(12)), hasLength(1));
    });

    test('deleting a discipline drops its heats', () {
      final after = notifier.apply(
          current, Event(disciplineDeleted: DisciplineDeleted(competitionId: ours, disciplineId: Int64(10))));
      expect(after.byDiscipline.keys, [Int64(11)]);
      expect(after.any, isFalse);
    });

    test('heats rewritten by another change come with its event', () {
      // E.g. a swimmer was deleted: the event carries the heats that lost their lane.
      final event = Event(participantDeleted: ParticipantDeleted(competitionId: ours, participantId: Int64(2)))
        ..heats.add(heats(10, 8, swimmers: [1]));
      final after = notifier.apply(current, event);
      expect(after.of(Int64(10)).single.lanes.map((l) => l.participantId), [Int64(1)]);
      expect(after.of(Int64(11)), isEmpty);
      // Replayed, or older than what is there: nothing changes.
      expect(notifier.apply(after, event), same(after));
      expect(notifier.apply(current, Event()..heats.add(heats(10, 4, swimmers: [9]))), same(current));
    });

    test('deleting a discipline without heats keeps the same state', () {
      final event = Event(disciplineDeleted: DisciplineDeleted(competitionId: ours, disciplineId: Int64(99)));
      expect(notifier.apply(current, event), same(current));
    });

    test('lookups', () {
      expect(current.any, isTrue);
      expect(current.isAssigned(Int64(2), Int64(10)), isTrue);
      expect(current.isAssigned(Int64(2), Int64(11)), isFalse);
      expect(current.of(Int64(99)), isEmpty);
    });
  });

  group('results', () {
    final notifier = ResultsNotifier(ours);
    final current = CompetitionResults({(Int64(10), Int64(1)): result(10, 1, 5), (Int64(11), Int64(2)): result(11, 2, 8)});
    Event changed(Result r) => Event(resultChanged: ResultChanged(result: r));
    Event deleted(int revision, int disciplineId, int participantId, {Int64? competitionId}) => at(
        revision,
        Event(
            resultDeleted: ResultDeleted(
                competitionId: competitionId ?? ours,
                disciplineId: Int64(disciplineId),
                participantId: Int64(participantId))));

    test('only newer results of this competition are taken', () {
      expect(notifier.apply(current, changed(result(10, 1, 9, timeMs: 29000))).of(Int64(10), Int64(1))?.timeMs, 29000);
      expect(notifier.apply(current, changed(result(10, 1, 5, timeMs: 29000))), same(current));
      expect(notifier.apply(current, changed(result(10, 1, 9, competitionId: other))), same(current));
      expect(notifier.apply(current, changed(result(12, 3, 9))).has(Int64(3), Int64(12)), isTrue);
    });

    test('a deletion does not remove a result entered again after it', () {
      expect(notifier.apply(current, deleted(6, 10, 1)).has(Int64(1), Int64(10)), isFalse);
      expect(notifier.apply(current, deleted(4, 10, 1)), same(current));
      expect(notifier.apply(current, deleted(9, 10, 7)), same(current));
      expect(notifier.apply(current, deleted(9, 10, 1, competitionId: other)), same(current));
    });

    test('the most recent result names the discipline to show', () {
      expect(current.latestDisciplineId, Int64(11));
      expect(const CompetitionResults({}).latestDisciplineId, isNull);
    });
  });
}
