import 'package:fixnum/fixnum.dart';
import 'package:flutter/foundation.dart' show immutable;

import '../generated/tempo/v1/competition.pb.dart';
import '../generated/tempo/v1/participant.pb.dart';
import '../generated/tempo/v1/result.pb.dart';
import 'heats.dart';
import 'participants.dart';

// Times, result entry and rankings. Time limits are the same as on the server
// (server/src/domain/rules.cpp); rankings exist only on the client.

const maxTimeMs = 100 * 60 * 1000 - 10;
const maxReasonLength = 200;

/// "m:ss.hh", e.g. 0:29.45.
String formatTime(int ms) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${ms ~/ 60000}:${two(ms ~/ 1000 % 60)}.${two(ms ~/ 10 % 100)}';
}

/// The gap [ms] to the swimmer ahead: "+0.45", "+12.30", "+1:02.45".
String formatGap(int ms) {
  String two(int n) => n.toString().padLeft(2, '0');
  final hundredths = ms ~/ 10;
  final seconds = hundredths ~/ 100;
  final fraction = two(hundredths % 100);
  return seconds < 60 ? '+$seconds.$fraction' : '+${seconds ~/ 60}:${two(seconds % 60)}.$fraction';
}

/// How far [behind] is behind [ahead], in whole hundredths like the times
/// shown (ms).
int gapBetween(int ahead, int behind) => (behind ~/ 10 - ahead ~/ 10) * 10;

/// What a swimmer's result is shown and typed as: a time, "DNS", "DNF", "DSQ".
String resultText(Result r) => switch (r.status) {
      ResultStatus.RESULT_STATUS_OK => formatTime(r.timeMs),
      ResultStatus.RESULT_STATUS_DNS => 'DNS',
      ResultStatus.RESULT_STATUS_DNF => 'DNF',
      ResultStatus.RESULT_STATUS_DSQ => 'DSQ',
      _ => '',
    };

typedef ResultEntry = ({ResultStatus status, int timeMs});

/// Reads typed input: "1:02.45", "62,45", "29.4", "dsq", or digits only, where
/// the last two are hundredths and the two before are seconds (10245 is
/// 1:02.45). Null if [input] is none of these; one or two digits alone are
/// rejected as ambiguous.
ResultEntry? parseResult(String input) {
  final text = input.trim().toUpperCase().replaceAll(',', '.');
  final status = switch (text) {
    'DNS' => ResultStatus.RESULT_STATUS_DNS,
    'DNF' => ResultStatus.RESULT_STATUS_DNF,
    'DSQ' => ResultStatus.RESULT_STATUS_DSQ,
    _ => null,
  };
  if (status != null) return (status: status, timeMs: 0);

  int? minutes;
  int seconds;
  String fraction;
  if (RegExp(r'^\d{3,6}$').hasMatch(text)) {
    final digits = text.padLeft(6, '0');
    minutes = int.parse(digits.substring(0, 2));
    seconds = int.parse(digits.substring(2, 4));
    fraction = digits.substring(4);
    if (seconds > 59) return null;
  } else {
    final match = RegExp(r'^(?:(\d{1,2}):)?(\d{1,4})\.(\d{1,2})$').firstMatch(text) ??
        RegExp(r'^(\d{1,2}):(\d{2})()$').firstMatch(text);
    if (match == null) return null;
    minutes = match[1] == null ? null : int.parse(match[1]!);
    seconds = int.parse(match[2]!);
    fraction = match[3]!;
    // With minutes, seconds are two digits below 60.
    if (minutes != null && (match[2]!.length != 2 || seconds > 59)) return null;
  }
  final ms = ((minutes ?? 0) * 60 + seconds) * 1000 + int.parse(fraction.padRight(2, '0')) * 10;
  if (ms <= 0 || ms > maxTimeMs) return null;
  return (status: ResultStatus.RESULT_STATUS_OK, timeMs: ms);
}

/// Results of a competition by discipline and participant.
typedef ResultMap = Map<(Int64 disciplineId, Int64 participantId), Result>;

/// One line of a discipline ranking.
@immutable
class DisciplineRow {
  const DisciplineRow(this.participant, this.result, this.rank, {this.gapMs});

  final Participant participant;

  /// Null: nothing entered yet.
  final Result? result;

  /// Null without a time, and for swimmers without a category.
  final int? rank;

  /// Behind the swimmer ranked directly ahead (requirements §5.6); null for
  /// the first and for swimmers without a rank.
  final int? gapMs;
}

/// One line of an overall ranking.
@immutable
class OverallRow {
  const OverallRow(this.participant, this.results, {this.rank, this.gapMs});

  final Participant participant;

  /// Per discipline in running order; null: nothing entered (or not
  /// registered).
  final List<Result?> results;

  /// Only with a time in every discipline, and a category.
  final int? rank;

  /// Behind the swimmer ranked directly ahead; null for the first and for
  /// swimmers without a rank.
  final int? gapMs;

  /// Disciplines with a time.
  int get done => results.where((r) => r?.status == ResultStatus.RESULT_STATUS_OK).length;

  /// DNS, DNF or DSQ somewhere: can no longer be ranked.
  bool get out => results.any((r) => r != null && r.status != ResultStatus.RESULT_STATUS_OK);

  /// Disciplines without a result yet.
  int get missing => results.where((r) => r == null).length;

  /// A time in every discipline.
  bool get complete => results.isNotEmpty && done == results.length;

  /// The sum of the times: all of them when [complete], those so far while
  /// disciplines are [missing] (a running total). Null when [out], and
  /// without any time.
  int? get totalMs => out || done == 0 ? null : results.fold<int>(0, (sum, r) => sum + (r?.timeMs ?? 0));
}

/// The ranking of one category.
@immutable
class CategoryRanking<T> {
  const CategoryRanking(this.category, this.rows);

  /// Null: swimmers whose age falls into a gap between the age groups.
  final Category? category;
  final List<T> rows;
}

/// Shared ranks skip the following ones (1, 2, 2, 4). [sorted] by [value].
List<int> _ranks(List<int> sorted) {
  final ranks = <int>[];
  for (var i = 0; i < sorted.length; i++) {
    ranks.add(i > 0 && sorted[i] == sorted[i - 1] ? ranks[i - 1] : i + 1);
  }
  return ranks;
}

/// Categories in running order, the one without a category last.
List<CategoryRanking<T>> _byCategory<T>(
  Competition competition,
  Iterable<Participant> participants,
  List<T> Function(Category? category, List<Participant> swimmers) rank,
) {
  return [
    for (final MapEntry(key: category, value: swimmers) in groupByCategory(competition, participants).entries)
      CategoryRanking(category, rank(category, swimmers..sort(compareParticipants))),
  ];
}

/// Ranking of one discipline per category: by time, then DSQ, DNF, DNS, then
/// swimmers without an entry (each by name).
List<CategoryRanking<DisciplineRow>> rankDiscipline(
  Competition competition,
  Int64 disciplineId,
  Iterable<Participant> participants,
  ResultMap results,
) {
  final registered = participants.where((p) => p.disciplineIds.contains(disciplineId));
  return _byCategory(competition, registered, (category, swimmers) {
    Result? of(Participant p) => results[(disciplineId, p.id)];
    final timed = swimmers.where((p) => of(p)?.status == ResultStatus.RESULT_STATUS_OK).toList()
      ..sort((a, b) {
        final byTime = of(a)!.timeMs.compareTo(of(b)!.timeMs);
        return byTime != 0 ? byTime : compareParticipants(a, b);
      });
    final ranks = _ranks([for (final p in timed) of(p)!.timeMs]);
    return [
      for (var i = 0; i < timed.length; i++)
        DisciplineRow(timed[i], of(timed[i]), category == null ? null : ranks[i],
            gapMs: category == null || i == 0 ? null : gapBetween(of(timed[i - 1])!.timeMs, of(timed[i])!.timeMs)),
      for (final status in const [
        ResultStatus.RESULT_STATUS_DSQ,
        ResultStatus.RESULT_STATUS_DNF,
        ResultStatus.RESULT_STATUS_DNS,
        null,
      ])
        for (final p in swimmers)
          if (of(p)?.status == status) DisciplineRow(p, of(p), null),
    ];
  });
}

/// Overall ranking per category (requirements §4.8): the sum of the times in
/// all disciplines of the competition. Then, without a rank, the running
/// totals of those still missing a discipline (not entered yet, or not
/// registered): first those missing one, then two, and so on, each group by
/// total. Swimmers with DNS, DNF or DSQ come last, by name. Only swimmers
/// registered for something appear.
List<CategoryRanking<OverallRow>> rankOverall(
  Competition competition,
  List<Discipline> disciplines,
  Iterable<Participant> participants,
  ResultMap results,
) {
  final starters = participants.where((p) => p.disciplineIds.isNotEmpty);
  return _byCategory(competition, starters, (category, swimmers) {
    final rows = [
      for (final p in swimmers) OverallRow(p, [for (final d in disciplines) results[(d.id, p.id)]]),
    ];
    // Swimmers without any time last; ties by name ([swimmers] are sorted).
    int byTotal(OverallRow a, OverallRow b) => switch ((a.totalMs, b.totalMs)) {
          (final x?, final y?) when x != y => x.compareTo(y),
          (null, _?) => 1,
          (_?, null) => -1,
          _ => compareParticipants(a.participant, b.participant),
        };
    final complete = rows.where((r) => r.complete).toList()..sort(byTotal);
    final ranks = _ranks([for (final r in complete) r.totalMs!]);
    final running = rows.where((r) => !r.complete && !r.out).toList()
      ..sort((a, b) => a.missing != b.missing ? a.missing.compareTo(b.missing) : byTotal(a, b));
    return [
      for (var i = 0; i < complete.length; i++)
        OverallRow(
          complete[i].participant,
          complete[i].results,
          rank: category == null ? null : ranks[i],
          gapMs: category == null || i == 0 ? null : gapBetween(complete[i - 1].totalMs!, complete[i].totalMs!),
        ),
      ...running,
      ...rows.where((r) => r.out),
    ];
  });
}
