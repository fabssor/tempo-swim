// Runs against a real server, like server_integration_test.dart:
//   TEMPO_SERVER=localhost:18080 flutter test test/heats_integration_test.dart
@Tags(['integration'])
library;

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tempo_client/src/api/api_client.dart';
import 'package:tempo_client/src/connection/server_connection.dart';
import 'package:tempo_client/src/features/heats/heats_provider.dart';
import 'package:tempo_client/src/generated/tempo/v1/api.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/heat.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/participant.pb.dart';

import 'support.dart' show eventually;

Matcher rejected(String message) =>
    throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 400).having((e) => e.message, 'message', contains(message)));

void main() {
  final server = Platform.environment['TEMPO_SERVER'];
  final skip = server == null ? 'set TEMPO_SERVER=host:port to run' : null;

  group('heats', skip: skip, () {
    late ProviderContainer container;
    late ApiClient otherDevice;

    setUp(() async {
      container = ProviderContainer(overrides: [clientNameProvider.overrideWithValue('heats-test')]);
      final [host, port] = server!.split(':');
      await container.read(connectionProvider.notifier).connect(host, int.parse(port));
      otherDevice = ApiClient(Uri.parse('http://$server'), clientName: 'other-device');
    });

    tearDown(() async {
      otherDevice.close();
      await container.read(connectionProvider.notifier).disconnect();
      container.dispose();
    });

    test('seeding and editing stay in sync; setup changes trim the heats and the start locks the setup', () async {
      final competition =
          await otherDevice.createCompetition(CreateCompetitionRequest(name: 'Heats test', date: '2026-06-01'));
      await otherDevice.setAgeGroups(competition.id, [AgeGroup(maxAge: 9), AgeGroup(minAge: 10)]);
      final free50 = await otherDevice.createDiscipline(competition.id,
          CreateDisciplineRequest(distanceM: 50, stroke: Stroke.STROKE_FREESTYLE, laneCount: 4));
      Future<Participant> swimmer(String name, int birthYear, Gender gender) => otherDevice.createParticipant(
          competition.id,
          CreateParticipantRequest(
              firstName: name, lastName: 'Test', birthYear: birthYear, gender: gender, disciplineIds: [free50.id]));
      final girls = [for (final name in ['A', 'B', 'C', 'D', 'E']) await swimmer(name, 2018, Gender.GENDER_FEMALE)];
      final boy = await swimmer('Carl', 2014, Gender.GENDER_MALE);

      final provider = heatsProvider(competition.id);
      final sub = container.listen(provider, (_, _) {});
      await container.read(provider.future);
      CompetitionHeats heats() => container.read(provider).value!;
      expect(heats().of(free50.id), isEmpty);
      expect(heats().any, isFalse);

      // Seeded on the other device: arrives live. 5 girls on 4 lanes: 3 + 2.
      await otherDevice.seedHeats(free50.id);
      await eventually(() => heats().of(free50.id).isNotEmpty);
      final seeded = heats().of(free50.id);
      expect(seeded.map((h) => (h.gender, h.lanes.length)), [
        (Gender.GENDER_FEMALE, 2),
        (Gender.GENDER_FEMALE, 3),
        (Gender.GENDER_MALE, 1),
      ]);
      expect(seeded.map((h) => h.number), [1, 2, 3]);

      // Edited here: Carl moves to lane 1 of his heat.
      final notifier = container.read(provider.notifier);
      final edited = [
        seeded[0],
        seeded[1],
        Heat(ageGroupIndex: 1, gender: Gender.GENDER_MALE, lanes: [LaneAssignment(lane: 1, participantId: boy.id)]),
      ];
      await notifier.set(free50.id, edited);
      expect(heats().of(free50.id)[2].lanes.single.lane, 1);
      final listed = await otherDevice.listHeats(competition.id);
      expect(listed.single.heats[2].lanes.single.lane, 1);

      // Invalid edits are rejected and the local state reverts.
      final wrongCategory = [
        Heat(ageGroupIndex: 1, gender: Gender.GENDER_MALE, lanes: [LaneAssignment(lane: 1, participantId: girls[0].id)]),
      ];
      await expectLater(notifier.set(free50.id, wrongCategory), rejected('another category'));
      await container.read(provider.future);
      await eventually(() => heats().of(free50.id).length == 3);

      // While setting up nothing is locked: the change trims the heats, and
      // the heats come with its event.
      await otherDevice.setRegistrations(boy.id, []);
      await eventually(() => heats().of(free50.id).length == 2);
      await eventually(() => !heats().isAssigned(boy.id, free50.id));
      await otherDevice.deleteParticipant(girls[0].id);
      await eventually(() => !heats().isAssigned(girls[0].id, free50.id));

      // Started: the setup is locked.
      await otherDevice.setStarted(competition.id, started: true);
      await expectLater(otherDevice.setAgeGroups(competition.id, [AgeGroup(maxAge: 12)]), rejected('age groups'));
      await expectLater(
          otherDevice.updateCompetition(competition.id, UpdateCompetitionRequest(name: 'Heats test', date: '2027-01-01')),
          rejected('year'));
      await expectLater(otherDevice.deleteParticipant(girls[1].id), rejected('heat'));
      await expectLater(otherDevice.setRegistrations(girls[1].id, []), rejected('heat'));
      await expectLater(
          otherDevice.updateDiscipline(
              free50.id, UpdateDisciplineRequest(distanceM: 50, stroke: Stroke.STROKE_FREESTYLE, laneCount: 2)),
          rejected('disciplines'));
      await expectLater(otherDevice.seedHeats(free50.id), rejected('reseeded'));
      await expectLater(notifier.clear(free50.id), rejected('cleared'));
      await container.read(provider.future);

      // Back in setup, with nothing entered: unlocked again.
      await otherDevice.setStarted(competition.id, started: false);
      await notifier.clearAll();
      expect(heats().any, isFalse);
      await otherDevice.setAgeGroups(competition.id, [AgeGroup(maxAge: 12)]);

      sub.close();
      await otherDevice.deleteCompetition(competition.id);
    });
  });
}
