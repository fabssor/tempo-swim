import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo_client/src/api/api_client.dart';
import 'package:tempo_client/src/connection/server_connection.dart';
import 'package:tempo_client/src/theme/app_theme.dart';
import 'package:tempo_client/src/widgets/connection_status_chip.dart';

import 'l10n.dart';

void main() {
  late ProviderContainer container;

  Future<void> pumpChip(WidgetTester tester) async {
    container = ProviderContainer(overrides: [connectionProvider.overrideWith(_Fake.new)]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: localizationsDelegates,
        theme: AppTheme.light(),
        home: const Scaffold(body: ConnectionStatusChip()),
      ),
    ));
  }

  _Fake fake() => container.read(connectionProvider.notifier) as _Fake;

  testWidgets('closing the data does not flash "Offline" while the page closes', (tester) async {
    await pumpChip(tester);
    expect(find.text('Live'), findsOneWidget);
    fake().set(const ServerConnection.disconnected());
    await tester.pump();
    expect(find.text('Offline'), findsNothing);
    expect(find.text('Live'), findsOneWidget);
  });

  testWidgets('a lost event stream shows "Offline"', (tester) async {
    await pumpChip(tester);
    fake().set(fake().state.withStatus(ConnectionStatus.disconnected));
    await tester.pump();
    expect(find.text('Offline'), findsOneWidget);
  });
}

class _Fake extends ConnectionNotifier {
  @override
  ServerConnection build() => ServerConnection(
      status: ConnectionStatus.connected,
      api: ApiClient(Uri.parse('http://localhost:1'), clientName: 'test'));

  void set(ServerConnection value) => state = value;
}
