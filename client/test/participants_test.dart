import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tempo_client/src/domain/participants.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/participant.pb.dart';

import 'l10n.dart';

Participant person(int id, String first, String last, int birthYear, [Gender gender = Gender.GENDER_FEMALE]) =>
    Participant(id: Int64(id), firstName: first, lastName: last, birthYear: birthYear, gender: gender);

void main() {
  test('validation mirrors the server', () {
    final now = DateTime(2026, 12, 13);
    String? check(String first, String last, int? year, [Gender gender = Gender.GENDER_MALE]) =>
        validateParticipant(en, firstName: first, lastName: last, birthYear: year, gender: gender, now: now);

    expect(check('Anna', 'Adler', 2014), isNull);
    expect(check('  ', 'Adler', 2014), isNotNull);
    expect(check('Anna', '', 2014), isNotNull);
    expect(check('Anna', 'Adler', null), isNotNull);
    expect(check('Anna', 'Adler', 1899), isNotNull);
    expect(check('Anna', 'Adler', 2026), isNull);
    // No birth years in the future.
    expect(check('Anna', 'Adler', 2027), isNotNull);
    expect(check('Anna', 'Adler', 2014, Gender.GENDER_UNSPECIFIED), isNotNull);
    // Length counts characters, not bytes or UTF-16 units.
    expect(validateName(en, 'ü' * 100), isNull);
    expect(validateName(en, '😀' * 100), isNull);
    expect(validateName(en, 'x' * 101), isNotNull);
  });

  test('duplicates ignore case and whitespace', () {
    final others = [person(1, 'Anna', 'Adler', 2014)];
    expect(isDuplicateParticipant(others, firstName: ' anna ', lastName: 'ADLER', birthYear: 2014), isTrue);
    expect(isDuplicateParticipant(others, firstName: 'Anna', lastName: 'Adler', birthYear: 2013), isFalse);
    expect(
        isDuplicateParticipant(others,
            firstName: 'Anna', lastName: 'Adler', birthYear: 2014, exceptId: Int64(1)),
        isFalse);

    final clubs = [Club(id: Int64(1), name: 'SC Sharks')];
    expect(isDuplicateClub(clubs, 'sc sharks '), isTrue);
    expect(isDuplicateClub(clubs, 'SC Sharks', exceptId: Int64(1)), isFalse);
  });

  group('category', () {
    final competition = Competition(date: '2027-03-14', ageGroups: [
      AgeGroup(maxAge: 7),
      AgeGroup(minAge: 8, maxAge: 9),
      AgeGroup(minAge: 12),
    ]);

    test('derived from age in the competition year and gender', () {
      final anna = person(1, 'Anna', 'Adler', 2018); // 9 in 2027
      final category = categoryOf(competition, anna)!;
      expect(category.ageGroupIndex, 1);
      expect(category.label(en), 'Female 8–9');
      expect(categoryOf(competition, person(2, 'B', 'B', 2025))!.ageGroupIndex, 0);
      expect(categoryOf(competition, person(3, 'C', 'C', 1990, Gender.GENDER_MALE))!.label(en), 'Male 12+');
    });

    test('null in a gap between groups', () {
      expect(categoryOf(competition, person(1, 'A', 'A', 2016)), isNull); // 11
    });

    test('one open group without age groups; current year without date', () {
      final open = Competition();
      final c = categoryOf(open, person(1, 'A', 'A', 2000), now: DateTime(2030))!;
      expect(c.label(en), 'Female Open');
      expect(c, Category(0, AgeGroup(), Gender.GENDER_FEMALE));
      expect(c == Category(0, AgeGroup(), Gender.GENDER_MALE), isFalse);
    });
  });

  test('registration count and sort order', () {
    final a = person(1, 'Ben', 'adler', 2014)..disciplineIds.add(Int64(7));
    final b = person(2, 'Anna', 'Adler', 2014)..disciplineIds.addAll([Int64(7), Int64(8)]);
    final c = person(3, 'Carl', 'Berg', 2014);
    expect(registrationCount([a, b, c], Int64(7)), 2);
    expect(registrationCount([a, b, c], Int64(8)), 1);
    expect(([c, a, b]..sort(compareParticipants)).map((p) => p.firstName), ['Anna', 'Ben', 'Carl']);
  });
}
