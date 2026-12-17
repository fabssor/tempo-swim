import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo_client/src/features/competition/age_group_editor.dart';
import 'package:tempo_client/src/features/participants/participant_dialog.dart';
import 'package:tempo_client/src/generated/tempo/v1/competition.pb.dart';
import 'package:tempo_client/src/generated/tempo/v1/participant.pb.dart';
import 'package:tempo_client/src/theme/app_theme.dart';

import 'l10n.dart';

final competition = Competition(
    id: Int64(1), date: '2027-03-14', ageGroups: [AgeGroup(maxAge: 9), AgeGroup(minAge: 10, maxAge: 11)]);
final disciplines = [
  Discipline(id: Int64(10), distanceM: 50, stroke: Stroke.STROKE_FREESTYLE, laneCount: 6),
  Discipline(id: Int64(11), distanceM: 50, stroke: Stroke.STROKE_BACKSTROKE, laneCount: 6),
];
final clubs = [Club(id: Int64(5), name: 'SC Sharks')];
final existing = [
  Participant(id: Int64(1), firstName: 'Anna', lastName: 'Adler', birthYear: 2016, gender: Gender.GENDER_FEMALE),
];

Future<void> pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(1280, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(localizationsDelegates: localizationsDelegates, theme: AppTheme.light(), home: Scaffold(body: child)));
}

Finder field(String label) => find.widgetWithText(TextFormField, label);

void main() {
  testWidgets('participant dialog: category preview, validation and "add another"', (tester) async {
    final saved = <ParticipantInput>[];
    await pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => ParticipantDialog(
              competition: competition,
              disciplines: disciplines,
              clubs: clubs,
              participants: existing,
              onSave: (input) async {
                saved.add(input);
                return true;
              },
            ),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // An impossible birth year is named while typing; Add stays disabled.
    await tester.enterText(field('Birth year'), '1890');
    await tester.pumpAndSettle();
    expect(find.textContaining('Birth year must be between'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Add')).onPressed, isNull);

    // Missing gender blocks saving: Add stays disabled, the hint says why.
    await tester.enterText(field('First name'), 'Ben');
    await tester.enterText(field('Last name'), 'Berg');
    await tester.enterText(field('Birth year'), '2016');
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Add')).onPressed, isNull);
    expect(find.text('The category follows from birth year and gender.'), findsOneWidget);
    expect(saved, isEmpty);

    await tester.tap(find.text('Male'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Category: Male 10–11'), findsOneWidget);

    // A gap between the age groups warns.
    await tester.enterText(field('Birth year'), '2010');
    await tester.pumpAndSettle();
    expect(find.text('No age group for age 17'), findsOneWidget);
    await tester.enterText(field('Birth year'), '2016');

    // An unknown club will be created; disciplines are returned in running order.
    await tester.enterText(field('Club (optional)'), 'Dolphins');
    await tester.tap(find.text('50 m Backstroke'));
    await tester.tap(find.text('50 m Freestyle'));
    await tester.pumpAndSettle();
    expect(find.text('New club "Dolphins" will be created'), findsOneWidget);

    await tester.tap(find.text('Save and add another'));
    await tester.pumpAndSettle();
    expect(saved.single.firstName, 'Ben');
    expect(saved.single.gender, Gender.GENDER_MALE);
    expect(saved.single.clubName, 'Dolphins');
    expect(saved.single.disciplineIds, [Int64(10), Int64(11)]);
    // The dialog stays open with the club kept and the names cleared.
    expect(find.text('Added Ben Berg'), findsOneWidget);
    expect(tester.widget<TextFormField>(field('First name')).controller!.text, isEmpty);
    expect(tester.widget<TextFormField>(field('Club (optional)')).controller!.text, 'Dolphins');

    // A duplicate is reported and cannot be saved.
    await tester.enterText(field('First name'), 'anna');
    await tester.enterText(field('Last name'), 'Adler');
    await tester.enterText(field('Birth year'), '2016');
    await tester.pumpAndSettle();
    expect(find.textContaining('is already in this competition'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Add')).onPressed, isNull);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(ParticipantDialog), findsNothing);
  });

  testWidgets('age group editor shows swimmers per group and suggests their age range', (tester) async {
    Participant swimmer(int year, Gender g) => Participant(birthYear: year, gender: g);
    await pump(
      tester,
      AgeGroupEditor(
        initial: [AgeGroup(maxAge: 9), AgeGroup(minAge: 10, maxAge: 11)],
        referenceYear: 2027,
        participants: [
          swimmer(2019, Gender.GENDER_FEMALE), // 8
          swimmer(2018, Gender.GENDER_MALE), // 9
          swimmer(2016, Gender.GENDER_FEMALE), // 11
          swimmer(2012, Gender.GENDER_MALE), // 15: no group
        ],
        onSave: (_) async {},
        onCancel: () {},
      ),
    );
    expect(find.text('1 female · 1 male'), findsOneWidget);
    expect(find.text('1 female · 0 male'), findsOneWidget);
    expect(find.text('1 swimmer has no group'), findsOneWidget);
    expect(find.textContaining('Swimmers are 8–15 years old.'), findsOneWidget);
    // Generator fields start at the real range.
    expect(find.widgetWithText(TextField, '8'), findsWidgets);
    expect(find.widgetWithText(TextField, '15'), findsOneWidget);
  });
}
