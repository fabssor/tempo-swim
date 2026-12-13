import 'dart:async';
import 'dart:convert';

import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:protobuf/protobuf.dart';
import 'package:tempo_client/src/api/api_client.dart';
import 'package:tempo_client/src/connection/server_connection.dart';
import 'package:tempo_client/src/features/competition/competition_provider.dart';
import 'package:tempo_client/src/features/heats/heats_provider.dart';
import 'package:tempo_client/src/features/participants/participants_provider.dart';
import 'package:tempo_client/src/features/results/results_provider.dart';
import 'package:tempo_client/src/generated/tempo/v1/api.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/events.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/heat.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/participant.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/result.pb.dart';

import 'support.dart';

// How server data is loaded and kept live (LiveNotifier), with a fake REST
// server and live events sent by the test.

/// Answers the REST requests of competition 1 from the lists below.
class FakeServer {
  var clubs = <Club>[];
  var disciplines = <Discipline>[];
  var heatsList = <DisciplineHeats>[];
  var results = <Result>[];
  var revision = 100;
  final requests = <String>[];

  /// While set, reads wait for it to complete.
  Completer<void>? hold;

  /// While set, writes fail with this message.
  String? rejectWrites;

  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path.replaceFirst('/api/v1/', '');
    requests.add('${request.method} $path');
    http.Response ok(GeneratedMessage message, [int status = 200]) =>
        http.Response(jsonEncode(message.toProto3Json()), status);

    if (request.method == 'GET') {
      await hold?.future;
    } else if (rejectWrites != null) {
      return http.Response(jsonEncode({'code': 'invalid_argument', 'message': rejectWrites}), 400);
    }
    switch ((request.method, path)) {
      case ('GET', 'competitions/1'):
        return ok(CompetitionDetails(competition: Competition(id: ours, revision: Int64(1)), disciplines: disciplines));
      case ('GET', 'competitions/1/clubs'):
        return ok(ClubList(clubs: clubs));
      case ('GET', 'competitions/1/participants'):
        return ok(ParticipantList());
      case ('POST', 'competitions/1/clubs'):
        final body = CreateClubRequest()..mergeFromProto3Json(jsonDecode(request.body));
        final created = club(clubs.length + 1, body.name, revision: ++revision);
        clubs = [...clubs, created];
        return ok(created, 201);
      case ('GET', 'competitions/1/heats'):
        return ok(HeatsList(disciplines: heatsList));
      case ('GET', 'competitions/1/results'):
        return ok(ResultList(results: results));
      case ('PUT', 'disciplines/10/results/1'):
        final body = SetResultRequest()..mergeFromProto3Json(jsonDecode(request.body));
        return ok(result(10, 1, ++revision, timeMs: body.timeMs));
      case ('DELETE', 'disciplines/10/results/1'):
        return http.Response('', 204);
    }
    return http.Response(jsonEncode({'code': 'not_found', 'message': ApiClient.unknownEndpointMessage}), 404);
  }
}

typedef Live = ({ProviderContainer container, FakeServer server, FakeEventStream events});

Live setUpLive() {
  final server = FakeServer();
  final events = FakeEventStream();
  final container = ProviderContainer(overrides: [
    apiProvider.overrideWithValue(
        ApiClient(Uri.parse('http://fake'), clientName: 'test', httpClient: MockClient(server.handle))),
    eventStreamProvider.overrideWithValue(events),
  ]);
  addTearDown(container.dispose);
  return (container: container, server: server, events: events);
}

Event clubChanged(int revision, Club c) => at(revision, Event(clubChanged: ClubChanged(club: c)));

void main() {
  final roster = rosterProvider(ours);
  List<String> clubNames(ProviderContainer container) =>
      container.read(roster).value!.clubs.map((c) => c.name).toList();

  test('events that arrive while loading are applied afterwards', () async {
    final (:container, :server, :events) = setUpLive();
    server.clubs = [club(1, 'Alpha', revision: 5)];
    server.hold = Completer();
    container.listen(roster, (_, _) {});
    await pumpEventQueue();
    expect(container.read(roster).isLoading, isTrue);

    // One already in the loaded data, one newer.
    events.send(clubChanged(5, club(1, 'Alpha', revision: 5)));
    events.send(clubChanged(6, club(2, 'Beta', revision: 6)));
    server.hold!.complete();
    await container.read(roster.future);
    expect(clubNames(container), ['Alpha', 'Beta']);
  });

  test('later events update the data; events that change nothing do not notify', () async {
    final (:container, :server, :events) = setUpLive();
    server.clubs = [club(1, 'Alpha', revision: 5)];
    var notifications = 0;
    container.listen(roster, (_, _) => notifications++);
    await container.read(roster.future);
    notifications = 0;

    events.send(clubChanged(5, club(1, 'Alpha', revision: 5)));
    expect(notifications, 0);
    events.send(clubChanged(7, club(1, 'Alpha Club', revision: 7)));
    expect(notifications, 1);
    expect(clubNames(container), ['Alpha Club']);
  });

  test('a resync loads everything again', () async {
    final (:container, :server, :events) = setUpLive();
    server.clubs = [club(1, 'Alpha')];
    container.listen(roster, (_, _) {});
    await container.read(roster.future);

    server.clubs = [club(1, 'Alpha'), club(2, 'Beta')];
    events.send(Event(resyncRequired: ResyncRequired()));
    await pumpEventQueue();
    await container.read(roster.future);
    expect(clubNames(container), ['Alpha', 'Beta']);
    expect(server.requests.where((r) => r == 'GET competitions/1/clubs'), hasLength(2));
  });

  test('the event subscription ends with the provider', () async {
    final (:container, :server, :events) = setUpLive();
    final subscription = container.listen(roster, (_, _) {});
    await container.read(roster.future);
    expect(events.hasListeners, isTrue);

    subscription.close();
    await pumpEventQueue();
    expect(events.hasListeners, isFalse);
  });

  test('own changes show as soon as the server confirms them', () async {
    final (:container, :server, :events) = setUpLive();
    container.listen(roster, (_, _) {});
    await container.read(roster.future);

    final created = await container.read(roster.notifier).addClub('Gamma');
    expect(clubNames(container), ['Gamma']);
    // Its live event comes later and changes nothing.
    events.send(clubChanged(created.revision.toInt(), created));
    expect(clubNames(container), ['Gamma']);
  });

  test('a rejected heat change is undone', () async {
    final (:container, :server, :events) = setUpLive();
    final provider = heatsProvider(ours);
    server.heatsList = [heats(10, 5, swimmers: [1, 2])];
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    List<int> lanes() => container.read(provider).value!.of(Int64(10)).single.lanes.map((l) => l.lane).toList();

    server.rejectWrites = 'lane 7 does not exist';
    final change = container.read(provider.notifier).set(Int64(10), [
      Heat(number: 1, ageGroupIndex: 0, gender: Gender.GENDER_FEMALE, lanes: [
        LaneAssignment(lane: 7, participantId: Int64(1)),
      ]),
    ]);
    expect(lanes(), [7], reason: 'shown at once');
    await expectLater(change, throwsA(isA<ApiException>().having((e) => e.message, 'message', 'lane 7 does not exist')));
    await pumpEventQueue();
    await container.read(provider.future);
    expect(lanes(), [1, 2]);
  });

  test('a rejected reorder is undone', () async {
    final (:container, :server, :events) = setUpLive();
    final provider = competitionProvider(ours);
    server.disciplines = [discipline(10, 0), discipline(11, 1)];
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    List<Int64> order() => container.read(provider).value!.disciplines.map((d) => d.id).toList();

    server.rejectWrites = 'heats exist';
    final move = container.read(provider.notifier).moveDiscipline(0, 1);
    expect(order(), [Int64(11), Int64(10)], reason: 'shown at once');
    await expectLater(move, throwsA(isA<ApiException>()));
    await pumpEventQueue();
    await container.read(provider.future);
    expect(order(), [Int64(10), Int64(11)]);
  });

  test('entered and cleared results show at once', () async {
    final (:container, :server, :events) = setUpLive();
    final provider = resultsProvider(ours);
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    final notifier = container.read(provider.notifier);

    await notifier.enter(Int64(10), Int64(1), (status: ResultStatus.RESULT_STATUS_OK, timeMs: 31250));
    expect(container.read(provider).value!.of(Int64(10), Int64(1))?.timeMs, 31250);
    await notifier.clear(Int64(10), Int64(1));
    expect(container.read(provider).value!.has(Int64(1), Int64(10)), isFalse);
    expect(server.requests, ['GET competitions/1/results', 'PUT disciplines/10/results/1', 'DELETE disciplines/10/results/1']);
  });
}
