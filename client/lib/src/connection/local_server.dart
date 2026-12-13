import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Path of the server program, given at build time by scripts/run.sh:
/// `--dart-define=TEMPO_SERVER_BINARY=/path/to/tempo_server`. Release builds find
/// it next to the client instead (see [findServerBinary]).
const _serverBinaryDefine = String.fromEnvironment('TEMPO_SERVER_BINARY');

/// Port used when other devices may connect: they need a fixed address.
const sharedPort = 8080;

/// Name of the database file inside the data folder.
const databaseFileName = 'tempo.db';

/// What went wrong when opening the local data; the UI words it in the
/// user's language.
enum LocalServerProblem { folderMissing, portInUse, startFailed, openFailed }

class LocalServerException implements Exception {
  LocalServerException(this.problem, {this.port, this.detail});

  final LocalServerProblem problem;

  /// The port, for [LocalServerProblem.portInUse].
  final int? port;

  /// Technical detail (path, error or server output), not translated.
  final String? detail;

  /// English text for logs; the UI uses its own translations.
  String get message => switch (problem) {
        LocalServerProblem.folderMissing => 'The data folder does not exist.',
        LocalServerProblem.portInUse => 'Port $port is already in use by another program on this computer.',
        LocalServerProblem.startFailed => 'Could not start.',
        LocalServerProblem.openFailed => 'The data could not be opened.',
      };

  @override
  String toString() => detail == null ? message : '$message\n$detail';
}

/// The server program shipped with the client, or null if this build has none
/// (web, or a client built without the server).
String? findServerBinary() {
  if (_serverBinaryDefine.isNotEmpty) {
    return File(_serverBinaryDefine).existsSync() ? _serverBinaryDefine : null;
  }
  final name = Platform.isWindows ? 'tempo_server.exe' : 'tempo_server';
  final dir = File(Platform.resolvedExecutable).parent;
  // dist/<os>/client/tempo_client next to dist/<os>/tempo_server, or both in one folder.
  for (final candidate in [File('${dir.path}/$name'), File('${dir.parent.path}/$name')]) {
    if (candidate.existsSync()) return candidate.path;
  }
  return null;
}

/// A server process started by this app, holding the data of one folder.
/// The user never sees it as a server: it is "the data on this computer".
class LocalServer {
  LocalServer._(this._process, this.port, this.dataFolder, this.shareOnNetwork);

  final Process _process;
  final int port;
  final String dataFolder;

  /// Whether other devices on the network may connect (listens on all
  /// interfaces instead of only on loopback).
  final bool shareOnNetwork;

  final _output = ListQueue<String>();
  bool _stopping = false;

  /// Completes when the process has exited, for whatever reason.
  Future<int> get exitCode => _process.exitCode;

  /// True if the process ended without [stop] being called.
  bool get crashed => !_stopping;

  /// Starts the server for [dataFolder] and waits until it answers.
  static Future<LocalServer> start({
    required String binary,
    required String dataFolder,
    required bool shareOnNetwork,
  }) async {
    final folder = Directory(dataFolder);
    if (!folder.existsSync()) {
      throw LocalServerException(LocalServerProblem.folderMissing, detail: dataFolder);
    }
    final port = shareOnNetwork ? sharedPort : await _freeLoopbackPort();
    if (shareOnNetwork && !await _portIsFree(port)) {
      throw LocalServerException(LocalServerProblem.portInUse, port: port);
    }
    final Process process;
    try {
      process = await Process.start(binary, [
        '--host', shareOnNetwork ? '0.0.0.0' : '127.0.0.1',
        '--port', '$port',
        '--db', '${folder.path}${Platform.pathSeparator}$databaseFileName',
        '--name', Platform.localHostname,
        '--exit-on-stdin-eof',
      ], workingDirectory: folder.path);
    } on ProcessException catch (e) {
      throw LocalServerException(LocalServerProblem.startFailed, detail: e.message);
    }
    final server = LocalServer._(process, port, folder.path, shareOnNetwork);
    server._collectOutput();
    await server._waitUntilReady();
    return server;
  }

  /// Stops the process; completes once it has exited.
  Future<void> stop() async {
    if (_stopping) return;
    _stopping = true;
    // The server stops cleanly when its stdin closes (--exit-on-stdin-eof).
    await _process.stdin.close().catchError((_) {});
    final exited = await _process.exitCode.timeout(const Duration(seconds: 5), onTimeout: () {
      _process.kill();
      return -1;
    });
    if (exited == -1) await _process.exitCode;
  }

  /// The last lines the server printed, to explain a failed start.
  String get recentOutput => _output.join('\n');

  void _collectOutput() {
    void add(String line) {
      _output.add(line);
      while (_output.length > 20) {
        _output.removeFirst();
      }
    }

    // Both pipes must be read, otherwise the process blocks once they are full.
    for (final stream in [_process.stdout, _process.stderr]) {
      stream.transform(utf8.decoder).transform(const LineSplitter()).listen(add, onError: (_) {});
    }
  }

  Future<void> _waitUntilReady() async {
    var exited = false;
    unawaited(_process.exitCode.then((_) => exited = true));
    final info = Uri.parse('http://127.0.0.1:$port/api/v1/info');
    final client = http.Client();
    try {
      final deadline = DateTime.now().add(const Duration(seconds: 15));
      while (DateTime.now().isBefore(deadline)) {
        if (exited) break;
        try {
          final response = await client.get(info).timeout(const Duration(seconds: 1));
          if (response.statusCode == 200) return;
        } catch (_) {
          // Not listening yet.
        }
        await Future<void>.delayed(const Duration(milliseconds: 150));
      }
    } finally {
      client.close();
    }
    await stop();
    // Give the output listeners a moment to receive the last lines.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    throw LocalServerException(LocalServerProblem.openFailed,
        detail: recentOutput.isEmpty ? null : recentOutput);
  }

  static Future<bool> _portIsFree(int port) async {
    try {
      final socket = await ServerSocket.bind(InternetAddress.anyIPv4, port);
      await socket.close();
      return true;
    } on SocketException {
      return false;
    }
  }

  static Future<int> _freeLoopbackPort() async {
    final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = socket.port;
    await socket.close();
    return port;
  }
}

/// IPv4 addresses of this computer that other devices on the network can use.
Future<List<String>> networkAddresses() async {
  try {
    final interfaces = await NetworkInterface.list(type: InternetAddressType.IPv4);
    return [
      for (final interface in interfaces)
        for (final address in interface.addresses)
          if (!address.isLoopback && !address.isLinkLocal) address.address,
    ];
  } catch (_) {
    return const [];
  }
}
