import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tempo_client/src/domain/time_entry.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/heat.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/participant.pb.dart';

Discipline discipline(int id) => Discipline(id: Int64(id), laneCount: 4);
Participant swimmer(int id) => Participant(id: Int64(id));
Heat heat(int number, Map<int, int> lanes) => Heat(
    number: number,
    lanes: [for (final e in lanes.entries) LaneAssignment(lane: e.key, participantId: Int64(e.value))]);

void main() {
  // Discipline 1: two heats and swimmer 4 left over; 2: nobody; 3: no heats.
  final pages = timeEntryPages(
    [discipline(1), discipline(2), discipline(3)],
    (id) => id == Int64(1)
        ? [
            heat(1, {3: 2, 2: 1}),
            heat(2, {2: 3})
          ]
        : [],
    (id) => id == Int64(2) ? [] : [for (var i = 1; i <= 4; i++) swimmer(i)],
  );
  TimeEntryKey key(int disciplineId, int number) => (disciplineId: Int64(disciplineId), heatNumber: number);
  TimeEntryPage at(int disciplineId, int number) => pages.firstWhere((p) => p.key == key(disciplineId, number));

  test('pages in running order, swimmers by lane', () {
    expect([for (final p in pages) p.key], [key(1, 1), key(1, 2), key(1, noHeat), key(2, noHeat), key(3, noHeat)]);
    expect([for (final p in at(1, 1).swimmers) p.id.toInt()], [1, 2]);
    expect([for (final p in at(1, noHeat).swimmers) p.id.toInt()], [4]);
  });

  test('moving skips pages without swimmers and stops at the ends', () {
    expect(adjacentTimeEntryPage(pages, at(1, noHeat), 1)?.key, key(3, noHeat));
    expect(adjacentTimeEntryPage(pages, at(3, noHeat), -1)?.key, key(1, noHeat));
    expect(adjacentTimeEntryPage(pages, at(1, 1), -1), isNull);
    expect(adjacentTimeEntryPage(pages, at(3, noHeat), 1), isNull);
  });

  test('a page that is gone gives way to the first one of its discipline', () {
    expect(findTimeEntryPage(pages, key(1, 2))?.key, key(1, 2));
    expect(findTimeEntryPage(pages, key(1, 7))?.key, key(1, 1));
    expect(findTimeEntryPage(pages, null)?.key, key(1, 1));
    expect(findTimeEntryPage([], null), isNull);
  });

  test('upcoming heats follow the time entry', () {
    // Pages: heats 1 and 2 of discipline 1 (swimmers 1, 2 and 3), then pages without heats.
    expect([for (final p in upcomingHeats(pages, (_, _) => false)) p.key], [key(1, 1), key(1, 2)]);
    expect([for (final p in upcomingHeats(pages, (id, _) => id == Int64(2))) p.key], [key(1, 2)]);
    // A heat entered out of order: what comes after it.
    expect(upcomingHeats(pages, (id, _) => id == Int64(3)), isEmpty);
  });

  test('the page a swimmer swims on', () {
    expect(pageOf(pages, Int64(1), Int64(2))?.key, key(1, 1));
    expect(pageOf(pages, Int64(1), Int64(4))?.key, key(1, noHeat));
    expect(pageOf(pages, Int64(2), Int64(1)), isNull);
  });

  test('unlikely: less than half or more than twice the median of the others', () {
    expect(unlikelyAgainst(192250, [31000, 33000]), 32000);
    expect(unlikelyAgainst(15999, [31000, 33000]), 32000);
    expect(unlikelyAgainst(16000, [31000, 33000]), isNull);
    expect(unlikelyAgainst(64000, [31000, 33000]), isNull);
    expect(unlikelyAgainst(64010, [31000, 33000]), 32000);
    // One mistyped time among the others does not shift the median.
    expect(unlikelyAgainst(31000, [32000, 192000, 30000]), isNull);
    expect(unlikelyAgainst(192250, [31000]), isNull);
  });
}
