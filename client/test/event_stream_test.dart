import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tempo_client/src/api/event_stream.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/events.pb.dart';

import 'support.dart';

// The live event stream against a small local SSE server: reconnects, the
// Last-Event-ID it resumes from, and restarted servers. Each reconnect waits
// about a second, as in the app.

/// Serves `GET /events`; [onConnect] says what each new connection receives.
class SseServer {
  late final HttpServer _server;
  final _open = <HttpResponse>[];

  /// `Last-Event-ID` of every connection, in order (null: none sent).
  final lastEventIds = <String?>[];
  final clientNames = <String?>[];

  /// Called with the number of the connection (from 1). Return false to
  /// answer with an error instead.
  late bool Function(int connection, HttpResponse response) onConnect;

  Future<Uri> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server.listen((request) {
      lastEventIds.add(request.headers.value('last-event-id'));
      clientNames.add(request.headers.value('x-client-name'));
      final response = request.response..bufferOutput = false;
      response.headers.contentType = ContentType('text', 'event-stream');
      if (!onConnect(lastEventIds.length, response)) {
        response.statusCode = HttpStatus.serviceUnavailable;
        unawaited(response.close());
        return;
      }
      _open.add(response);
    });
    addTearDown(() => _server.close(force: true));
    return Uri.parse('http://127.0.0.1:${_server.port}/api/v1/events');
  }

  /// Sends an event; data changes carry their revision as `id:`.
  void send(HttpResponse response, Event event) {
    if (event.revision > 0) response.write('id: ${event.revision}\n');
    response.write('data: ${jsonEncode(event.toProto3Json())}\n\n');
  }

  void hello(HttpResponse response, String instance, int revision) =>
      send(response, Event(hello: Hello(instanceId: instance, revision: Int64(revision))));

  void change(HttpResponse response, int revision) => send(
      response,
      Event(
          revision: Int64(revision),
          competitionChanged: CompetitionChanged(competition: Competition(id: Int64(revision)))));

  /// Ends every open connection, like a network failure.
  Future<void> drop() async {
    final open = [..._open];
    _open.clear();
    for (final response in open) {
      await response.close();
    }
  }
}

/// A started stream that records what it emits.
({EventStream stream, List<String> received}) listen(Uri uri) {
  final stream = EventStream(uri, headers: {'X-Client-Name': 'test'});
  final received = <String>[];
  stream.events.listen((e) => received.add(switch (e.whichPayload()) {
        Event_Payload.hello => 'hello ${e.hello.instanceId} ${e.hello.revision}',
        Event_Payload.resyncRequired => 'resync',
        _ => '${e.revision}',
      }));
  stream.start();
  addTearDown(stream.close);
  return (stream: stream, received: received);
}

const reconnect = Duration(seconds: 5);

void main() {
  test('resumes after a lost connection from the last event', () async {
    final server = SseServer();
    server.onConnect = (connection, response) {
      if (connection == 1) {
        server.hello(response, 'A', 5);
        server.change(response, 6);
        server.change(response, 7);
      } else {
        server.hello(response, 'A', 8);
        server.change(response, 8); // missed while disconnected
      }
      return true;
    };
    final (:stream, :received) = listen(await server.start());

    await eventually(() => received.length == 3);
    expect(received, ['hello A 5', '6', '7']);
    expect(stream.status.value, EventStreamStatus.connected);

    await server.drop();
    await eventually(() => stream.status.value == EventStreamStatus.reconnecting);
    await eventually(() => received.length == 5, timeout: reconnect);
    expect(received.skip(3), ['hello A 8', '8']);
    expect(server.lastEventIds, [null, '7']);
    expect(server.clientNames, ['test', 'test']);
    expect(stream.status.value, EventStreamStatus.connected);
  });

  test('a restarted server makes the listeners reload', () async {
    final server = SseServer();
    server.onConnect = (connection, response) {
      switch (connection) {
        case 1:
          server.hello(response, 'A', 5);
          server.change(response, 6);
        case 2:
          server.hello(response, 'B', 2); // another database
        default:
          server.hello(response, 'B', 3);
      }
      return true;
    };
    final (:stream, :received) = listen(await server.start());
    await eventually(() => received.length == 2);

    await server.drop();
    await eventually(() => received.length == 4, timeout: reconnect);
    expect(received.skip(2), ['hello B 2', 'resync']);

    // From then on it continues from the new server's revision.
    await server.drop();
    await eventually(() => server.lastEventIds.length == 3, timeout: reconnect);
    expect(server.lastEventIds, [null, '6', '2']);
  });

  test('after a resync from the server it continues from the hello', () async {
    final server = SseServer();
    server.onConnect = (connection, response) {
      if (connection == 1) {
        server.hello(response, 'A', 5);
        server.change(response, 6);
      } else if (connection == 2) {
        // Too much missed: the client must reload.
        server.hello(response, 'A', 2000);
        server.send(response, Event(resyncRequired: ResyncRequired()));
      } else {
        server.hello(response, 'A', 2000);
      }
      return true;
    };
    final (:stream, :received) = listen(await server.start());
    await eventually(() => received.length == 2);

    await server.drop();
    await eventually(() => received.length == 4, timeout: reconnect);
    expect(received.skip(2), ['hello A 2000', 'resync']);

    await server.drop();
    await eventually(() => server.lastEventIds.length == 3, timeout: reconnect);
    expect(server.lastEventIds.last, '2000');
  });

  test('retries when the server answers with an error', () async {
    final server = SseServer();
    server.onConnect = (connection, response) {
      if (connection == 1) return false;
      server.hello(response, 'A', 1);
      return true;
    };
    final (:stream, :received) = listen(await server.start());

    await eventually(() => stream.status.value == EventStreamStatus.reconnecting);
    await eventually(() => received.isNotEmpty, timeout: reconnect);
    expect(stream.status.value, EventStreamStatus.connected);
  });

  test('closing ends the stream and stops reconnecting', () async {
    final server = SseServer();
    server.onConnect = (connection, response) {
      server.hello(response, 'A', 1);
      return true;
    };
    final (:stream, :received) = listen(await server.start());
    await eventually(() => received.isNotEmpty);

    final done = stream.events.isEmpty; // completes when the stream closes
    await stream.close();
    expect(stream.status.value, EventStreamStatus.closed);
    expect(await done, isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    expect(server.lastEventIds, hasLength(1));
  });
}
