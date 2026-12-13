import 'dart:convert';

import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tempo_client/src/api/api_client.dart';
import 'package:tempo_client/src/features/participants/participants_provider.dart';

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
}
