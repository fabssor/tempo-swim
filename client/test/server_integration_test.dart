// Runs against a real server. Start one and set TEMPO_SERVER, e.g.:
//   server/build/tempo_server --port 18080 --db /tmp/test.db &
//   TEMPO_SERVER=localhost:18080 flutter test test/server_integration_test.dart
@Tags(['integration'])
library;

import 'dart:io';

import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tempo_client/src/api/api_client.dart';
import 'package:tempo_client/src/api/event_stream.dart';
import 'package:tempo_client/src/connection/server_connection.dart';
import 'package:tempo_client/src/features/competition/competition_provider.dart';
import 'package:tempo_client/src/features/competitions/competitions_provider.dart';
import 'package:tempo_client/src/generated/tempo/v1/api.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/events.pb.dart';

/// Polls [condition] until it is true or [timeout] expires.
Future<void> eventually(bool Function() condition, {Duration timeout = const Duration(seconds: 3)}) async {
  final deadline = DateTime.now().add(timeout);
  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) fail('condition not met within $timeout');
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  final server = Platform.environment['TEMPO_SERVER'];
  final skip = server == null ? 'set TEMPO_SERVER=host:port to run' : null;

  group('api', skip: skip, () {
    late ApiClient api;

    setUp(() => api = ApiClient(Uri.parse('http://$server'), clientName: 'integration-test'));
    tearDown(() => api.close());

    test('info', () async {
      final info = await api.getInfo();
      expect(info.instanceId, isNotEmpty);
    });

    test('errors are reported with code', () async {
      await expectLater(api.createCompetition(CreateCompetitionRequest(name: '')),
          throwsA(isA<ApiException>().having((e) => e.code, 'code', 'invalid_argument')));
      await expectLater(api.getCompetition(Int64(999999)),
          throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 404)));
    });

    test('created competition arrives as live event', () async {
      final stream = EventStream(api.uri('events'));
      final received = <Event>[];
      final sub = stream.events.listen(received.add);
      stream.start();
      await eventually(() => received.any((e) => e.hasHello()));

      final created = await api.createCompetition(
          CreateCompetitionRequest(name: 'Integration ${DateTime.now()}', date: '2027-01-02'));

      // Other test files may change competitions on the same server meanwhile.
      bool isOurs(Event e) => e.hasCompetitionChanged() && e.competitionChanged.competition.id == created.id;
      await eventually(() => received.any(isOurs));
      expect(received.firstWhere(isOurs).revision, created.revision);

      await sub.cancel();
      await stream.close();
    });
  });

  group('providers stay in sync with changes from another device', skip: skip, () {
    late ProviderContainer container;
    late ApiClient otherDevice;

    setUp(() async {
      container = ProviderContainer(overrides: [clientNameProvider.overrideWithValue('provider-test')]);
      final [host, port] = server!.split(':');
      await container.read(connectionProvider.notifier).connect(host, int.parse(port));
      otherDevice = ApiClient(Uri.parse('http://$server'), clientName: 'other-device');
    });

    tearDown(() async {
      otherDevice.close();
      await container.read(connectionProvider.notifier).disconnect();
      container.dispose();
    });

    test('competition list', () async {
      final sub = container.listen(competitionsProvider, (_, _) {});
      await container.read(competitionsProvider.future);
      List<Competition> list() => container.read(competitionsProvider).value!;

      final created = await otherDevice.createCompetition(CreateCompetitionRequest(name: 'From other device'));
      await eventually(() => list().any((c) => c.id == created.id));

      await otherDevice.deleteCompetition(created.id);
      await eventually(() => list().every((c) => c.id != created.id));
      sub.close();
    });

    test('competition setup', () async {
      final competition = await otherDevice.createCompetition(CreateCompetitionRequest(name: 'Setup test'));
      final provider = competitionProvider(competition.id);
      final sub = container.listen(provider, (_, _) {});
      await container.read(provider.future);
      CompetitionSetup setup() => container.read(provider).value!;
      final notifier = container.read(provider.notifier);

      // Changes made through this client.
      await notifier.addDiscipline(distanceM: 50, stroke: Stroke.STROKE_FREESTYLE, laneCount: 6);
      await notifier.addDiscipline(distanceM: 100, stroke: Stroke.STROKE_BACKSTROKE, laneCount: 6);
      expect(setup().disciplines.map((d) => d.distanceM), [50, 100]);

      // Changes made by another device arrive live.
      final breast = await otherDevice.createDiscipline(competition.id,
          CreateDisciplineRequest(distanceM: 200, stroke: Stroke.STROKE_BREASTSTROKE, laneCount: 8));
      await eventually(() => setup().disciplines.length == 3);

      await otherDevice.setDisciplineOrder(
          competition.id, [breast.id, ...setup().disciplines.take(2).map((d) => d.id)]);
      await eventually(() => setup().disciplines.first.id == breast.id);
      expect(setup().disciplines.map((d) => d.position), [0, 1, 2]);

      await otherDevice.updateDiscipline(breast.id,
          UpdateDisciplineRequest(distanceM: 200, stroke: Stroke.STROKE_BUTTERFLY, laneCount: 5));
      await eventually(() => setup().disciplines.first.stroke == Stroke.STROKE_BUTTERFLY);

      await otherDevice.setAgeGroups(competition.id, [AgeGroup(maxAge: 9), AgeGroup(minAge: 10)]);
      await eventually(() => setup().competition.ageGroups.length == 2);

      await notifier.moveDiscipline(0, 2);
      expect(setup().disciplines.last.id, breast.id);
      final details = await otherDevice.getCompetition(competition.id);
      expect(details.disciplines.last.id, breast.id);

      await otherDevice.deleteDiscipline(breast.id);
      await eventually(() => setup().disciplines.length == 2);

      await otherDevice.deleteCompetition(competition.id);
      await eventually(() => setup().deleted);
      sub.close();
    });
  });
}
