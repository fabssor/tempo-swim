import 'package:fixnum/fixnum.dart';
import 'package:flutter/foundation.dart';

import '../generated/tempo/v1/competition.pb.dart';
import '../generated/tempo/v1/participant.pb.dart';
import 'age_groups.dart';
import '../l10n/app_localizations.dart';

// Same limits and rules as the server (server/src/domain/rules.cpp).
const minBirthYear = 1900;
const maxNameLength = 100;

const selectableGenders = [Gender.GENDER_FEMALE, Gender.GENDER_MALE];

String genderLabel(AppLocalizations l, Gender g) => switch (g) {
  Gender.GENDER_FEMALE => l.genderFemale,
  Gender.GENDER_MALE => l.genderMale,
  _ => l.genderUnknown,
};

/// "Adler, Anna".
String participantName(Participant p) => '${p.lastName}, ${p.firstName}';

/// "Anna Adler".
String fullName(Participant p) => '${p.firstName} ${p.lastName}';

/// What the participant searches look through, lower case: the name either
/// way round, then [extra] (such as the club).
String searchText(Participant p, List<Object?> extra) =>
    [fullName(p), participantName(p), ...extra].nonNulls.join(' ').toLowerCase();

/// Error message for a name field, or null. [name] is trimmed first; [what]
/// is the field's label (default: "Name").
String? validateName(AppLocalizations l, String name, {String? what}) {
  final field = what ?? l.fieldName;
  final trimmed = name.trim();
  if (trimmed.isEmpty) return l.errorFieldEmpty(field);
  // Count Unicode code points like the server, not UTF-16 units.
  if (trimmed.runes.length > maxNameLength) return l.errorFieldTooLong(field, maxNameLength);
  return null;
}

/// Birth years range from [minBirthYear] to the current year ([now], default
/// today); no birth years in the future.
String? validateBirthYear(AppLocalizations l, int? year, {DateTime? now}) {
  if (year == null) return l.errorBirthYearMissing;
  final maxBirthYear = (now ?? DateTime.now()).year;
  if (year < minBirthYear || year > maxBirthYear) {
    return l.errorBirthYearRange(minBirthYear, maxBirthYear);
  }
  return null;
}

/// First error of the personal data, or null.
String? validateParticipant(
  AppLocalizations l, {
  required String firstName,
  required String lastName,
  required int? birthYear,
  required Gender gender,
  DateTime? now,
}) {
  return validateName(l, firstName, what: l.fieldFirstName) ??
      validateName(l, lastName, what: l.fieldLastName) ??
      validateBirthYear(l, birthYear, now: now) ??
      (selectableGenders.contains(gender) ? null : l.errorGenderMissing);
}

/// True if [others] already contain the same person (first name, last name,
/// birth year; names ignoring case), apart from [exceptId].
///
/// The server compares names ignoring case for ASCII letters only, so for
/// names with e.g. umlauts it may accept what this reports as duplicate. That
/// errs on the safe side.
bool isDuplicateParticipant(
  Iterable<Participant> others, {
  required String firstName,
  required String lastName,
  required int birthYear,
  Int64? exceptId,
}) {
  final first = firstName.trim().toLowerCase();
  final last = lastName.trim().toLowerCase();
  return others.any(
    (p) =>
        p.id != exceptId &&
        p.birthYear == birthYear &&
        p.firstName.toLowerCase() == first &&
        p.lastName.toLowerCase() == last,
  );
}

/// True if [clubs] already contain a club named [name] (ignoring case), apart
/// from [exceptId].
bool isDuplicateClub(Iterable<Club> clubs, String name, {Int64? exceptId}) {
  final wanted = name.trim().toLowerCase();
  return clubs.any((c) => c.id != exceptId && c.name.toLowerCase() == wanted);
}

/// A ranking category: one age group and one gender.
@immutable
class Category {
  const Category(this.ageGroupIndex, this.ageGroup, this.gender);

  /// Index into the competition's age groups; 0 with [ageGroup] open if the
  /// competition has no age groups.
  final int ageGroupIndex;
  final AgeGroup ageGroup;
  final Gender gender;

  /// E.g. "Female 8–9", "Male 18+", "Female Open".
  String label(AppLocalizations l) => l.categoryLabel(genderLabel(l, gender), ageGroupLabel(l, ageGroup));

  @override
  bool operator ==(Object other) => other is Category && other.ageGroupIndex == ageGroupIndex && other.gender == gender;

  @override
  int get hashCode => Object.hash(ageGroupIndex, gender);
}

/// The category of [p] in [competition], or null if the participant's age
/// falls into a gap between the age groups.
Category? categoryOf(Competition competition, Participant p, {DateTime? now}) {
  final groups = competition.ageGroups;
  if (groups.isEmpty) return Category(0, AgeGroup(), p.gender);
  final index = ageGroupIndexFor(groups, referenceYear(competition, now: now) - p.birthYear);
  return index == null ? null : Category(index, groups[index], p.gender);
}

/// Index of the first group containing [age], or null (gap). An empty list
/// is one open group (index 0).
int? ageGroupIndexFor(List<AgeGroup> groups, int age) {
  if (groups.isEmpty) return 0;
  for (var i = 0; i < groups.length; i++) {
    final g = groups[i];
    if ((!g.hasMinAge() || age >= g.minAge) && (!g.hasMaxAge() || age <= g.maxAge)) return i;
  }
  return null;
}

/// How many participants fall into each age group, per gender.
@immutable
class AgeGroupCounts {
  const AgeGroupCounts({required this.female, required this.male, required this.unassigned});

  /// Per group index (one entry for an empty group list).
  final List<int> female;
  final List<int> male;

  /// Participants whose age falls into a gap: they would not be ranked.
  final int unassigned;
}

AgeGroupCounts countByAgeGroup(List<AgeGroup> groups, Iterable<Participant> participants, int year) {
  final size = groups.isEmpty ? 1 : groups.length;
  final female = List.filled(size, 0);
  final male = List.filled(size, 0);
  var unassigned = 0;
  for (final p in participants) {
    final i = ageGroupIndexFor(groups, year - p.birthYear);
    if (i == null) {
      unassigned++;
    } else if (p.gender == Gender.GENDER_MALE) {
      male[i]++;
    } else {
      female[i]++;
    }
  }
  return AgeGroupCounts(female: female, male: male, unassigned: unassigned);
}

/// Youngest and oldest age among [participants] in [year], or null if there
/// are none.
({int min, int max})? ageRange(Iterable<Participant> participants, int year) {
  if (participants.isEmpty) return null;
  final ages = participants.map((p) => year - p.birthYear);
  return (min: ages.reduce((a, b) => a < b ? a : b), max: ages.reduce((a, b) => a > b ? a : b));
}

/// Number of participants registered for [disciplineId]. A discipline with
/// registrations cannot be deleted, and its distance and stroke are fixed.
int registrationCount(Iterable<Participant> participants, Int64 disciplineId) =>
    participants.where((p) => p.disciplineIds.contains(disciplineId)).length;

/// Sort order of participant lists (same as the server): last name, first
/// name, ignoring case.
int compareParticipants(Participant a, Participant b) {
  final byLast = a.lastName.toLowerCase().compareTo(b.lastName.toLowerCase());
  if (byLast != 0) return byLast;
  final byFirst = a.firstName.toLowerCase().compareTo(b.firstName.toLowerCase());
  return byFirst != 0 ? byFirst : a.id.compareTo(b.id);
}

int compareClubs(Club a, Club b) {
  final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
  return byName != 0 ? byName : a.id.compareTo(b.id);
}
