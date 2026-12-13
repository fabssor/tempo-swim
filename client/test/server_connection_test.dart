import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tempo_client/src/api/api_client.dart';
import 'package:tempo_client/src/connection/server_connection.dart';
import 'package:tempo_client/src/generated/tempo/v1/api.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/events.pb.dart';

import 'support.dart';

// Connecting to a server (a small local stand-in for /info and /events).

class InfoServer {
  late final HttpServer _server;
  final _streams = <HttpResponse>[];
  final eventRequests = <HttpHeaders>[];

  /// The server instance the event stream says it is; /info always says 'A'.
  var streamInstance = 'A';

  int get port => _server.port;

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server.listen((request) {
      final response = request.response;
      switch (request.uri.path) {
        case '/api/v1/info':
          response.headers.contentType = ContentType.json;
          response.write(jsonEncode(
              ServerInfo(serverName: 'pool', version: '1.0.0', instanceId: 'A', revision: Int64(42)).toProto3Json()));
          unawaited(response.close());
        case '/api/v1/events':
          eventRequests.add(request.headers);
          response
            ..bufferOutput = false
            ..headers.contentType = ContentType('text', 'event-stream')
            ..write(
                'data: ${jsonEncode(Event(hello: Hello(instanceId: streamInstance, revision: Int64(42))).toProto3Json())}\n\n');
          _streams.add(response);
        default:
          response.statusCode = HttpStatus.notFound;
          unawaited(response.close());
      }
    });
    addTearDown(() => _server.close(force: true));
  }

  /// Ends the open event streams, like a network failure.
  Future<void> dropStreams() async {
    final open = [..._streams];
    _streams.clear();
    for (final response in open) {
      await response.close();
    }
  }
}

ProviderContainer newContainer() {
  final container = ProviderContainer(overrides: [clientNameProvider.overrideWithValue('Laptop')]);
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('connects, follows the live connection and disconnects', () async {
    final server = InfoServer();
    await server.start();
    final container = newContainer();
    ServerConnection connection() => container.read(connectionProvider);

    await container.read(connectionProvider.notifier).connect('127.0.0.1', server.port);
    expect(connection().isConnected, isTrue);
    expect(connection().info?.serverName, 'pool');
    expect(connection().local, isNull);
    expect(container.read(apiProvider).baseUri.port, server.port);
    await eventually(() => server.eventRequests.length == 1);
    expect(server.eventRequests.single.value('x-client-name'), 'Laptop');
    await eventually(() => connection().status == ConnectionStatus.connected);

    // A lost event stream shows as reconnecting, then connected again.
    await server.dropStreams();
    await eventually(() => connection().status == ConnectionStatus.reconnecting);
    expect(connection().isConnected, isTrue, reason: 'the REST client stays usable');
    await eventually(() => connection().status == ConnectionStatus.connected, timeout: const Duration(seconds: 5));

    await container.read(connectionProvider.notifier).disconnect();
    expect(connection().status, ConnectionStatus.disconnected);
    expect(connection().isConnected, isFalse);
    expect(() => container.read(apiProvider), throwsA(predicate((e) => '$e'.contains('not connected'))));
  });

  // Changes made while the event stream was still connecting would be missing
  // from what was loaded in the meantime.
  test('the first event stream resumes from the revision read on connecting', () async {
    final server = InfoServer();
    await server.start();
    final container = newContainer();
    await container.read(connectionProvider.notifier).connect('127.0.0.1', server.port);
    await eventually(() => server.eventRequests.length == 1);
    expect(server.eventRequests.single.value('last-event-id'), '42');
  });

  test('a server restarted while connecting makes the listeners reload', () async {
    final server = InfoServer()..streamInstance = 'B';
    await server.start();
    final container = newContainer();
    await container.read(connectionProvider.notifier).connect('127.0.0.1', server.port);
    final received = <Event>[];
    container.read(eventStreamProvider).events.listen(received.add);
    await eventually(() => received.any((e) => e.hasResyncRequired()));
  });

  test('an unreachable server leaves it disconnected', () async {
    // A port that was free a moment ago.
    final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = socket.port;
    await socket.close();
    final container = newContainer();

    await expectLater(
      container.read(connectionProvider.notifier).connect('127.0.0.1', port),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'network')),
    );
    expect(container.read(connectionProvider).status, ConnectionStatus.disconnected);
    expect(container.read(connectionProvider).isConnected, isFalse);
  });

  test('connecting again replaces the previous connection', () async {
    final first = InfoServer();
    final second = InfoServer();
    await first.start();
    await second.start();
    final container = newContainer();
    final notifier = container.read(connectionProvider.notifier);

    await notifier.connect('127.0.0.1', first.port);
    final firstApi = container.read(apiProvider);
    await notifier.connect('127.0.0.1', second.port);
    expect(container.read(apiProvider), isNot(same(firstApi)));
    expect(container.read(apiProvider).baseUri.port, second.port);
    await eventually(() => container.read(connectionProvider).status == ConnectionStatus.connected);
  });
}
