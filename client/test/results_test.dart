import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tempo_client/src/domain/results.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/participant.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/result.pb.dart';

void main() {
  test('times are shown as m:ss.hh', () {
    expect(formatTime(29450), '0:29.45');
    expect(formatTime(62050), '1:02.05');
    expect(formatTime(maxTimeMs), '99:59.99');
  });

  test('typed times', () {
    int? time(String text) => parseResult(text)?.timeMs;
    expect(time('1:02.45'), 62450);
    expect(time(' 1:02,4 '), 62400);
    expect(time('1:02'), 62000);
    expect(time('62.45'), 62450);
    expect(time('29.45'), 29450);
    expect(time('2945'), 29450);
    expect(time('10245'), 62450);
    expect(time('945'), 9450);
    for (final bad in ['', '45', '0', '000', '1:60.00', '1:2.00', '6100', '29.455', 'abc', '100:00.00', '-1.00']) {
      expect(parseResult(bad), isNull, reason: bad);
    }
    expect(parseResult('dns')!.status, ResultStatus.RESULT_STATUS_DNS);
    expect(parseResult(' DNF')!.status, ResultStatus.RESULT_STATUS_DNF);
    expect(parseResult('Dsq')!.status, ResultStatus.RESULT_STATUS_DSQ);
  });

  group('rankings', () {
    final competition = Competition(date: '2026-06-01');
    final free = Discipline(id: Int64(1));
    final back = Discipline(id: Int64(2));
    Participant swimmer(int id, String name, {List<int> disciplines = const [1, 2]}) => Participant(
        id: Int64(id),
        firstName: name,
        lastName: name,
        birthYear: 2015,
        gender: Gender.GENDER_FEMALE,
        disciplineIds: disciplines.map(Int64.new));
    final swimmers = [
      swimmer(1, 'Anna'),
      swimmer(2, 'Berta'),
      swimmer(3, 'Carla'),
      swimmer(4, 'Dora'),
      swimmer(5, 'Eva', disciplines: [1]),
      swimmer(6, 'Fina', disciplines: []),
    ];
    final results = <(Int64, Int64), Result>{};
    void enter(int discipline, int participant, int ms, [ResultStatus status = ResultStatus.RESULT_STATUS_OK]) {
      results[(Int64(discipline), Int64(participant))] = Result(status: status, timeMs: ms);
    }

    enter(1, 1, 31000);
    enter(1, 2, 30000);
    enter(1, 3, 31000);
    enter(1, 4, 0, ResultStatus.RESULT_STATUS_DSQ);
    enter(1, 5, 32000);
    enter(2, 1, 40000);
    enter(2, 2, 41000);

    test('per discipline: ties share a rank and the next one is skipped', () {
      final rows = rankDiscipline(competition, free.id, swimmers, results).single.rows;
      expect([for (final r in rows) (r.participant.firstName, r.rank)], [
        ('Berta', 1),
        ('Anna', 2),
        ('Carla', 2),
        ('Eva', 4),
        ('Dora', null),
      ]);
    });

    test('overall: only swimmers with a time in every discipline are ranked', () {
      final rows = rankOverall(competition, [free, back], swimmers, results).single.rows;
      expect([for (final r in rows) (r.participant.firstName, r.rank, r.totalMs)], [
        ('Anna', 1, 71000),
        ('Berta', 1, 71000),
        ('Carla', null, null),
        ('Dora', null, null),
        ('Eva', null, null),
      ]);
    });

    test('an age gap means no rank', () {
      final gap = Competition(date: '2026-06-01', ageGroups: [AgeGroup(maxAge: 9)]);
      final ranking = rankDiscipline(gap, free.id, swimmers, results).single;
      expect(ranking.category, isNull);
      expect(ranking.rows.every((r) => r.rank == null), isTrue);
    });
  });

  test('typed times at the limits', () {
    int? time(String text) => parseResult(text)?.timeMs;
    expect(time('0.01'), 10);
    expect(time('0.00'), isNull);
    expect(time('99:59.99'), maxTimeMs);
    expect(time('995999'), maxTimeMs);
    expect(time('5999.99'), maxTimeMs); // seconds only
    expect(time('6000.00'), isNull);
    expect(time('1000000'), isNull);
    expect(time('59.9'), 59900);
  });

  test('result texts', () {
    expect(resultText(Result(status: ResultStatus.RESULT_STATUS_OK, timeMs: 62050)), '1:02.05');
    expect(resultText(Result(status: ResultStatus.RESULT_STATUS_DSQ)), 'DSQ');
    expect(resultText(Result(status: ResultStatus.RESULT_STATUS_DNF)), 'DNF');
    expect(resultText(Result(status: ResultStatus.RESULT_STATUS_DNS)), 'DNS');
    expect(resultText(Result()), '');
  });

  group('rankings by category', () {
    // Age groups ≤ 9 and 10–11 in 2026: born 2017 or later, and 2015–2016.
    final competition = Competition(date: '2026-06-01', ageGroups: [AgeGroup(maxAge: 9), AgeGroup(minAge: 10, maxAge: 11)]);
    final free = Int64(1);
    Participant swimmer(int id, String name, int birthYear, Gender gender) => Participant(
        id: Int64(id), firstName: name, lastName: 'X', birthYear: birthYear, gender: gender, disciplineIds: [free]);
    final swimmers = [
      swimmer(1, 'Older girl', 2015, Gender.GENDER_FEMALE),
      swimmer(2, 'Young boy', 2018, Gender.GENDER_MALE),
      swimmer(3, 'Teen', 2010, Gender.GENDER_FEMALE), // 16: no age group
      swimmer(4, 'Young girl', 2018, Gender.GENDER_FEMALE),
      swimmer(5, 'Older boy', 2016, Gender.GENDER_MALE),
    ];

    test('categories in running order, swimmers without one last', () {
      final rankings = rankDiscipline(competition, free, swimmers, {});
      expect([for (final r in rankings) (r.category?.ageGroupIndex, r.category?.gender, r.rows.single.participant.firstName)], [
        (0, Gender.GENDER_FEMALE, 'Young girl'),
        (0, Gender.GENDER_MALE, 'Young boy'),
        (1, Gender.GENDER_FEMALE, 'Older girl'),
        (1, Gender.GENDER_MALE, 'Older boy'),
        (null, null, 'Teen'),
      ]);
    });

    test('times first, then DSQ, DNF, DNS and missing entries, each by name', () {
      final girls = [
        for (final (i, name) in ['Ute', 'Tina', 'Sara', 'Rita', 'Paula', 'Olga', 'Nina'].indexed)
          swimmer(10 + i, name, 2018, Gender.GENDER_FEMALE),
      ];
      Result entry(ResultStatus status, [int ms = 0]) => Result(status: status, timeMs: ms);
      final results = <(Int64, Int64), Result>{
        (free, Int64(10)): entry(ResultStatus.RESULT_STATUS_DNS),
        (free, Int64(11)): entry(ResultStatus.RESULT_STATUS_DSQ),
        (free, Int64(12)): entry(ResultStatus.RESULT_STATUS_OK, 40000),
        (free, Int64(13)): entry(ResultStatus.RESULT_STATUS_DNF),
        (free, Int64(14)): entry(ResultStatus.RESULT_STATUS_DSQ),
        (free, Int64(15)): entry(ResultStatus.RESULT_STATUS_OK, 39000),
      };
      final rows = rankDiscipline(competition, free, girls, results).single.rows;
      expect([for (final r in rows) (r.participant.firstName, r.rank)], [
        ('Olga', 1),
        ('Sara', 2),
        ('Paula', null), // DSQ
        ('Tina', null), // DSQ
        ('Rita', null), // DNF
        ('Ute', null), // DNS
        ('Nina', null), // nothing entered
      ]);
    });

    test('only registered swimmers are ranked', () {
      final rankings = rankDiscipline(competition, Int64(2), swimmers, {});
      expect(rankings, isEmpty);
    });

    test('an overall ranking without disciplines ranks nobody', () {
      final rankings = rankOverall(competition, const [], swimmers, {});
      expect(rankings, hasLength(5));
      expect(rankings.expand((r) => r.rows).every((row) => row.rank == null && row.totalMs == null), isTrue);
    });
  });
}
