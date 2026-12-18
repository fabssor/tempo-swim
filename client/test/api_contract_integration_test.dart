// Runs against a real server, like server_integration_test.dart:
//   TEMPO_SERVER=localhost:18080 flutter test test/api_contract_integration_test.dart
@Tags(['integration'])
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:tempo_client/src/api/sse.dart';

// The HTTP contract at the wire level: status codes, error bodies, ids in
// paths and the event stream. Other test files may change data on the same
// server at the same time.

void main() {
  final server = Platform.environment['TEMPO_SERVER'];
  final skip = server == null ? 'set TEMPO_SERVER=host:port to run' : null;
  late http.Client client;

  setUp(() => client = http.Client());
  tearDown(() => client.close());

  Future<http.Response> send(String method, String path, {Object? body, Map<String, String> headers = const {}}) async {
    final request = http.Request(method, Uri.parse('http://$server/api/v1/$path'))
      ..headers['X-Client-Name'] = 'contract-test'
      ..headers.addAll(headers);
    if (body != null) request.body = body is String ? body : jsonEncode(body);
    return http.Response.fromStream(await client.send(request));
  }

  Map<String, dynamic> json(http.Response response) =>
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

  Matcher error(int status, String code) => isA<http.Response>()
      .having((r) => r.statusCode, 'statusCode', status)
      .having((r) => json(r)['code'], 'code', code)
      .having((r) => json(r)['message'], 'message', isNotEmpty);

  Future<String> newCompetition(String name) async {
    final response = await send('POST', 'competitions', body: {'name': name});
    expect(response.statusCode, 201);
    return json(response)['id'] as String;
  }

  group('contract', skip: skip, () {
    test('create 201, read 200, update 200, delete 204, then 404', () async {
      final created = await send('POST', 'competitions', body: {'name': 'Contract', 'futureField': 1});
      expect(created.statusCode, 201);
      expect(created.headers['content-type'], startsWith('application/json'));
      final body = json(created);
      expect(body['id'], isA<String>(), reason: '64-bit integers are strings');
      final id = body['id'] as String;

      expect((await send('GET', 'competitions/$id')).statusCode, 200);
      final updated = await send('PUT', 'competitions/$id', body: {'name': 'Renamed', 'date': '2027-05-01'});
      expect(updated.statusCode, 200);
      expect(json(updated), containsPair('date', '2027-05-01'));
      expect(int.parse(json(updated)['revision'] as String), greaterThan(int.parse(body['revision'] as String)));

      final deleted = await send('DELETE', 'competitions/$id');
      expect(deleted.statusCode, 204);
      expect(deleted.body, isEmpty);
      expect(await send('GET', 'competitions/$id'), error(404, 'not_found'));
      expect(await send('DELETE', 'competitions/$id'), error(404, 'not_found'));
    });

    test('invalid input is a 400 with a reason', () async {
      expect(await send('POST', 'competitions', body: {'name': '  '}), error(400, 'invalid_argument'));
      expect(await send('POST', 'competitions', body: {'name': 'X', 'date': '14.03.2027'}),
          error(400, 'invalid_argument'));
      expect(await send('POST', 'competitions', body: '{"name":'), error(400, 'invalid_json'));
      expect(await send('POST', 'competitions'), error(400, 'invalid_json'));
    });

    test('ids that are not numbers are not found; unknown routes say so', () async {
      final id = await newCompetition('Ids');
      for (final (method, path) in [
        ('GET', 'competitions/abc'),
        ('GET', 'competitions/-1'),
        ('GET', 'competitions/1.0'),
        ('DELETE', 'clubs/x'),
        ('PUT', 'disciplines/9999999999999999999999'),
        ('DELETE', 'disciplines/$id/results/abc'),
      ]) {
        expect(await send(method, path, body: method == 'PUT' ? {} : null), error(404, 'not_found'),
            reason: '$method $path');
      }

      final unknown = await send('GET', 'no-such-thing');
      expect(unknown, error(404, 'not_found'));
      expect(json(unknown)['message'], 'unknown endpoint', reason: 'clients detect outdated servers by it');
      await send('DELETE', 'competitions/$id');
    });

    test('the event stream replays from Last-Event-ID', () async {
      final info = json(await send('GET', 'info'));
      expect(info.keys, containsAll(['serverName', 'version', 'instanceId', 'revision']));
      final before = info['revision'] as String;
      final id = await newCompetition('Events');

      final request = http.Request('GET', Uri.parse('http://$server/api/v1/events'))
        ..headers['Last-Event-ID'] = before;
      final response = await client.send(request);
      expect(response.statusCode, 200);
      expect(response.headers['content-type'], startsWith('text/event-stream'));
      expect(response.headers['cache-control'], 'no-cache');

      final messages = StreamIterator(
          response.stream.transform(utf8.decoder).transform(const LineSplitter()).transform(const SseTransformer()));
      expect(await messages.moveNext(), isTrue);
      final hello = jsonDecode(messages.current.data) as Map<String, dynamic>;
      expect(messages.current.id, isNull);
      expect(hello['hello']['instanceId'], info['instanceId']);
      // This open stream is one connected device.
      expect(json(await send('GET', 'connections'))['count'], greaterThanOrEqualTo(1));

      // Our change is among the replayed ones, with its revision as id.
      String? replayedId;
      while (replayedId == null && await messages.moveNext().timeout(const Duration(seconds: 3))) {
        final event = jsonDecode(messages.current.data) as Map<String, dynamic>;
        if (event['competitionChanged']?['competition']?['id'] == id) replayedId = messages.current.id;
      }
      expect(int.parse(replayedId!), greaterThan(int.parse(before)));
      await messages.cancel();
      await send('DELETE', 'competitions/$id');
    });

    test('an invalid resume revision is rejected', () async {
      expect(await send('GET', 'events?since=abc'), error(400, 'invalid_argument'));
      expect(await send('GET', 'events', headers: {'Last-Event-ID': '-5'}), error(400, 'invalid_argument'));
    });
  });
}
