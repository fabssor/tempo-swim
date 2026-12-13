import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo_client/src/domain/age_groups.dart';
import 'package:tempo_client/src/domain/dates.dart';
import 'package:tempo_client/src/domain/disciplines.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';
import 'package:tempo_client/src/l10n/l10n.dart';
import 'package:tempo_client/src/widgets/messages.dart';

void main() {
  final de = lookupAppLocalizations(const Locale('de'));

  test('German and English have the same texts', () {
    Set<String> keys(String lang) {
      final arb = jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;
      return arb.keys.where((k) => !k.startsWith('@')).toSet();
    }

    expect(keys('de'), keys('en'));
  });

  test('German domain labels', () async {
    await initializeDateFormatting('de');
    expect(disciplineName(de, Discipline(distanceM: 100, stroke: Stroke.STROKE_BREASTSTROKE)), '100 m Brust');
    expect(birthYearsLabel(de, AgeGroup(maxAge: 7), 2027), 'Jahrgang 2020 und jünger');
    expect(ageGroupLabel(de, AgeGroup()), 'Offen');
    expect(formatIsoDate(de, '2026-05-17'), '17. Mai 2026');
    expect(de.disciplineLaneCount(1), '1 Bahn');
    expect(de.disciplineLaneCount(8), '8 Bahnen');
    expect(validateAgeGroups(de, [AgeGroup(minAge: 8, maxAge: 10), AgeGroup(minAge: 10, maxAge: 11)]),
        startsWith('Gruppe 2 überschneidet sich mit Gruppe 1'));
  });

  testWidgets('the app follows a German system language', (tester) async {
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => confirm(context, title: 'Löschen?', message: '…'),
              child: Text(context.l10n.tabAgeGroups),
            ),
          ),
        ),
      ),
    ));
    expect(find.text('Altersklassen'), findsOneWidget);
    await tester.tap(find.text('Altersklassen'));
    await tester.pumpAndSettle();
    // Our own texts and Material's are both German.
    expect(find.text('Abbrechen'), findsOneWidget);
    expect(find.text('Löschen'), findsOneWidget);
  });
}
