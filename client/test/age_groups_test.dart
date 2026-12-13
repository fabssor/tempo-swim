import 'package:flutter_test/flutter_test.dart';
import 'package:tempo_client/src/domain/age_groups.dart';
import 'package:tempo_client/src/domain/disciplines.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';

import 'l10n.dart';

List<String> labels(List<AgeGroup> groups) => groups.map((g) => ageGroupLabel(en, g)).toList();

void main() {
  group('generateAgeGroups', () {
    test('default settings', () {
      final groups = generateAgeGroups(const AgeGroupGeneratorSettings());
      expect(labels(groups), ['≤ 7', '8–9', '10–11', '12–13', '14–15', '16–17', '18+']);
      expect(validateAgeGroups(en, groups), isNull);
      expect(ageGroupGaps(en, groups), isEmpty);
    });

    test('last band is shortened to "to age"', () {
      final groups = generateAgeGroups(const AgeGroupGeneratorSettings(
          fromAge: 10, toAge: 14, bandWidth: 3, openBelow: false, openAbove: false));
      expect(labels(groups), ['10–12', '13–14']);
    });

    test('band width 1 gives single ages', () {
      final groups = generateAgeGroups(const AgeGroupGeneratorSettings(
          fromAge: 9, toAge: 10, bandWidth: 1, openBelow: false, openAbove: false));
      expect(labels(groups), ['9', '10']);
    });

    test('invalid settings are reported', () {
      expect(const AgeGroupGeneratorSettings(fromAge: 10, toAge: 8).validate(en), isNotNull);
      expect(const AgeGroupGeneratorSettings(bandWidth: 0).validate(en), isNotNull);
      expect(const AgeGroupGeneratorSettings(fromAge: 0).validate(en), isNotNull); // open below 0
    });
  });

  group('validateAgeGroups', () {
    test('accepts empty and gaps', () {
      expect(validateAgeGroups(en, []), isNull);
      expect(validateAgeGroups(en, [AgeGroup(minAge: 8, maxAge: 9), AgeGroup(minAge: 12, maxAge: 13)]),
          isNull);
    });

    test('rejects overlap, wrong order and open bounds in the middle', () {
      expect(validateAgeGroups(en, [AgeGroup(minAge: 8, maxAge: 10), AgeGroup(minAge: 10, maxAge: 11)]),
          contains('overlaps'));
      expect(validateAgeGroups(en, [AgeGroup(minAge: 10, maxAge: 11), AgeGroup(minAge: 8, maxAge: 9)]),
          isNotNull);
      expect(validateAgeGroups(en, [AgeGroup(minAge: 8), AgeGroup(minAge: 10, maxAge: 11)]),
          contains('open at the top'));
      expect(validateAgeGroups(en, [AgeGroup(minAge: 8, maxAge: 9), AgeGroup(maxAge: 11)]),
          contains('open at the bottom'));
      expect(validateAgeGroups(en, [AgeGroup(minAge: 9, maxAge: 8)]), isNotNull);
    });
  });

  test('ageGroupGaps lists uncovered ages', () {
    final gaps = ageGroupGaps(en, [AgeGroup(minAge: 8, maxAge: 9), AgeGroup(minAge: 12, maxAge: 13)]);
    expect(gaps, ['≤ 7', '10–11', '14+']);
  });

  test('birthYearsLabel', () {
    expect(birthYearsLabel(en, AgeGroup(minAge: 8, maxAge: 9), 2027), 'born 2018–2019');
    expect(birthYearsLabel(en, AgeGroup(minAge: 10, maxAge: 10), 2027), 'born 2017');
    expect(birthYearsLabel(en, AgeGroup(maxAge: 7), 2027), 'born 2020 or later');
    expect(birthYearsLabel(en, AgeGroup(minAge: 18), 2027), 'born 2009 or earlier');
  });

  test('referenceYear uses the competition date, else the current year', () {
    expect(referenceYear(Competition(date: '2027-03-14')), 2027);
    expect(referenceYear(Competition(), now: DateTime(2026, 12, 12)), 2026);
  });

  test('disciplineName', () {
    expect(disciplineName(en, Discipline(distanceM: 50, stroke: Stroke.STROKE_FREESTYLE)), '50 m Freestyle');
    expect(disciplineName(en, Discipline(distanceM: 200, stroke: Stroke.STROKE_MEDLEY)), '200 m Medley');
  });
}
