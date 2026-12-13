import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';

/// ISO date (YYYY-MM-DD) as e.g. "17 May 2026" or "17. Mai 2026"; empty or
/// invalid input is returned unchanged.
String formatIsoDate(AppLocalizations l, String iso) {
  final d = DateTime.tryParse(iso);
  if (d == null) return iso;
  return DateFormat(l.dateFormat, l.localeName).format(d);
}

/// [d] as ISO date (YYYY-MM-DD).
String toIsoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
