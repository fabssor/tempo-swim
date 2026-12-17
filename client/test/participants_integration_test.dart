// Runs against a real server, like server_integration_test.dart:
//   TEMPO_SERVER=localhost:18080 flutter test test/participants_integration_test.dart
@Tags(['integration'])
library;

import 'dart:io';

import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tempo_client/src/api/api_client.dart';
import 'package:tempo_client/src/connection/server_connection.dart';
import 'package:tempo_client/src/features/participants/participants_provider.dart';
import 'package:tempo_client/src/generated/tempo/v1/api.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/participant.pb.dart';

import 'support.dart' show eventually;

void main() {
  final server = Platform.environment['TEMPO_SERVER'];
  final skip = server == null ? 'set TEMPO_SERVER=host:port to run' : null;

  group('roster', skip: skip, () {
    late ProviderContainer container;
    late ApiClient otherDevice;

    setUp(() async {
      container = ProviderContainer(overrides: [clientNameProvider.overrideWithValue('roster-test')]);
      final [host, port] = server!.split(':');
      await container.read(connectionProvider.notifier).connect(host, int.parse(port));
      otherDevice = ApiClient(Uri.parse('http://$server'), clientName: 'other-device');
    });

    tearDown(() async {
      otherDevice.close();
      await container.read(connectionProvider.notifier).disconnect();
      container.dispose();
    });

    test('clubs, participants and registrations stay in sync', () async {
      final competition = await otherDevice.createCompetition(CreateCompetitionRequest(name: 'Roster test'));
      final free50 = await otherDevice.createDiscipline(competition.id,
          CreateDisciplineRequest(distanceM: 50, stroke: Stroke.STROKE_FREESTYLE, laneCount: 6));
      final provider = rosterProvider(competition.id);
      final sub = container.listen(provider, (_, _) {});
      await container.read(provider.future);
      Roster roster() => container.read(provider).value!;
      final notifier = container.read(provider.notifier);

      // Through this client.
      final sharks = await notifier.addClub('SC Sharks');
      final anna = await notifier.addParticipant(
          firstName: 'Anna', lastName: 'Adler', birthYear: 2015, gender: Gender.GENDER_FEMALE, clubId: sharks.id);
      expect(roster().participants.single.clubId, sharks.id);
      await notifier.setRegistered(anna.id, free50.id, registered: true);
      expect(roster().participant(anna.id)!.disciplineIds, [free50.id]);
      expect(roster().hasRegistrations, isTrue);

      // Rejected by the server: a duplicate person.
      await expectLater(
          notifier.addParticipant(firstName: 'anna', lastName: 'ADLER', birthYear: 2015, gender: Gender.GENDER_FEMALE),
          throwsA(isA<ApiException>().having((e) => e.code, 'code', 'invalid_argument')));

      // Deleting a discipline unregisters its swimmers, on every device.
      final breast = await otherDevice.createDiscipline(
          competition.id, CreateDisciplineRequest(distanceM: 50, stroke: Stroke.STROKE_BREASTSTROKE, laneCount: 4));
      await notifier.setRegistered(anna.id, breast.id, registered: true);
      expect(roster().participant(anna.id)!.disciplineIds, [free50.id, breast.id]);
      await otherDevice.deleteDiscipline(breast.id);
      await eventually(() => roster().participant(anna.id)!.disciplineIds.length == 1);
      expect(roster().participant(anna.id)!.disciplineIds, [free50.id]);

      // From another device, arriving live.
      final ben = await otherDevice.createParticipant(
          competition.id,
          CreateParticipantRequest(
              firstName: 'Ben', lastName: 'Berg', birthYear: 2013, gender: Gender.GENDER_MALE));
      await eventually(() => roster().participants.length == 2);
      await otherDevice.updateClub(sharks.id, 'Sharks 1920');
      await eventually(() => roster().club(sharks.id)!.name == 'Sharks 1920');
      await otherDevice.setRegistrations(anna.id, []);
      await eventually(() => !roster().hasRegistrations);
      await otherDevice.deleteParticipant(ben.id);
      await eventually(() => roster().participants.length == 1);

      // Import into a new competition.
      final next = await otherDevice.createCompetition(CreateCompetitionRequest(name: 'Roster test 2'));
      final nextProvider = rosterProvider(next.id);
      final nextSub = container.listen(nextProvider, (_, _) {});
      await container.read(nextProvider.future);
      final result = await container.read(nextProvider.notifier).importFrom(competition.id);
      expect(result, (added: 1, skipped: 0));
      final imported = container.read(nextProvider).value!;
      expect(imported.participants.single.firstName, 'Anna');
      expect(imported.club(imported.participants.single.clubId)!.name, 'Sharks 1920');
      // The first competition's roster is not affected.
      expect(roster().participants.length, 1);
      expect(roster().clubs.length, 1);

      // Import done by another device arrives live as one event.
      final third = await otherDevice.createCompetition(CreateCompetitionRequest(name: 'Roster test 3'));
      final thirdProvider = rosterProvider(third.id);
      final thirdSub = container.listen(thirdProvider, (_, _) {});
      await container.read(thirdProvider.future);
      await otherDevice.importParticipants(third.id, sourceCompetitionId: competition.id, participantIds: [anna.id]);
      await eventually(() => container.read(thirdProvider).value!.participants.length == 1);
      expect(container.read(thirdProvider).value!.clubs.length, 1);

      for (final id in <Int64>[competition.id, next.id, third.id]) {
        await otherDevice.deleteCompetition(id);
      }
      sub.close();
      nextSub.close();
      thirdSub.close();
    });
  });
}
