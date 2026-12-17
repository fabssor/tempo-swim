import 'package:flutter_test/flutter_test.dart';
import 'package:tempo_client/src/api/api_client.dart';
import 'package:tempo_client/src/l10n/app_localizations_de.dart';
import 'package:tempo_client/src/l10n/app_localizations_en.dart';
import 'package:tempo_client/src/widgets/messages.dart';

void main() {
  final en = AppLocalizationsEn();
  final de = AppLocalizationsDe();

  group('describeError: plain words first, the technical text as details', () {
    test('an unreachable server is named with its address', () {
      final error = ApiException('Server not reachable (http://localhost:8080): SocketException',
          address: 'localhost:8080');
      final plain = describeError(en, error);
      expect(plain.text,
          'Cannot reach the server at localhost:8080. Check that it is running and that the address is correct.');
      expect(plain.details, contains('SocketException'));
      expect(describeError(de, error).text, startsWith('Der Server unter localhost:8080'));
    });

    test('a rule of the server: its English text in English, a German sentence in German', () {
      final error = ApiException('A swimmer with a time stays registered.', code: 'invalid_argument', statusCode: 400);
      expect(describeError(en, error), (text: 'A swimmer with a time stays registered.', details: null));
      final german = describeError(de, error);
      expect(german.text, 'Der Server hat die Änderung nicht angenommen.');
      expect(german.details, 'A swimmer with a time stays registered.');
    });

    test('server failures, missing entities and an old server', () {
      expect(describeError(en, ApiException('disk I/O error', code: 'internal', statusCode: 500)),
          (text: en.errorServer, details: 'disk I/O error'));
      expect(describeError(en, ApiException('no entity', code: 'not_found', statusCode: 404)).text, en.errorGone);
      expect(describeError(en, ApiException('old', code: 'unknown_endpoint', statusCode: 404)).text,
          en.errorOutdatedServer);
    });

    test("the client's own messages pass as they are", () {
      expect(describeError(en, 'Anna has a time.'), (text: 'Anna has a time.', details: null));
    });

    test('anything else is unexpected, with its text as details', () {
      expect(describeError(en, const FormatException('Invalid UTF-8 byte')),
          (text: en.errorUnexpected, details: 'FormatException: Invalid UTF-8 byte'));
    });
  });
}
