import 'dart:convert';

import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tempo_client/src/api/api_client.dart';
import 'package:tempo_client/src/features/participants/participants_provider.dart';
import 'package:tempo_client/src/generated/tempo/v1/api.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/heat.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/participant.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/result.pb.dart';

/// An API client whose server knows no route at all, like a server built
/// before the routes this app uses.
ApiClient outdatedServer() => ApiClient(
      Uri.parse('http://tempo.test'),
      clientName: 'test',
      httpClient: MockClient((_) async => http.Response(
            jsonEncode({'code': 'not_found', 'message': ApiClient.unknownEndpointMessage}),
            404,
          )),
    );

void main() {
  test('an unknown endpoint is reported as an outdated server', () async {
    await expectLater(
      outdatedServer().listClubs(Int64(1)),
      throwsA(isA<ApiException>()
          .having((e) => e.code, 'code', 'unknown_endpoint')
          .having((e) => e.message, 'message', contains('older than this app'))
          .having((e) => e.message, 'message', contains('GET competitions/1/clubs'))),
    );
  });

  test('other 404s keep the server message', () async {
    final api = ApiClient(Uri.parse('http://tempo.test'),
        clientName: 'test',
        httpClient: MockClient((_) async =>
            http.Response(jsonEncode({'code': 'not_found', 'message': 'competition 7 not found'}), 404)));
    await expectLater(
      api.getCompetition(Int64(7)),
      throwsA(isA<ApiException>()
          .having((e) => e.code, 'code', 'not_found')
          .having((e) => e.message, 'message', 'competition 7 not found')),
    );
  });

  test('loading the roster reports the request error itself', () async {
    // Not wrapped in "ParallelWaitError(2 errors): ...".
    await expectLater(
      RosterNotifier(Int64(1)).load(outdatedServer()),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'unknown_endpoint')),
    );
  });

  group('requests', () {
    final requests = <http.Request>[];
    final api = ApiClient(Uri.parse('http://tempo.test:8080'),
        clientName: 'Laptop',
        httpClient: MockClient((request) async {
          requests.add(request);
          return http.Response(request.method == 'DELETE' ? '' : '{}', request.method == 'DELETE' ? 204 : 200);
        }));
    setUp(requests.clear);

    final id = Int64(7);
    final heat = Heat(
        number: 1,
        ageGroupIndex: 0,
        gender: Gender.GENDER_FEMALE,
        lanes: [LaneAssignment(lane: 3, participantId: Int64(9))]);
    // Request line, the fields the body must have (null: no body), and the call.
    final cases = <(String, Map<String, Object?>?, Future<Object?> Function())>[
      ('GET info', null, api.getInfo),
      ('GET competitions', null, api.listCompetitions),
      ('GET competitions/7', null, () => api.getCompetition(id)),
      (
        'POST competitions',
        {'name': 'Meet', 'date': '2027-01-02', 'location': 'Pool'},
        () => api.createCompetition(CreateCompetitionRequest(name: 'Meet', date: '2027-01-02', location: 'Pool')),
      ),
      ('PUT competitions/7', {'name': 'Meet'}, () => api.updateCompetition(id, UpdateCompetitionRequest(name: 'Meet'))),
      ('DELETE competitions/7', null, () => api.deleteCompetition(id)),
      (
        'PUT competitions/7/age-groups',
        {
          'ageGroups': [
            {'maxAge': 9},
            {'minAge': 10},
          ],
        },
        () => api.setAgeGroups(id, [AgeGroup(maxAge: 9), AgeGroup(minAge: 10)]),
      ),
      (
        'POST competitions/7/disciplines',
        {'distanceM': 50, 'stroke': 'STROKE_FREESTYLE', 'laneCount': 6},
        () => api.createDiscipline(
            id, CreateDisciplineRequest(distanceM: 50, stroke: Stroke.STROKE_FREESTYLE, laneCount: 6)),
      ),
      (
        'PUT disciplines/7',
        {'distanceM': 100, 'stroke': 'STROKE_MEDLEY', 'laneCount': 8},
        () => api.updateDiscipline(
            id, UpdateDisciplineRequest(distanceM: 100, stroke: Stroke.STROKE_MEDLEY, laneCount: 8)),
      ),
      ('DELETE disciplines/7', null, () => api.deleteDiscipline(id)),
      (
        'PUT competitions/7/discipline-order',
        {
          'disciplineIds': ['2', '1'],
        },
        () => api.setDisciplineOrder(id, [Int64(2), Int64(1)]),
      ),
      ('GET competitions/7/clubs', null, () => api.listClubs(id)),
      ('POST competitions/7/clubs', {'name': 'Sharks'}, () => api.createClub(id, 'Sharks')),
      ('PUT clubs/7', {'name': 'SC Sharks'}, () => api.updateClub(id, 'SC Sharks')),
      ('DELETE clubs/7', null, () => api.deleteClub(id)),
      ('GET competitions/7/participants', null, () => api.listParticipants(id)),
      (
        'POST competitions/7/participants',
        {
          'firstName': 'Anna',
          'lastName': 'Adler',
          'birthYear': 2014,
          'gender': 'GENDER_FEMALE',
          'clubId': '3',
          'disciplineIds': ['4'],
        },
        () => api.createParticipant(
            id,
            CreateParticipantRequest(
                firstName: 'Anna',
                lastName: 'Adler',
                birthYear: 2014,
                gender: Gender.GENDER_FEMALE,
                clubId: Int64(3),
                disciplineIds: [Int64(4)])),
      ),
      (
        'PUT participants/7',
        {'firstName': 'Ben', 'gender': 'GENDER_MALE'},
        () => api.updateParticipant(id, UpdateParticipantRequest(firstName: 'Ben', gender: Gender.GENDER_MALE)),
      ),
      ('DELETE participants/7', null, () => api.deleteParticipant(id)),
      (
        'PUT participants/7/disciplines',
        {
          'disciplineIds': ['3', '5'],
        },
        () => api.setRegistrations(id, [Int64(3), Int64(5)]),
      ),
      (
        'POST competitions/7/participant-import',
        {
          'sourceCompetitionId': '2',
          'participantIds': ['5'],
        },
        () => api.importParticipants(id, sourceCompetitionId: Int64(2), participantIds: [Int64(5)]),
      ),
      ('GET competitions/7/heats', null, () => api.listHeats(id)),
      ('POST disciplines/7/heats/seed', {}, () => api.seedHeats(id)),
      (
        'PUT disciplines/7/heats',
        {
          'heats': [heat.toProto3Json()],
        },
        () => api.setHeats(id, [heat]),
      ),
      ('GET competitions/7/results', null, () => api.listResults(id)),
      (
        'PUT disciplines/7/results/9',
        {'status': 'RESULT_STATUS_OK', 'timeMs': 31250},
        () => api.setResult(id, Int64(9), SetResultRequest(status: ResultStatus.RESULT_STATUS_OK, timeMs: 31250)),
      ),
      ('DELETE disciplines/7/results/9', null, () => api.deleteResult(id, Int64(9))),
    ];

    for (final (line, body, call) in cases) {
      test(line, () async {
        await call();
        final request = requests.single;
        expect('${request.method} ${request.url.path.replaceFirst('/api/v1/', '')}', line);
        expect(request.url.origin, 'http://tempo.test:8080');
        expect(request.headers['X-Client-Name'], 'Laptop');
        if (body == null) {
          expect(request.body, isEmpty);
        } else {
          final sent = jsonDecode(request.body) as Map<String, Object?>;
          expect(sent, body.isEmpty ? isEmpty : allOf([for (final e in body.entries) containsPair(e.key, e.value)]));
        }
      });
    }
  });

  group('responses', () {
    ApiClient answering(http.Response response) =>
        ApiClient(Uri.parse('http://tempo.test'), clientName: 'test', httpClient: MockClient((_) async => response));

    test('are read as proto3 JSON; fields this app does not know are ignored', () async {
      final api = answering(http.Response(
          jsonEncode({
            'competitions': [
              {'id': '3', 'name': 'Meet', 'ageGroups': [{'maxAge': 9}], 'streamUrl': 'x'},
            ],
          }),
          200));
      final list = await api.listCompetitions();
      expect(list.single.id, Int64(3));
      expect(list.single.ageGroups.single.hasMinAge(), isFalse);
      expect(list.single.ageGroups.single.maxAge, 9);
    });

    test('UTF-8 text without a charset header', () async {
      final api = answering(http.Response.bytes(utf8.encode('{"name":"Müller"}'), 200));
      expect((await api.updateClub(Int64(1), 'Müller')).name, 'Müller');
    });

    test('errors carry the server code and message', () async {
      final api = answering(
          http.Response(jsonEncode({'code': 'invalid_argument', 'message': 'name must not be empty'}), 400));
      await expectLater(
        api.createClub(Int64(1), ''),
        throwsA(isA<ApiException>()
            .having((e) => e.code, 'code', 'invalid_argument')
            .having((e) => e.message, 'message', 'name must not be empty')
            .having((e) => e.statusCode, 'statusCode', 400)),
      );
    });

    test('an answer that is not from a Tempo server says so, with the status', () async {
      final api = answering(http.Response('<html>Bad Gateway</html>', 502));
      await expectLater(
        api.listCompetitions(),
        throwsA(isA<ApiException>()
            .having((e) => e.code, 'code', 'invalid_response')
            .having((e) => e.message, 'message', contains('HTTP 502'))
            .having((e) => e.statusCode, 'statusCode', 502)),
      );
      // Also when it answers 200 with something else.
      await expectLater(
        answering(http.Response('<html>Router login</html>', 200)).getInfo(),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', 'invalid_response')),
      );
    });

    test('no answer is a network error', () async {
      final api = ApiClient(Uri.parse('http://tempo.test'),
          clientName: 'test', httpClient: MockClient((_) async => throw http.ClientException('Connection refused')));
      await expectLater(
        api.getInfo(),
        throwsA(isA<ApiException>()
            .having((e) => e.code, 'code', 'network')
            .having((e) => e.statusCode, 'statusCode', isNull)
            .having((e) => e.message, 'message', contains('Server not reachable'))
            .having((e) => e.address, 'address', 'tempo.test')),
      );
    });
  });
}
