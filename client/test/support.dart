import 'dart:async';

import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tempo_client/src/api/event_stream.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/events.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/heat.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/participant.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/result.pb.dart';

// Helpers shared by tests.

/// Waits until [condition] holds; fails after [timeout].
Future<void> eventually(bool Function() condition, {Duration timeout = const Duration(seconds: 3)}) async {
  final deadline = DateTime.now().add(timeout);
  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) fail('condition not met within $timeout');
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

/// Live events the test sends itself.
class FakeEventStream extends EventStream {
  FakeEventStream() : super(Uri.parse('http://fake/events'));

  final _controller = StreamController<Event>.broadcast(sync: true);

  @override
  Stream<Event> get events => _controller.stream;

  bool get hasListeners => _controller.hasListener;

  void send(Event event) => _controller.add(event);
}

// --- Data of competition [ours] (revision 1 unless given) ---

final ours = Int64(1);
final other = Int64(2);

Competition competition(int id,
        {String date = '', int revision = 1, String name = 'Meet', bool started = false}) =>
    Competition(id: Int64(id), name: name, date: date, revision: Int64(revision), started: started);

Discipline discipline(int id, int position, {int revision = 1, int distance = 50, Int64? competitionId}) =>
    Discipline(
        id: Int64(id),
        competitionId: competitionId ?? ours,
        distanceM: distance,
        stroke: Stroke.STROKE_FREESTYLE,
        laneCount: 6,
        position: position,
        revision: Int64(revision));

Club club(int id, String name, {int revision = 1, Int64? competitionId}) =>
    Club(id: Int64(id), competitionId: competitionId ?? ours, name: name, revision: Int64(revision));

Participant participant(int id, String first, String last, {int revision = 1, Int64? competitionId}) => Participant(
    id: Int64(id),
    competitionId: competitionId ?? ours,
    firstName: first,
    lastName: last,
    birthYear: 2014,
    gender: Gender.GENDER_FEMALE,
    revision: Int64(revision));

DisciplineHeats heats(int disciplineId, int revision, {List<int> swimmers = const [], Int64? competitionId}) =>
    DisciplineHeats(
      disciplineId: Int64(disciplineId),
      competitionId: competitionId ?? ours,
      revision: Int64(revision),
      heats: [
        if (swimmers.isNotEmpty)
          Heat(number: 1, ageGroupIndex: 0, gender: Gender.GENDER_FEMALE, lanes: [
            for (final (i, id) in swimmers.indexed) LaneAssignment(lane: i + 1, participantId: Int64(id)),
          ]),
      ],
    );

Result result(int disciplineId, int participantId, int revision, {int timeMs = 30000, Int64? competitionId}) =>
    Result(
        competitionId: competitionId ?? ours,
        disciplineId: Int64(disciplineId),
        participantId: Int64(participantId),
        status: ResultStatus.RESULT_STATUS_OK,
        timeMs: timeMs,
        revision: Int64(revision));

Event at(int revision, Event payload) => payload..revision = Int64(revision);
