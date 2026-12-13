import 'package:material_ui/material_ui.dart';
import 'package:tempo_client/src/l10n/l10n.dart';

/// English texts, for tests of domain functions.
final en = lookupAppLocalizations(const Locale('en'));

/// For widget tests that build their own [MaterialApp].
const localizationsDelegates = [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates];
