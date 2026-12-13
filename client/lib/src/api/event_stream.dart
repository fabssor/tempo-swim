import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../generated/tempo/v1/api.pb.dart';
import '../generated/tempo/v1/events.pb.dart';
import 'sse.dart';

enum EventStreamStatus { connecting, connected, reconnecting, closed }

/// Live connection to `GET /api/v1/events` (server-sent events).
///
/// Reconnects automatically. On reconnect it sends `Last-Event-ID`, so the
/// server replays every missed event (or sends `resyncRequired`).
class EventStream {
  /// [since]: the server as read before this client loads any data. The first
  /// connect then replays the changes made since, so none are lost while it is
  /// still connecting.
  EventStream(this.uri, {Map<String, String> headers = const {}, ServerInfo? since})
      : _headers = Map.of(headers),
        _lastEventId = since?.revision.toString(),
        _instanceId = since?.instanceId;

  final Uri uri;
  final Map<String, String> _headers;

  /// The server sends a keep-alive comment every 15 s. If nothing arrives for
  /// this long, the connection is considered dead.
  static const _idleTimeout = Duration(seconds: 40);

  final _events = StreamController<Event>.broadcast();
  final status = ValueNotifier(EventStreamStatus.connecting);

  String? _lastEventId;
  String? _helloRevision;
  String? _instanceId;
  http.Client? _client;
  bool _closed = false;

  Stream<Event> get events => _events.stream;

  void start() => unawaited(_run());

  Future<void> close() async {
    _closed = true;
    _client?.close();
    status.value = EventStreamStatus.closed;
    await _events.close();
  }

  Future<void> _run() async {
    var retryDelay = const Duration(seconds: 1);
    while (!_closed) {
      final client = _client = http.Client();
      try {
        final request = http.Request('GET', uri)
          ..headers.addAll(_headers)
          ..headers['Accept'] = 'text/event-stream'
          ..headers.addAll({'Last-Event-ID': ?_lastEventId});
        final response = await client.send(request).timeout(const Duration(seconds: 5));
        if (response.statusCode != 200) {
          throw http.ClientException('HTTP ${response.statusCode}', uri);
        }
        status.value = EventStreamStatus.connected;
        retryDelay = const Duration(seconds: 1);

        final messages = response.stream
            .timeout(_idleTimeout)
            .transform(utf8.decoder)
            .transform(const LineSplitter())
            .transform(const SseTransformer());
        await for (final message in messages) {
          _handle(message);
        }
      } catch (e) {
        if (!_closed) {
          debugPrint('event stream: $e');
        }
      } finally {
        client.close();
      }
      if (_closed) {
        break;
      }
      status.value = EventStreamStatus.reconnecting;
      await Future<void>.delayed(retryDelay);
      retryDelay = Duration(seconds: min(retryDelay.inSeconds * 2, 10));
    }
  }

  void _handle(SseMessage message) {
    final event = Event()
      ..mergeFromProto3Json(jsonDecode(message.data), ignoreUnknownFields: true);

    if (message.id != null) {
      _lastEventId = message.id;
    } else if (event.hasHello()) {
      _helloRevision = event.hello.revision.toString();
      // First connect: we start at the server's current revision.
      _lastEventId ??= _helloRevision;
      final previousInstance = _instanceId;
      _instanceId = event.hello.instanceId;
      if (previousInstance != null && previousInstance != _instanceId) {
        // Restarted server, possibly with a different database: listeners
        // must not trust their data. Report it like a server-side resync.
        _emit(event);
        _lastEventId = _helloRevision;
        _emit(Event(resyncRequired: ResyncRequired()));
        return;
      }
    } else if (event.hasResyncRequired()) {
      // The listeners reload everything, which includes all changes up to the
      // hello revision of this stream; continue from there.
      _lastEventId = _helloRevision;
    }
    _emit(event);
  }

  void _emit(Event event) {
    if (!_events.isClosed) {
      _events.add(event);
    }
  }
}
