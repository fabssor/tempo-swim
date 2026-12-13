import '../generated/tempo/v1/competition.pb.dart';
import '../l10n/app_localizations.dart';

/// Settings of the automatic age group generation.
class AgeGroupGeneratorSettings {
  const AgeGroupGeneratorSettings({
    this.fromAge = 8,
    this.toAge = 17,
    this.bandWidth = 2,
    this.openBelow = true,
    this.openAbove = true,
  });

  /// Youngest age of the first regular band.
  final int fromAge;

  /// Oldest age of the last regular band.
  final int toAge;

  /// Years per band, e.g. 2 → 8–9, 10–11, ...
  final int bandWidth;

  /// Adds a group "up to fromAge − 1".
  final bool openBelow;

  /// Adds a group "toAge + 1 and older".
  final bool openAbove;

  bool get isValid =>
      fromAge >= 0 && toAge <= 150 && fromAge <= toAge && bandWidth >= 1 && !(openBelow && fromAge == 0);

  /// Error message, or null if the settings are usable.
  String? validate(AppLocalizations l) {
    if (fromAge < 0 || toAge > 150) return l.errorAgesRange;
    if (fromAge > toAge) return l.errorFromGreaterThanTo;
    if (bandWidth < 1) return l.errorBandWidth;
    if (openBelow && fromAge == 0) return l.errorOpenBelowZero;
    return null;
  }
}

/// Generates fixed-width bands from [AgeGroupGeneratorSettings.fromAge] to
/// [AgeGroupGeneratorSettings.toAge]; the last band is shortened if needed.
List<AgeGroup> generateAgeGroups(AgeGroupGeneratorSettings s) {
  assert(s.isValid);
  final groups = <AgeGroup>[];
  if (s.openBelow) groups.add(AgeGroup(maxAge: s.fromAge - 1));
  for (var min = s.fromAge; min <= s.toAge; min += s.bandWidth) {
    final max = min + s.bandWidth - 1;
    groups.add(AgeGroup(minAge: min, maxAge: max > s.toAge ? s.toAge : max));
  }
  if (s.openAbove) groups.add(AgeGroup(minAge: s.toAge + 1));
  return groups;
}

/// E.g. "8–9", "10", "≤ 7", "18+", "Open".
String ageGroupLabel(AppLocalizations l, AgeGroup g) {
  final hasMin = g.hasMinAge();
  final hasMax = g.hasMaxAge();
  if (hasMin && hasMax) {
    return g.minAge == g.maxAge ? '${g.minAge}' : '${g.minAge}–${g.maxAge}';
  }
  if (hasMax) return '≤ ${g.maxAge}';
  if (hasMin) return '${g.minAge}+';
  return l.ageGroupOpen;
}

/// Same rules as the server (server/src/domain/rules.cpp). Returns an error
/// message or null.
String? validateAgeGroups(AppLocalizations l, List<AgeGroup> groups) {
  for (var i = 0; i < groups.length; i++) {
    final g = groups[i];
    final number = i + 1;
    if ((g.hasMinAge() && (g.minAge < 0 || g.minAge > 150)) ||
        (g.hasMaxAge() && (g.maxAge < 0 || g.maxAge > 150))) {
      return l.errorGroupAgesRange(number);
    }
    if (g.hasMinAge() && g.hasMaxAge() && g.minAge > g.maxAge) {
      return l.errorGroupFromGreaterThanTo(number);
    }
    if (i == 0) continue;
    final previous = groups[i - 1];
    if (!previous.hasMaxAge()) return l.errorGroupOpenTop(number);
    if (!g.hasMinAge()) return l.errorGroupOpenBottom(number);
    if (g.minAge <= previous.maxAge) {
      return l.errorGroupOverlap(number, i);
    }
  }
  return null;
}

/// Ages not covered by any group, as readable ranges (e.g. ["10–11", "≤ 5"]).
/// Swimmers of these ages would get no category.
List<String> ageGroupGaps(AppLocalizations l, List<AgeGroup> groups) {
  if (groups.isEmpty || validateAgeGroups(l, groups) != null) return const [];
  final gaps = <String>[];
  final first = groups.first;
  if (first.hasMinAge() && first.minAge > 0) {
    gaps.add(ageGroupLabel(l, AgeGroup(maxAge: first.minAge - 1)));
  }
  for (var i = 1; i < groups.length; i++) {
    final from = groups[i - 1].maxAge + 1;
    final to = groups[i].minAge - 1;
    if (from <= to) gaps.add(ageGroupLabel(l, AgeGroup(minAge: from, maxAge: to)));
  }
  final last = groups.last;
  if (last.hasMaxAge()) gaps.add(ageGroupLabel(l, AgeGroup(minAge: last.maxAge + 1)));
  return gaps;
}

/// Birth years belonging to [g] in [year], e.g. "born 2018–2019",
/// "born 2020 or later".
String birthYearsLabel(AppLocalizations l, AgeGroup g, int year) {
  if (g.hasMinAge() && g.hasMaxAge()) {
    final from = year - g.maxAge;
    final to = year - g.minAge;
    return from == to ? l.bornYear(from) : l.bornRange(from, to);
  }
  if (g.hasMaxAge()) return l.bornOrLater(year - g.maxAge);
  if (g.hasMinAge()) return l.bornOrEarlier(year - g.minAge);
  return l.bornAll;
}

/// Year used to compute ages: the competition's year, or the current year if
/// the competition has no date yet.
int referenceYear(Competition c, {DateTime? now}) =>
    int.tryParse(c.date.split('-').first) ?? (now ?? DateTime.now()).year;
