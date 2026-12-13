import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../api/event_stream.dart';
import '../generated/tempo/v1/api.pb.dart';
import 'local_server.dart';

enum ConnectionStatus { disconnected, connecting, connected, reconnecting }

/// State of the connection to one Tempo server.
@immutable
class ServerConnection {
  const ServerConnection({
    required this.status,
    this.api,
    this.eventStream,
    this.info,
    this.local,
    this.error,
  });

  const ServerConnection.disconnected({String? error})
      : this(status: ConnectionStatus.disconnected, error: error);

  final ConnectionStatus status;

  /// REST client; null while disconnected.
  final ApiClient? api;

  /// Live events; null while disconnected.
  final EventStream? eventStream;

  final ServerInfo? info;

  /// Set when the data lives on this computer (started by this app) rather
  /// than on a server elsewhere.
  final LocalHosting? local;

  /// Why the connection ended, if it ended on its own.
  final String? error;

  bool get isConnected => api != null;

  ServerConnection withStatus(ConnectionStatus status) => ServerConnection(
      status: status, api: api, eventStream: eventStream, info: info, local: local);
}

/// The data folder this app opened itself.
@immutable
class LocalHosting {
  const LocalHosting({required this.dataFolder, required this.shareOnNetwork, required this.port});

  final String dataFolder;
  final bool shareOnNetwork;
  final int port;
}

/// Name shown in the server's change log. Overridden in tests.
final clientNameProvider = Provider<String>((ref) {
  try {
    return Platform.localHostname;
  } catch (_) {
    return 'unknown';
  }
});

final connectionProvider =
    NotifierProvider<ConnectionNotifier, ServerConnection>(ConnectionNotifier.new);

/// The REST client of the current connection. Only use below the connect page.
final apiProvider = Provider<ApiClient>((ref) {
  final api = ref.watch(connectionProvider.select((c) => c.api));
  if (api == null) throw StateError('not connected');
  return api;
});

/// The live event stream of the current connection.
final eventStreamProvider = Provider<EventStream>((ref) {
  final stream = ref.watch(connectionProvider.select((c) => c.eventStream));
  if (stream == null) throw StateError('not connected');
  return stream;
});

class ConnectionNotifier extends Notifier<ServerConnection> {
  // Kept outside of `state`, which must not be read while disposing.
  ApiClient? _api;
  EventStream? _stream;
  VoidCallback? _statusListener;
  LocalServer? _localServer;

  @override
  ServerConnection build() {
    ref.onDispose(_close);
    return const ServerConnection.disconnected();
  }

  /// Connects to `http://host:port`. Throws [ApiException] if the server is
  /// not reachable.
  Future<void> connect(String host, int port) async {
    await disconnect();
    state = const ServerConnection(status: ConnectionStatus.connecting);
    await _open(host, port);
  }

  /// Opens the data in [dataFolder] on this computer: starts the bundled
  /// server for it and connects. With [shareOnNetwork] other devices on the
  /// network can connect too; otherwise only this computer can.
  /// Throws [LocalServerException] if it cannot be started.
  Future<void> openLocal({
    required String binary,
    required String dataFolder,
    required bool shareOnNetwork,
  }) async {
    await disconnect();
    state = const ServerConnection(status: ConnectionStatus.connecting);
    final LocalServer server;
    try {
      server = await LocalServer.start(
          binary: binary, dataFolder: dataFolder, shareOnNetwork: shareOnNetwork);
    } catch (_) {
      state = const ServerConnection.disconnected();
      rethrow;
    }
    _localServer = server;
    unawaited(server.exitCode.then((_) {
      if (identical(_localServer, server) && server.crashed) {
        _localServer = null;
        state = ServerConnection.disconnected(
            error: 'The data on this computer was closed unexpectedly.\n${server.recentOutput}');
        unawaited(_close());
      }
    }));
    try {
      await _open('127.0.0.1', server.port,
          local: LocalHosting(
              dataFolder: server.dataFolder, shareOnNetwork: shareOnNetwork, port: server.port));
    } catch (_) {
      await _stopLocalServer();
      rethrow;
    }
  }

  Future<void> _open(String host, int port, {LocalHosting? local}) async {
    final api = ApiClient(Uri(scheme: 'http', host: host, port: port),
        clientName: ref.read(clientNameProvider));
    final ServerInfo info;
    try {
      info = await api.getInfo();
    } catch (_) {
      api.close();
      state = const ServerConnection.disconnected();
      rethrow;
    }

    final stream = EventStream(api.uri('events'), headers: {'X-Client-Name': api.clientName}, since: info);
    void onStatus() => state = state.withStatus(switch (stream.status.value) {
          EventStreamStatus.connected => ConnectionStatus.connected,
          EventStreamStatus.closed => ConnectionStatus.disconnected,
          _ => ConnectionStatus.reconnecting,
        });
    stream.status.addListener(onStatus);
    _statusListener = onStatus;
    _api = api;
    _stream = stream;
    state = ServerConnection(
        status: ConnectionStatus.connected,
        api: api,
        eventStream: stream,
        info: info,
        local: local);
    stream.start();
  }

  Future<void> disconnect() async {
    state = const ServerConnection.disconnected();
    await _close();
  }

  Future<void> _stopLocalServer() async {
    final server = _localServer;
    _localServer = null;
    await server?.stop();
  }

  Future<void> _close() async {
    final api = _api;
    final stream = _stream;
    _api = null;
    _stream = null;
    if (_statusListener case final listener?) stream?.status.removeListener(listener);
    _statusListener = null;
    api?.close();
    await stream?.close();
    await _stopLocalServer();
  }
}
