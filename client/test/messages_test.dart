import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo_client/src/api/api_client.dart';
import 'package:tempo_client/src/l10n/app_localizations_de.dart';
import 'package:tempo_client/src/l10n/app_localizations_en.dart';
import 'package:tempo_client/src/widgets/messages.dart';

import 'l10n.dart';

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

    test('the example of requirements §5.13: a refused connection', () async {
      final api = ApiClient(Uri.parse('http://localhost:8080'),
          clientName: 'test',
          httpClient: MockClient((_) async => throw http.ClientException('SocketException: Connection refused')));
      final error = await api.getInfo().then<Object>((_) => 'answered', onError: (Object e) => e);
      final plain = describeError(en, error);
      expect(plain.text,
          'Cannot reach the server at localhost:8080. Check that it is running and that the address is correct.');
      expect(plain.details, contains('Connection refused'));
    });

    test('something else at the address', () {
      final error = ApiException('Unexpected answer', code: 'invalid_response', address: '192.168.1.20:80');
      expect(describeError(en, error).text, startsWith('Something at 192.168.1.20:80 answered, but it is not'));
    });

    test("the client's own messages pass as they are", () {
      expect(describeError(en, 'Anna has a time.'), (text: 'Anna has a time.', details: null));
    });

    test('anything else is unexpected, with its text as details', () {
      expect(describeError(en, const FormatException('Invalid UTF-8 byte')),
          (text: en.errorUnexpected, details: 'FormatException: Invalid UTF-8 byte'));
    });
  });

  testWidgets('Details opens even after the page that showed the error is gone', (tester) async {
    late BuildContext page;
    Widget app(Widget body) =>
        MaterialApp(localizationsDelegates: localizationsDelegates, home: Scaffold(body: body));
    await tester.pumpWidget(app(Builder(builder: (context) {
      page = context;
      return const Text('Times');
    })));
    showError(page, 'Could not save', ApiException('disk I/O error', code: 'internal', statusCode: 500));
    await tester.pumpAndSettle();
    expect(find.textContaining('Something went wrong on the server'), findsOneWidget);

    // Another section replaces the page; the snack bar stays.
    await tester.pumpWidget(app(const Text('Results')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('disk I/O error'), findsOneWidget);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
  });
}
