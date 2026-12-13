// Starts the real server program the way the app does for "On this computer".
// Needs a built server; set TEMPO_SERVER_BINARY, e.g.:
//   TEMPO_SERVER_BINARY=../server/build/tempo_server flutter test test/local_server_integration_test.dart
@Tags(['integration'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:tempo_client/src/connection/local_server.dart';

void main() {
  final binary = Platform.environment['TEMPO_SERVER_BINARY'];
  final skip = binary == null ? 'set TEMPO_SERVER_BINARY to run' : null;

  group('local server', skip: skip, () {
    late Directory folder;

    setUp(() => folder = Directory.systemTemp.createTempSync('tempo_local_'));
    tearDown(() => folder.deleteSync(recursive: true));

    test('starts on loopback with the database in the folder and stops cleanly', () async {
      final server = await LocalServer.start(
          binary: binary!, dataFolder: folder.path, shareOnNetwork: false);
      final response = await http.get(Uri.parse('http://127.0.0.1:${server.port}/api/v1/info'));
      expect(response.statusCode, 200);
      expect(File('${folder.path}/$databaseFileName').existsSync(), isTrue);

      await server.stop();
      expect(server.crashed, isFalse);
      await expectLater(
          http.get(Uri.parse('http://127.0.0.1:${server.port}/api/v1/info')), throwsA(anything));
    });

    test('a missing folder is reported', () async {
      await expectLater(
        LocalServer.start(binary: binary!, dataFolder: '${folder.path}/missing', shareOnNetwork: false),
        throwsA(isA<LocalServerException>()),
      );
    });
  });
}
