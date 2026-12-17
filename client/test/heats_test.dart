import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tempo_client/src/domain/heats.dart';
import 'package:tempo_client/src/domain/participants.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/heat.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/participant.pb.dart';

import 'l10n.dart';

const female = Gender.GENDER_FEMALE;
const male = Gender.GENDER_MALE;

Heat heat(int number, Map<int, int> lanes, {int ageGroup = 0, Gender gender = female}) => Heat(
      number: number,
      ageGroupIndex: ageGroup,
      gender: gender,
      lanes: [for (final e in lanes.entries) LaneAssignment(lane: e.key, participantId: Int64(e.value))],
    );

/// Lane → participant id of every heat.
List<Map<int, int>> layout(List<Heat> heats) =>
    [for (final h in heats) {for (final e in h.lanes) e.lane: e.participantId.toInt()}];

void main() {
  test('lanes are filled from the center (same as the server)', () {
    expect(laneOrder(8), [4, 5, 3, 6, 2, 7, 1, 8]);
    expect(laneOrder(5), [3, 2, 4, 1, 5]);
    expect(laneOrder(4), [2, 3, 1, 4]);
  });

  test('moving and swapping swimmers', () {
    final heats = [heat(1, {1: 10, 2: 11}), heat(2, {3: 12})];

    // To a free lane in another heat.
    expect(layout(placeSwimmer(heats, Int64(10), heatIndex: 1, lane: 1)), [
      {2: 11},
      {1: 10, 3: 12},
    ]);
    // Onto another swimmer: they swap.
    expect(layout(placeSwimmer(heats, Int64(10), heatIndex: 1, lane: 3)), [
      {1: 12, 2: 11},
      {3: 10},
    ]);
    // From the unassigned list onto a taken lane: the occupant becomes unassigned.
    expect(layout(placeSwimmer(heats, Int64(13), heatIndex: 0, lane: 2)), [
      {1: 10, 2: 13},
      {3: 12},
    ]);
    // Same lane: unchanged.
    expect(identical(placeSwimmer(heats, Int64(10), heatIndex: 0, lane: 1), heats), isTrue);
    // The input stays untouched.
    expect(layout(heats), [
      {1: 10, 2: 11},
      {3: 12},
    ]);

    expect(layout(removeSwimmer(heats, Int64(11))), [
      {1: 10},
      {3: 12},
    ]);
    expect(findSwimmer(heats, Int64(12)), (heat: 1, lane: 3));
    expect(findSwimmer(heats, Int64(99)), isNull);
  });

  test('unassigned swimmers', () {
    final registered = [
      for (final id in [10, 11, 12]) Participant(id: Int64(id)),
    ];
    expect(unassignedSwimmers([heat(1, {1: 10})], registered).map((p) => p.id.toInt()), [11, 12]);
  });

  test('adding and removing heats keeps categories together and renumbers', () {
    final heats = [
      heat(1, {1: 10}),
      heat(2, {1: 11}, gender: male),
      heat(3, {1: 12}, ageGroup: 1),
    ];
    final girls = Category(0, AgeGroup(), female);
    final boys = Category(0, AgeGroup(), male);
    final olderBoys = Category(1, AgeGroup(), male);

    var added = addHeat(heats, girls);
    expect(added.map((h) => (h.number, h.gender, h.lanes.length)), [
      (1, female, 1),
      (2, female, 0),
      (3, male, 1),
      (4, female, 1),
    ]);
    added = addHeat(heats, olderBoys);
    expect(added.last.gender, male);
    expect(added.last.ageGroupIndex, 1);
    // A category without heats goes where it belongs in the running order.
    added = addHeat([heats[0], heats[2]], boys);
    expect(added.map((h) => (h.ageGroupIndex, h.gender)), [(0, female), (0, male), (1, female)]);

    final removed = removeHeat(heats, 0);
    expect(removed.map((h) => h.number), [1, 2]);
  });

  test('lanes lost: the same swimmers as the server takes out of the heats', () {
    final competition = Competition(date: '2026-06-01', ageGroups: [AgeGroup(maxAge: 9), AgeGroup(minAge: 10)]);
    final discipline = Discipline(id: Int64(10), laneCount: 4);
    Participant swimmer(int id, int birthYear, {Gender gender = female, bool registered = true}) => Participant(
        id: Int64(id),
        birthYear: birthYear,
        gender: gender,
        disciplineIds: [if (registered) Int64(10)]);
    final participants = [swimmer(1, 2018), swimmer(2, 2018), swimmer(3, 2014, gender: male)];
    final heats = [
      heat(1, {1: 1, 3: 2}),
      heat(2, {2: 3}, ageGroup: 1, gender: male),
    ];
    int lost({
      Competition? c,
      List<Discipline>? disciplines,
      List<Participant>? people,
    }) =>
        lanesLost(
          competition: c ?? competition,
          disciplines: disciplines ?? [discipline],
          participants: people ?? participants,
          heatsOf: (_) => heats,
        );

    expect(lost(), 0);
    // Unregistered, or another category.
    expect(lost(people: [swimmer(1, 2018, registered: false), participants[1], participants[2]]), 1);
    expect(lost(people: [swimmer(1, 2014), participants[1], participants[2]]), 1);
    expect(lost(people: [participants[0], participants[1]]), 1); // deleted
    // A lane that does not exist any more.
    expect(lost(disciplines: [Discipline(id: Int64(10), laneCount: 2)]), 1);
    // A new year: the 2017 swimmers are 10, not 9.
    expect(lost(c: Competition(date: '2027-06-01', ageGroups: competition.ageGroups)), 0);
    expect(lost(c: Competition(date: '2028-06-01', ageGroups: competition.ageGroups)), 2);
    // Another age group list: the second heat's group is gone, the first one is open.
    expect(lost(c: Competition(date: '2026-06-01', ageGroups: [AgeGroup(maxAge: 9)])), 1);
    expect(lost(c: Competition(date: '2026-06-01')), 1);
  });

  test('times at stake: the changes the server refuses for swimmers with a time', () {
    final competition = Competition(date: '2026-06-01', ageGroups: [AgeGroup(maxAge: 9), AgeGroup(minAge: 10)]);
    final discipline = Discipline(id: Int64(10), laneCount: 4);
    Participant swimmer(int id, int birthYear, {bool registered = true}) => Participant(
        id: Int64(id), birthYear: birthYear, gender: female, disciplineIds: [if (registered) Int64(10)]);
    // 1 has a time and lane 3; 2 has a time and no lane; 3 has a lane only.
    final participants = [swimmer(1, 2017), swimmer(2, 2017), swimmer(3, 2017)];
    final heats = [heat(1, {3: 1, 4: 3})];
    List<int> stake({
      Competition? after,
      Map<Int64, Participant?> changes = const {},
      List<Discipline>? disciplines,
    }) =>
        timesAtStake(
          before: competition,
          after: after,
          participants: participants,
          changes: changes,
          disciplines: disciplines ?? [discipline],
          heatsOf: (_) => heats,
          hasTime: (p, d) => d == discipline.id && (p == Int64(1) || p == Int64(2)),
        ).map((p) => p.id.toInt()).toList();

    expect(stake(), isEmpty);
    // Deleted, unregistered or moved to another category.
    expect(stake(changes: {Int64(1): null}), [1]);
    expect(stake(changes: {Int64(2): swimmer(2, 2017, registered: false)}), [2]);
    expect(stake(changes: {Int64(2): swimmer(2, 2014)}), [2]);
    expect(stake(changes: {Int64(2): swimmer(2, 2018)}), isEmpty); // 8 instead of 9: same group
    // Swimmers without a time can go.
    expect(stake(changes: {Int64(3): null}), isEmpty);
    // Another year, other age groups, a lower lane count, a deleted discipline.
    expect(stake(after: Competition(date: '2027-06-01', ageGroups: competition.ageGroups)), [1, 2]);
    expect(stake(after: Competition(date: '2026-06-01', ageGroups: [AgeGroup(maxAge: 9)])), isEmpty);
    expect(stake(after: Competition(date: '2026-06-01', ageGroups: [AgeGroup(maxAge: 8), AgeGroup(minAge: 9)])),
        [1, 2]);
    expect(stake(disciplines: [Discipline(id: Int64(10), laneCount: 2)]), [1]);
    expect(stake(disciplines: const []), [1, 2]);
  });

  test('timed lanes lost: swimmers with a time keep a lane', () {
    final before = [heat(1, {1: 1, 2: 2}), heat(2, {1: 3})];
    bool hasTime(Int64 id) => id != Int64(3);
    expect(timedLanesLost(before, before, hasTime), isEmpty);
    // Moved to another heat: fine.
    expect(timedLanesLost(before, [heat(1, {2: 2}), heat(2, {1: 3, 2: 1})], hasTime), isEmpty);
    // Taken out, or the heats cleared.
    expect(timedLanesLost(before, [heat(1, {1: 1})], hasTime), [Int64(2)]);
    expect(timedLanesLost(before, const [], hasTime), [Int64(1), Int64(2)]);
  });

  test('validation mirrors the server', () {
    final girl = Category(0, AgeGroup(), female);
    final registered = <Int64, Category?>{
      Int64(1): girl,
      Int64(2): girl,
      Int64(3): Category(0, AgeGroup(), male),
      Int64(4): null,
    };
    String? check(List<Heat> heats) =>
        validateHeats(en, heats, laneCount: 4, ageGroupCount: 2, registered: registered);

    expect(check([heat(1, {1: 1, 3: 2}), heat(2, {}, gender: male)]), isNull);
    expect(check([heat(1, {5: 1})]), contains('lane 5 does not exist'));
    expect(check([heat(1, {0: 1})]), isNotNull);
    expect(check([heat(1, {1: 9})]), contains('not registered'));
    expect(check([heat(1, {1: 3})]), contains('another category'));
    expect(check([heat(1, {1: 4})]), contains('another category'));
    expect(check([heat(1, {}, ageGroup: 2)]), isNotNull);
    expect(check([heat(1, {}, gender: Gender.GENDER_UNSPECIFIED)]), isNotNull);
    expect(check([heat(1, {1: 1}), heat(2, {2: 1})]), contains('more than one lane'));
    expect(
        validateHeats(en, [
          Heat(gender: female, lanes: [
            LaneAssignment(lane: 1, participantId: Int64(1)),
            LaneAssignment(lane: 1, participantId: Int64(2)),
          ])
        ], laneCount: 4, ageGroupCount: 2, registered: registered),
        contains('used twice'));
  });
}
