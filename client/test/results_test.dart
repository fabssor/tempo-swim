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
}
