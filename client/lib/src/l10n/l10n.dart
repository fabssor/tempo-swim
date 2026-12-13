import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// UI texts: English (template, lib/l10n/app_en.arb) and German
/// (lib/l10n/app_de.arb). Add new texts to both files.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
