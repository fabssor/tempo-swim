import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo_client/src/domain/dates.dart';
import 'package:tempo_client/src/features/competition/age_group_editor.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';
import 'package:tempo_client/src/theme/app_theme.dart';

import 'l10n.dart';

void main() {
  test('formats ISO dates for display', () async {
    // In the app, the Material localizations load the date formats.
    await initializeDateFormatting('en');
    expect(formatIsoDate(en, '2026-05-17'), '17 May 2026');
    expect(formatIsoDate(en, ''), '');
    expect(toIsoDate(DateTime(2026, 1, 4)), '2026-01-04');
  });

  testWidgets('age group editor shows the error at the faulty group and blocks saving', (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: localizationsDelegates,
      theme: AppTheme.light(),
      home: Scaffold(
        body: AgeGroupEditor(
          initial: [AgeGroup(minAge: 8, maxAge: 9), AgeGroup(minAge: 9, maxAge: 11)],
          referenceYear: 2026,
          onSave: (_) async {},
          onCancel: () {},
        ),
      ),
    ));

    expect(find.textContaining('Group 2 overlaps group 1'), findsOneWidget);
    expect(find.text('Fix the highlighted group to save.'), findsOneWidget);
    final save = tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Save age groups'));
    expect(save.onPressed, isNull);
  });
}
