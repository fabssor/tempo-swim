// Runs against a real server, like server_integration_test.dart:
//   TEMPO_SERVER=localhost:18080 flutter test test/results_integration_test.dart
@Tags(['integration'])
library;

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tempo_client/src/api/api_client.dart';
import 'package:tempo_client/src/connection/server_connection.dart';
import 'package:tempo_client/src/features/results/results_provider.dart';
import 'package:tempo_client/src/generated/tempo/v1/api.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/participant.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/result.pb.dart';

import 'support.dart' show eventually;

Matcher rejected(String message) => throwsA(isA<ApiException>()
    .having((e) => e.statusCode, 'statusCode', 400)
    .having((e) => e.message, 'message', contains(message)));

void main() {
  final server = Platform.environment['TEMPO_SERVER'];
  final skip = server == null ? 'set TEMPO_SERVER=host:port to run' : null;

  group('results', skip: skip, () {
    late ProviderContainer container;
    late ApiClient otherDevice;

    setUp(() async {
      container = ProviderContainer(overrides: [clientNameProvider.overrideWithValue('results-test')]);
      final [host, port] = server!.split(':');
      await container.read(connectionProvider.notifier).connect(host, int.parse(port));
      otherDevice = ApiClient(Uri.parse('http://$server'), clientName: 'other-device');
    });

    tearDown(() async {
      otherDevice.close();
      await container.read(connectionProvider.notifier).disconnect();
      container.dispose();
    });

    test('entering and clearing stay in sync; a result is kept in setup', () async {
      final competition = await otherDevice.createCompetition(CreateCompetitionRequest(name: 'Results test'));
      final free50 = await otherDevice.createDiscipline(
          competition.id, CreateDisciplineRequest(distanceM: 50, stroke: Stroke.STROKE_FREESTYLE, laneCount: 4));
      final anna = await otherDevice.createParticipant(
          competition.id,
          CreateParticipantRequest(
              firstName: 'Anna',
              lastName: 'Test',
              birthYear: 2015,
              gender: Gender.GENDER_FEMALE,
              disciplineIds: [free50.id]));

      // Times belong to a running competition.
      await expectLater(
          otherDevice.setResult(free50.id, anna.id, SetResultRequest(status: ResultStatus.RESULT_STATUS_DNS)),
          rejected('started'));
      await otherDevice.setStarted(competition.id, started: true);

      final provider = resultsProvider(competition.id);
      final sub = container.listen(provider, (_, _) {});
      await container.read(provider.future);
      CompetitionResults results() => container.read(provider).value!;
      expect(results().all, isEmpty);

      // Entered on the other device: arrives live.
      await otherDevice.setResult(
          free50.id, anna.id, SetResultRequest(status: ResultStatus.RESULT_STATUS_OK, timeMs: 31240));
      await eventually(() => results().of(free50.id, anna.id)?.timeMs == 31240);

      // Overwritten here.
      final notifier = container.read(provider.notifier);
      await notifier.enter(free50.id, anna.id, (status: ResultStatus.RESULT_STATUS_DSQ, timeMs: 0),
          dsqReason: 'False start');
      final listed = await otherDevice.listResults(competition.id);
      expect(listed.single.dsqReason, 'False start');

      // Back to setup also with a result: it stays, and so does Anna.
      await otherDevice.setStarted(competition.id, started: false);
      await expectLater(otherDevice.setRegistrations(anna.id, []), rejected('time'));
      await expectLater(otherDevice.deleteParticipant(anna.id), rejected('time'));
      await expectLater(otherDevice.deleteResult(free50.id, anna.id), rejected('started'));
      expect((await otherDevice.listResults(competition.id)).single.dsqReason, 'False start');
      await otherDevice.setStarted(competition.id, started: true);

      // Cleared on the other device.
      await otherDevice.deleteResult(free50.id, anna.id);
      await eventually(() => results().all.isEmpty);

      sub.close();
      await otherDevice.deleteCompetition(competition.id);
    });
  });
}
