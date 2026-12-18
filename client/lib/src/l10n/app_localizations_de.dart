// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Tempo';

  @override
  String get dateFormat => 'd. MMMM y';

  @override
  String get strokeFreestyle => 'Freistil';

  @override
  String get strokeBackstroke => 'Rücken';

  @override
  String get strokeBreaststroke => 'Brust';

  @override
  String get strokeButterfly => 'Schmetterling';

  @override
  String get strokeMedley => 'Lagen';

  @override
  String get strokeUnknown => 'Unbekannte Lage';

  @override
  String get strokeShortFreestyle => 'F';

  @override
  String get strokeShortBackstroke => 'R';

  @override
  String get strokeShortBreaststroke => 'B';

  @override
  String get strokeShortButterfly => 'S';

  @override
  String get strokeShortMedley => 'L';

  @override
  String disciplineName(int distance, String stroke) {
    return '$distance m $stroke';
  }

  @override
  String get genderFemale => 'Weiblich';

  @override
  String get genderMale => 'Männlich';

  @override
  String get genderUnknown => 'Unbekannt';

  @override
  String categoryLabel(String gender, String ageGroup) {
    return '$gender $ageGroup';
  }

  @override
  String get ageGroupOpen => 'Offen';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldFirstName => 'Vorname';

  @override
  String get fieldLastName => 'Nachname';

  @override
  String errorFieldEmpty(String field) {
    return '$field darf nicht leer sein';
  }

  @override
  String errorFieldTooLong(String field, int max) {
    return '$field ist zu lang (max. $max Zeichen)';
  }

  @override
  String get errorBirthYearMissing => 'Jahrgang eingeben';

  @override
  String errorBirthYearRange(int min, int max) {
    return 'Der Jahrgang muss zwischen $min und $max liegen';
  }

  @override
  String get errorGenderMissing => 'Geschlecht auswählen';

  @override
  String get errorAgesRange => 'Das Alter muss zwischen 0 und 150 liegen';

  @override
  String get errorFromGreaterThanTo => '„Von“ darf nicht größer als „bis“ sein';

  @override
  String get errorBandWidth => 'Die Spanne muss mindestens 1 Jahr betragen';

  @override
  String get errorOpenBelowZero => 'Keine offene Gruppe unter 0 Jahren möglich';

  @override
  String errorGroupAgesRange(int number) {
    return 'Gruppe $number: Das Alter muss zwischen 0 und 150 liegen';
  }

  @override
  String errorGroupFromGreaterThanTo(int number) {
    return 'Gruppe $number: „von“ ist größer als „bis“';
  }

  @override
  String errorGroupOpenTop(int number) {
    return 'Gruppe $number: Nur die letzte Gruppe darf nach oben offen sein';
  }

  @override
  String errorGroupOpenBottom(int number) {
    return 'Gruppe $number: Nur die erste Gruppe darf nach unten offen sein';
  }

  @override
  String errorGroupOverlap(int number, int previous) {
    return 'Gruppe $number überschneidet sich mit Gruppe $previous (Gruppen von jung nach alt ordnen)';
  }

  @override
  String bornRange(int from, int to) {
    return 'Jahrgang $from–$to';
  }

  @override
  String bornYear(int year) {
    return 'Jahrgang $year';
  }

  @override
  String bornOrLater(int year) {
    return 'Jahrgang $year und jünger';
  }

  @override
  String bornOrEarlier(int year) {
    return 'Jahrgang $year und älter';
  }

  @override
  String get bornAll => 'alle Jahrgänge';

  @override
  String get actionCancel => 'Abbrechen';

  @override
  String get actionDelete => 'Löschen';

  @override
  String get actionSave => 'Speichern';

  @override
  String get actionCreate => 'Erstellen';

  @override
  String get actionAdd => 'Hinzufügen';

  @override
  String get actionTryAgain => 'Erneut versuchen';

  @override
  String get loading => 'Wird geladen';

  @override
  String get errorLoadData => 'Die Daten konnten nicht geladen werden';

  @override
  String errorUnreachable(String address) {
    return 'Der Server unter $address ist nicht erreichbar. Prüfe, ob er läuft und ob die Adresse stimmt.';
  }

  @override
  String errorNotTempo(String address) {
    return 'Unter $address antwortet etwas, aber kein Tempo-Server. Prüfe Adresse und Port.';
  }

  @override
  String get errorOutdatedServer =>
      'Der Server ist älter als diese App. Starte den Server neu oder aktualisiere ihn.';

  @override
  String get errorGone =>
      'Das gibt es nicht mehr. Vielleicht wurde es auf einem anderen Gerät gelöscht.';

  @override
  String get errorRejected => 'Der Server hat die Änderung nicht angenommen.';

  @override
  String get errorServer =>
      'Auf dem Server ist etwas schiefgegangen. Versuche es noch einmal; wenn es wieder passiert, starte den Server neu.';

  @override
  String get errorUnexpected => 'Etwas Unerwartetes ist schiefgegangen.';

  @override
  String get errorDetails => 'Details';

  @override
  String get errorDetailsTitle => 'Technische Details';

  @override
  String get connectionLive => 'Live';

  @override
  String get connectionConnecting => 'Verbinde…';

  @override
  String get connectionReconnecting => 'Verbinde erneut…';

  @override
  String get connectionOffline => 'Offline';

  @override
  String connectionSemantics(String status) {
    return 'Verbindung: $status';
  }

  @override
  String get competitionNew => 'Neuer Wettkampf';

  @override
  String get competitionEdit => 'Wettkampf bearbeiten';

  @override
  String get competitionNameHint => 'z. B. Vereinsmeisterschaft 2026';

  @override
  String get competitionNameMissing => 'Namen eingeben';

  @override
  String get competitionLocation => 'Ort (optional)';

  @override
  String get competitionDate => 'Datum (optional)';

  @override
  String get competitionDateHelper =>
      'Aus dem Jahr wird das Alter der Schwimmer berechnet';

  @override
  String get competitionDateRemove => 'Datum entfernen';

  @override
  String get competitionDatePick => 'Datum wählen';

  @override
  String get competitionsTitle => 'Wettkämpfe';

  @override
  String get competitionsEmptyTitle => 'Noch keine Wettkämpfe';

  @override
  String get competitionsEmptyMessage =>
      'Lege einen Wettkampf an und füge dann Disziplinen und Altersklassen hinzu.';

  @override
  String get competitionsAll => 'Alle Wettkämpfe';

  @override
  String competitionsCount(int count) {
    return '$count auf diesem Server, neueste zuerst';
  }

  @override
  String get competitionNoDate => 'Kein Datum';

  @override
  String get errorCreateCompetition =>
      'Der Wettkampf konnte nicht erstellt werden';

  @override
  String get errorSaveCompetition =>
      'Der Wettkampf konnte nicht gespeichert werden';

  @override
  String get errorDeleteCompetition =>
      'Der Wettkampf konnte nicht gelöscht werden';

  @override
  String get competitionDeleteTitle => 'Wettkampf löschen?';

  @override
  String competitionDeleteMessage(String name) {
    return '„$name“ wird mit allen Disziplinen, Teilnehmern, Vereinen und Altersklassen auf allen verbundenen Geräten gelöscht. Das kann nicht rückgängig gemacht werden.';
  }

  @override
  String get competitionDeleteAction => 'Wettkampf löschen';

  @override
  String get competitionDeleteMenu => 'Wettkampf löschen…';

  @override
  String get participantDeleteMenu => 'Schwimmer löschen…';

  @override
  String get competitionFallbackTitle => 'Wettkampf';

  @override
  String get tabDisciplines => 'Disziplinen';

  @override
  String get tabParticipants => 'Teilnehmer';

  @override
  String get tabRegistration => 'Meldungen';

  @override
  String get tabAgeGroups => 'Altersklassen';

  @override
  String get competitionDeletedTitle => 'Wettkampf gelöscht';

  @override
  String get competitionDeletedMessage =>
      'Ein anderes Gerät hat diesen Wettkampf gelöscht.';

  @override
  String get competitionsBack => 'Zurück zu den Wettkämpfen';

  @override
  String get disciplineAdd => 'Disziplin hinzufügen';

  @override
  String get disciplineEdit => 'Disziplin bearbeiten';

  @override
  String get disciplineDistance => 'Strecke';

  @override
  String get disciplineStroke => 'Lage';

  @override
  String disciplineDistanceItem(int distance) {
    return '$distance m';
  }

  @override
  String get disciplineLanes => 'Anzahl Bahnen';

  @override
  String disciplineLanesHelper(int max) {
    return 'Bahnen für diese Disziplin (1–$max)';
  }

  @override
  String disciplineLanesError(int max) {
    return 'Zahl von 1 bis $max eingeben';
  }

  @override
  String disciplineDuplicate(String name) {
    return '$name gibt es in diesem Wettkampf schon.';
  }

  @override
  String get errorAddDiscipline =>
      'Die Disziplin konnte nicht hinzugefügt werden';

  @override
  String get errorSaveDiscipline =>
      'Die Disziplin konnte nicht gespeichert werden';

  @override
  String get errorDeleteDiscipline =>
      'Die Disziplin konnte nicht gelöscht werden';

  @override
  String get errorReorder => 'Die Reihenfolge konnte nicht geändert werden';

  @override
  String get disciplineDeleteTitle => 'Disziplin löschen?';

  @override
  String disciplineDeleteMessage(String name) {
    return '„$name“ wird aus der Wettkampffolge entfernt.';
  }

  @override
  String get disciplineDeleteAction => 'Disziplin löschen';

  @override
  String get disciplinesEmptyTitle => 'Noch keine Disziplinen';

  @override
  String get disciplinesEmptyMessage =>
      'Füge die Rennen dieses Wettkampfs hinzu. Die Reihenfolge lässt sich später ändern.';

  @override
  String disciplinesSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Disziplinen',
      one: '1 Disziplin',
    );
    return '$_temp0 in Wettkampffolge';
  }

  @override
  String disciplinePosition(int position) {
    return 'Position $position';
  }

  @override
  String disciplineLaneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bahnen',
      one: '1 Bahn',
    );
    return '$_temp0';
  }

  @override
  String moreActionsFor(String name) {
    return 'Weitere Aktionen für $name';
  }

  @override
  String get moveUp => 'Nach oben';

  @override
  String get moveDown => 'Nach unten';

  @override
  String get deleteEllipsis => 'Löschen…';

  @override
  String get dragToReorder => 'Zum Umsortieren ziehen';

  @override
  String get errorSaveAgeGroups =>
      'Die Altersklassen konnten nicht gespeichert werden';

  @override
  String get ageGroupsSetUp => 'Altersklassen einrichten';

  @override
  String get ageGroupsEdit => 'Altersklassen bearbeiten';

  @override
  String get ageGroupsTitle => 'Altersklassen';

  @override
  String get ageGroupsSubtitle =>
      'In jeder Altersklasse werden weiblich und männlich getrennt gewertet.';

  @override
  String get ageGroupsNone => 'Keine Altersklassen';

  @override
  String get ageGroupsNoneMessage =>
      'Alle Schwimmer starten in einer offenen Klasse je Geschlecht.';

  @override
  String ageGroupsUnassigned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Schwimmer haben keine Altersklasse',
      one: '1 Schwimmer hat keine Altersklasse',
    );
    return '$_temp0';
  }

  @override
  String get ageGroupsUnassignedDetail =>
      'Ihr Alter fällt in keine Altersklasse, daher würden sie nicht gewertet.';

  @override
  String get ageGroupsUnassignedHint =>
      'Passe die Altersklassen an, um sie einzuschließen.';

  @override
  String ageGroupsGaps(String ages) {
    return 'Alter ohne Altersklasse: $ages';
  }

  @override
  String get ageGroupsGapsDetail =>
      'Schwimmer in diesem Alter würden nicht gewertet.';

  @override
  String get ageGroupsGenerate => 'Altersklassen erzeugen';

  @override
  String get ageGroupsGenerateSubtitle =>
      'Erzeugt gleich breite Altersklassen. Die Liste unten wird dabei ersetzt.';

  @override
  String ageGroupsSwimmerAges(int min, int max) {
    return 'Die Schwimmer sind $min–$max Jahre alt.';
  }

  @override
  String get ageGroupsFromAge => 'Ab Alter';

  @override
  String get ageGroupsToAge => 'Bis Alter';

  @override
  String get ageGroupsYearsPerGroup => 'Jahre je Klasse';

  @override
  String get ageGroupsOpenBelow => 'Offene Klasse für Jüngere';

  @override
  String get ageGroupsOpenAbove => 'Offene Klasse für Ältere';

  @override
  String get ageGroupsGenerateAction => 'Erzeugen';

  @override
  String get ageGroupsList => 'Klassen';

  @override
  String get ageGroupsDraftSubtitle =>
      'Von jung nach alt. Ein leeres Feld bedeutet „offen“.';

  @override
  String get ageGroupsDraftEmpty =>
      'Keine Altersklassen: Alle Schwimmer starten in einer offenen Klasse je Geschlecht.';

  @override
  String get ageGroupsAdd => 'Klasse hinzufügen';

  @override
  String get ageGroupsFixToSave =>
      'Zum Speichern die markierte Klasse korrigieren.';

  @override
  String ageGroupsNotSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Klassen',
      one: '1 Klasse',
    );
    return '$_temp0, noch nicht gespeichert';
  }

  @override
  String get saving => 'Wird gespeichert…';

  @override
  String get ageGroupsSave => 'Altersklassen speichern';

  @override
  String ageGroupNumber(int number) {
    return 'Klasse $number';
  }

  @override
  String get ageGroupFrom => 'Von';

  @override
  String get ageGroupTo => 'Bis';

  @override
  String get ageGroupOpenHint => 'offen';

  @override
  String ageGroupRemove(int number) {
    return 'Klasse $number entfernen';
  }

  @override
  String get ageGroupNoSwimmers => 'keine Schwimmer';

  @override
  String ageGroupCounts(int female, int male) {
    return '$female weiblich, $male männlich';
  }

  @override
  String get clubName => 'Vereinsname';

  @override
  String get errorAddClub => 'Der Verein konnte nicht hinzugefügt werden';

  @override
  String get errorRenameClub => 'Der Verein konnte nicht umbenannt werden';

  @override
  String get errorDeleteClub => 'Der Verein konnte nicht gelöscht werden';

  @override
  String get clubDeleteTitle => 'Verein löschen?';

  @override
  String clubDeleteMessage(String name) {
    return '„$name“ wird gelöscht.';
  }

  @override
  String get clubDeleteAction => 'Verein löschen';

  @override
  String get clubsTitle => 'Vereine';

  @override
  String get clubsInfo =>
      'Vereine erscheinen auf Startlisten und Ergebnissen. Eine Umbenennung gilt für alle Schwimmer des Vereins.';

  @override
  String get clubsEmpty => 'Noch keine Vereine.';

  @override
  String get clubNew => 'Neuer Verein';

  @override
  String get clubDuplicate => 'Diesen Verein gibt es schon';

  @override
  String get actionClose => 'Schließen';

  @override
  String swimmerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Schwimmer',
      one: '1 Schwimmer',
    );
    return '$_temp0';
  }

  @override
  String renameItem(String name) {
    return '$name umbenennen';
  }

  @override
  String deleteItem(String name) {
    return '$name löschen';
  }

  @override
  String get clubDeleteLocked =>
      'Vereine mit Schwimmern können nicht gelöscht werden';

  @override
  String get clubRename => 'Verein umbenennen';

  @override
  String get actionRename => 'Umbenennen';

  @override
  String get errorImportParticipants =>
      'Die Teilnehmer konnten nicht importiert werden';

  @override
  String get importTitle => 'Teilnehmer importieren';

  @override
  String get importInfo =>
      'Kopiert Schwimmer mit ihren Vereinen. Meldungen werden nicht übernommen, da die Disziplinen andere sind.';

  @override
  String get importFrom => 'Aus Wettkampf';

  @override
  String importAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Teilnehmer importieren',
      one: '1 Teilnehmer importieren',
    );
    return '$_temp0';
  }

  @override
  String get importChooseSource => 'Wettkampf auswählen, aus dem kopiert wird.';

  @override
  String get errorLoadParticipants =>
      'Die Teilnehmer konnten nicht geladen werden';

  @override
  String get importSourceEmpty => 'Dieser Wettkampf hat keine Teilnehmer.';

  @override
  String importSelectAll(int count) {
    return 'Alle auswählen ($count)';
  }

  @override
  String importAlreadyCount(int count) {
    return '$count bereits in diesem Wettkampf';
  }

  @override
  String get importAlready => 'bereits in diesem Wettkampf';

  @override
  String get participantAdd => 'Teilnehmer hinzufügen';

  @override
  String get participantEdit => 'Teilnehmer bearbeiten';

  @override
  String participantAdded(String name) {
    return '$name hinzugefügt';
  }

  @override
  String participantAddedCount(int count) {
    return 'Bisher $count Teilnehmer hinzugefügt.';
  }

  @override
  String get fieldBirthYear => 'Jahrgang';

  @override
  String get birthYearHint => 'z. B. 2015';

  @override
  String get fieldGender => 'Geschlecht';

  @override
  String participantDuplicate(String name, int year) {
    return '$name ($year) ist bereits in diesem Wettkampf.';
  }

  @override
  String get participantNoDisciplines =>
      'Der Wettkampf hat noch keine Disziplinen.';

  @override
  String get actionDone => 'Fertig';

  @override
  String get participantSaveAndAdd => 'Speichern und weiteren hinzufügen';

  @override
  String get fieldClubOptional => 'Verein (optional)';

  @override
  String clubWillBeCreated(String name) {
    return 'Neuer Verein „$name“ wird angelegt';
  }

  @override
  String get noClub => 'Kein Verein';

  @override
  String get categoryHint =>
      'Die Wertungsklasse ergibt sich aus Jahrgang und Geschlecht.';

  @override
  String categoryNoAgeGroup(int age) {
    return 'Keine Altersklasse für Alter $age';
  }

  @override
  String get categoryNoAgeGroupDetail =>
      'Der Schwimmer würde nicht gewertet. Passe die Altersklassen an, um dieses Alter einzuschließen.';

  @override
  String categoryInfo(String category) {
    return 'Wertungsklasse: $category';
  }

  @override
  String categoryAge(int age, int year) {
    return 'Alter $age im Jahr $year.';
  }

  @override
  String get errorSaveParticipant =>
      'Der Teilnehmer konnte nicht gespeichert werden';

  @override
  String get errorDeleteParticipant =>
      'Der Teilnehmer konnte nicht gelöscht werden';

  @override
  String get participantDeleteTitle => 'Teilnehmer löschen?';

  @override
  String participantDeleteMessage(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ', zusammen mit $count Meldungen',
      one: ', zusammen mit einer Meldung',
      zero: '',
    );
    return '$name wird aus diesem Wettkampf entfernt$_temp0.';
  }

  @override
  String get participantDeleteAction => 'Teilnehmer löschen';

  @override
  String importResult(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Teilnehmer',
      one: '1 Teilnehmer',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: ', $skipped waren schon vorhanden',
      zero: '',
    );
    return '$_temp0 importiert$_temp1.';
  }

  @override
  String get participantsEmptyTitle => 'Noch keine Teilnehmer';

  @override
  String get participantsEmptyMessage =>
      'Füge Schwimmer einzeln hinzu oder übernimm sie aus einem früheren Wettkampf.';

  @override
  String get importEllipsis => 'Importieren…';

  @override
  String participantsSubtitle(int participants, int clubs) {
    String _temp0 = intl.Intl.pluralLogic(
      participants,
      locale: localeName,
      other: '$participants Teilnehmer',
      one: '1 Teilnehmer',
    );
    String _temp1 = intl.Intl.pluralLogic(
      clubs,
      locale: localeName,
      other: ' aus $clubs Vereinen',
      one: ' aus 1 Verein',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get participantsSearchHint => 'Nach Name, Jahrgang oder Verein suchen';

  @override
  String get clearSearch => 'Suche löschen';

  @override
  String searchNoMatch(String query) {
    return 'Kein Teilnehmer passt zu „$query“.';
  }

  @override
  String noAgeGroup(String gender) {
    return '$gender, keine Altersklasse';
  }

  @override
  String get notRegistered => 'nicht gemeldet';

  @override
  String errorChangeRegistration(String name) {
    return 'Die Meldung von $name konnte nicht geändert werden';
  }

  @override
  String get registrationEmptyTitle => 'Noch nichts zu melden';

  @override
  String get registrationNeedDisciplines =>
      'Lege zuerst Disziplinen an und melde dann hier die Teilnehmer dafür.';

  @override
  String get registrationNeedParticipants =>
      'Lege zuerst Teilnehmer an und melde sie dann hier für die Disziplinen.';

  @override
  String registrationSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Meldungen',
      one: '1 Meldung',
    );
    return '$_temp0';
  }

  @override
  String get registrationSearchHint => 'Nach Name oder Verein suchen';

  @override
  String get registrationParticipant => 'Teilnehmer';

  @override
  String get registrationAll => 'Alle';

  @override
  String registrationAllFor(String name) {
    return 'Alle Disziplinen für $name';
  }

  @override
  String get localFolderMissing => 'Der Datenordner existiert nicht.';

  @override
  String localPortInUse(int port) {
    return 'Port $port wird auf diesem Computer bereits von einem anderen Programm verwendet.';
  }

  @override
  String get localPortInUseHint =>
      'Das Programm beenden oder den Zugriff von anderen Geräten ausschalten.';

  @override
  String get localStartFailed => 'Konnte nicht gestartet werden.';

  @override
  String get localOpenFailed => 'Die Daten konnten nicht geöffnet werden.';

  @override
  String get connectUseFolder => 'Diesen Ordner verwenden';

  @override
  String get connectOpenFailed => 'Die Daten konnten nicht geöffnet werden';

  @override
  String get connectFailed => 'Verbindung fehlgeschlagen';

  @override
  String get connectIntro =>
      'Den Wettkampf auf diesem Computer führen oder einem Wettkampf beitreten, der woanders im Netzwerk läuft.';

  @override
  String get connectIntroRemoteOnly =>
      'Einem Wettkampf beitreten, der auf einem Computer im Netzwerk läuft.';

  @override
  String get connectModeLocal => 'Auf diesem Computer';

  @override
  String get connectModeRemote => 'Mit Server verbinden';

  @override
  String get connectLocalTitle => 'Daten auf diesem Computer';

  @override
  String get connectLocalInfo =>
      'Alle Wettkämpfe werden in einem Ordner gespeichert.';

  @override
  String get connectLocalUnavailable =>
      'In dieser Installation nicht verfügbar';

  @override
  String get connectLocalUnavailableDetail =>
      'Für Daten auf diesem Computer wird die vollständige Desktop-Version benötigt. Mit einem Server verbinden geht trotzdem.';

  @override
  String get connectChooseOther => 'Anderen Ordner wählen…';

  @override
  String get connectShare => 'Anderen Geräten die Verbindung erlauben';

  @override
  String get connectShareDetail =>
      'Andere Computer und Tablets im selben Netzwerk können Daten ansehen und eingeben. Ausgeschaltet kann nur dieser Computer sie öffnen.';

  @override
  String get connectDataClosed => 'Die Daten wurden geschlossen';

  @override
  String get connectOpening => 'Wird geöffnet…';

  @override
  String get connectChooseAndOpen => 'Ordner wählen und öffnen';

  @override
  String connectOpenFolder(String folder) {
    return '$folder öffnen';
  }

  @override
  String get connectRemoteTitle => 'Server im Netzwerk';

  @override
  String get connectRemoteInfo =>
      'Die Adresse verwenden, die auf dem Computer mit dem Wettkampf angezeigt wird.';

  @override
  String get connectHost => 'Hostname oder IP-Adresse';

  @override
  String get connectHostHelper => 'Zum Beispiel 192.168.1.20';

  @override
  String get connectHostMissing => 'Serveradresse eingeben';

  @override
  String get connectPort => 'Port';

  @override
  String get connectPortInvalid => 'Port zwischen 1 und 65535 eingeben';

  @override
  String get connectConnect => 'Verbinden';

  @override
  String get localOnlyHere => 'Nur auf diesem Computer';

  @override
  String localDataFolder(String folder) {
    return 'Datenordner: $folder';
  }

  @override
  String get sidebarCloseLocal => 'Datenordner schließen';

  @override
  String get sidebarSetup => 'Vorbereitung';

  @override
  String get sidebarExecution => 'Durchführung';

  @override
  String get sidebarDisconnect => 'Trennen';

  @override
  String get otherDevices => 'Andere Geräte';

  @override
  String otherDevicesIntro(String mode) {
    return 'Auf einem anderen Computer oder Tablet in diesem Netzwerk „$mode“ wählen und eingeben:';
  }

  @override
  String get otherDevicesNoAddress =>
      'Dieser Computer hat keine Netzwerkadresse. Verbinde ihn mit dem Netzwerk, das die anderen Geräte nutzen.';

  @override
  String footerServer(String name, String version) {
    return '$name, Version $version';
  }

  @override
  String get heatsClearThis => 'Diese Disziplin';

  @override
  String get heatsClearEvery => 'Alle Disziplinen';

  @override
  String get tabHeats => 'Läufe';

  @override
  String get heatsSubtitle =>
      'Schwimmer auf eine Bahn ziehen oder erst den Schwimmer, dann die Bahn antippen.';

  @override
  String get heatsNeedDisciplines =>
      'Lege zuerst Disziplinen an und melde Schwimmer.';

  @override
  String get heatsEmptyTitle => 'Noch keine Läufe';

  @override
  String heatsNotSeeded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Schwimmer sind gemeldet. Teile die Läufe ein, um Bahnen zu vergeben.',
      one: '1 Schwimmer ist gemeldet. Teile die Läufe ein, um eine Bahn zu vergeben.',
      zero: 'Für diese Disziplin ist noch niemand gemeldet.',
    );
    return '$_temp0';
  }

  @override
  String heatsSummary(int count, int lanes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Läufe',
      one: '1 Lauf',
    );
    return '$_temp0 mit $lanes Bahnen';
  }

  @override
  String get heatsSeed => 'Läufe einteilen';

  @override
  String get heatsReseed => 'Neu einteilen';

  @override
  String heatsReseedTitle(String discipline) {
    return '$discipline neu einteilen?';
  }

  @override
  String get heatsReseedMessage =>
      'Alle Läufe und Bahnen dieser Disziplin werden auf allen verbundenen Geräten durch eine neue zufällige Einteilung ersetzt. Manuelle Änderungen gehen verloren.';

  @override
  String get heatsClear => 'Läufe löschen';

  @override
  String heatsClearTitle(String discipline) {
    return 'Die Läufe von $discipline löschen?';
  }

  @override
  String get heatsClearMessage =>
      'Alle Läufe und Bahnen dieser Disziplin werden auf allen verbundenen Geräten entfernt.';

  @override
  String get heatsClearAllTitle => 'Alle Läufe löschen?';

  @override
  String get heatsClearAllMessage =>
      'Die Läufe und Bahnen aller Disziplinen werden auf allen verbundenen Geräten gelöscht.';

  @override
  String get heatsAddHeat => 'Lauf hinzufügen';

  @override
  String heatLabel(int number) {
    return 'Lauf $number';
  }

  @override
  String heatOccupancy(int used, int lanes) {
    return '$used von $lanes Bahnen';
  }

  @override
  String get heatDelete => 'Leeren Lauf entfernen';

  @override
  String get laneFree => 'frei';

  @override
  String laneSemantic(int lane, String swimmer) {
    return 'Bahn $lane: $swimmer';
  }

  @override
  String get heatsRemoveSwimmer => 'Aus dem Lauf nehmen';

  @override
  String get heatsUnassignedTitle => 'Ohne Lauf';

  @override
  String get heatsUnassignedNone =>
      'Alle gemeldeten Schwimmer haben eine Bahn.';

  @override
  String get heatsNoCategory => 'Keine Altersklasse: kann in keinen Lauf';

  @override
  String heatsSelected(String name) {
    return '$name ausgewählt: Tippe eine Bahn in einem Lauf derselben Kategorie an.';
  }

  @override
  String get errorSeedHeats => 'Die Läufe konnten nicht eingeteilt werden';

  @override
  String get errorSaveHeats => 'Die Läufe konnten nicht gespeichert werden';

  @override
  String errorHeatLaneRange(int heat, int lane, int laneCount) {
    return 'Lauf $heat: Bahn $lane gibt es nicht (die Disziplin hat $laneCount Bahnen)';
  }

  @override
  String errorHeatLaneTwice(int heat, int lane) {
    return 'Lauf $heat: Bahn $lane ist doppelt belegt';
  }

  @override
  String errorHeatNotRegistered(int heat) {
    return 'Lauf $heat: Ein Schwimmer ist für die Disziplin nicht gemeldet';
  }

  @override
  String errorHeatSwimmerTwice(int heat) {
    return 'Lauf $heat: Ein Schwimmer hat mehr als eine Bahn';
  }

  @override
  String errorHeatCategory(int heat) {
    return 'Lauf $heat: Ein Schwimmer gehört zu einer anderen Kategorie';
  }

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get languageSystem => 'Systemsprache';

  @override
  String get settingsAppearance => 'Darstellung';

  @override
  String get settingsSystem => 'System';

  @override
  String get settingsLight => 'Hell';

  @override
  String get settingsDark => 'Dunkel';

  @override
  String get tabTimes => 'Zeiten';

  @override
  String get tabResults => 'Ergebnisse';

  @override
  String get timesPrevious => 'Vorheriger Lauf';

  @override
  String get timesNext => 'Nächster Lauf';

  @override
  String get timesHelp =>
      'Tippe 5589 für 0:55.89, oder DNS, DNF, DSQ. Enter speichert und geht weiter; Bild auf und Bild ab wechseln den Lauf.';

  @override
  String get timesPreviousKey => 'Bild auf';

  @override
  String get timesNextKey => 'Bild ab';

  @override
  String timesHeatOf(int number, int count) {
    return 'Lauf $number von $count';
  }

  @override
  String get timesStripLabel => 'Reihenfolge';

  @override
  String timesStripEntry(String discipline, String page) {
    return '$discipline, $page';
  }

  @override
  String timesUnlikelyTitle(String time) {
    return 'Stimmt $time?';
  }

  @override
  String timesUnlikelyMessage(String name, String median) {
    return 'Die Zeit von $name weicht stark von den anderen in dieser Disziplin und Altersklasse ab, die bei etwa $median liegen. Bitte auf Tippfehler prüfen.';
  }

  @override
  String get timesUnlikelyCorrect => 'Korrigieren';

  @override
  String get timesUnlikelySave => 'Trotzdem speichern';

  @override
  String get startTitle => 'Wettkampf starten?';

  @override
  String get startMessage =>
      'Die ganze Vorbereitung wird auf allen Geräten gesperrt: Disziplinen, Altersklassen, Teilnehmer, Vereine, Meldungen und Läufe. Unter Zeiten kommst du jederzeit zur Vorbereitung zurück; erfasste Zeiten bleiben erhalten.';

  @override
  String get startAction => 'Wettkampf starten';

  @override
  String get reopenTitle => 'Zurück zur Vorbereitung?';

  @override
  String get reopenMessage =>
      'Die Vorbereitung lässt sich auf allen Geräten wieder ändern; erfasste Zeiten und ihre Schwimmer bleiben erhalten. Zeiten können erst nach einem erneuten Start erfasst werden.';

  @override
  String get reopenAction => 'Zur Vorbereitung';

  @override
  String get errorStart => 'Der Wettkampf konnte nicht gestartet werden';

  @override
  String get errorReopen => 'Rückkehr zur Vorbereitung nicht möglich';

  @override
  String get timesNotStartedTitle => 'Der Wettkampf hat noch nicht begonnen';

  @override
  String get timesNotStartedMessage =>
      'Starte ihn, um Zeiten zu erfassen. Dabei wird die Vorbereitung gesperrt.';

  @override
  String get resumeTitle => 'Wettkampf fortsetzen?';

  @override
  String get resumeAction => 'Wettkampf fortsetzen';

  @override
  String get timesPausedTitle =>
      'Der Wettkampf ist für Änderungen an der Vorbereitung unterbrochen';

  @override
  String get timesPausedMessage =>
      'Setze ihn fort, um wieder Zeiten zu erfassen. Dabei wird die Vorbereitung gesperrt; erfasste Zeiten bleiben erhalten.';

  @override
  String get timesNoSwimmers =>
      'Noch niemand ist gemeldet. Geh zurück zur Vorbereitung, um Disziplinen anzulegen und Schwimmer zu melden.';

  @override
  String get setupLocked => 'Gesperrt, solange der Wettkampf läuft.';

  @override
  String timesKeptMessage(String names) {
    return 'Schwimmer mit einer Zeit bleiben gemeldet, in ihren Läufen und in ihrer Wertungsklasse: $names.';
  }

  @override
  String get disciplineHasTimes =>
      'Die Disziplin hat Zeiten: Sie kann nicht gelöscht und Strecke und Lage können nicht geändert werden.';

  @override
  String get lanesLostTitle => 'Schwimmer aus ihren Läufen nehmen?';

  @override
  String lanesLostMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Schwimmer verlieren ihre Bahn',
      one: '1 Schwimmer verliert seine Bahn',
    );
    return '$_temp0 in den Läufen. Danach neu einteilen oder neu auslosen.';
  }

  @override
  String get competitionYearLocked =>
      'Das Jahr des Datums kann nicht geändert werden, solange der Wettkampf gestartet ist: Das Alter der Schwimmer und damit ihre Wertungsklasse würde sich ändern.';

  @override
  String competitionYearTimes(String names) {
    return 'Ein anderes Jahr ändert die Wertungsklasse von Schwimmern, die schon eine Zeit haben: $names. Ihre Zeiten bleiben erhalten, deshalb behält das Datum sein Jahr.';
  }

  @override
  String get lanesLostAction => 'Weiter';

  @override
  String get disciplineChangeTitle => 'Disziplin ändern?';

  @override
  String disciplineChangeRace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Schwimmer sind',
      one: '1 Schwimmer ist',
    );
    return '$_temp0 dafür gemeldet und schwimmen die geänderte Strecke.';
  }

  @override
  String disciplineDeleteRegistered(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Schwimmer werden',
      one: '1 Schwimmer wird',
    );
    return '„$name“ wird aus der Reihenfolge entfernt. $_temp0 abgemeldet, und die Läufe werden gelöscht.';
  }

  @override
  String participantDeleteLocked(String name) {
    return '$name hat eine Zeit und kann nicht gelöscht werden. Zeiten lassen sich nur löschen, solange der Wettkampf läuft.';
  }

  @override
  String get timesRegistered => 'Gemeldete Schwimmer';

  @override
  String timesEntered(int done, int total) {
    return '$done von $total erfasst';
  }

  @override
  String resultFieldLabel(String name) {
    return 'Ergebnis von $name';
  }

  @override
  String get resultInvalid => 'Keine gültige Zeit';

  @override
  String resultMenu(String name) {
    return 'Status von $name';
  }

  @override
  String get statusDns => 'Nicht gestartet (DNS)';

  @override
  String get statusDnf => 'Nicht beendet (DNF)';

  @override
  String get statusDsq => 'Disqualifizieren (DSQ)…';

  @override
  String get resultClear => 'Ergebnis löschen';

  @override
  String dsqTitle(String name) {
    return '$name disqualifizieren?';
  }

  @override
  String get dsqReason => 'Grund (optional)';

  @override
  String get dsqAction => 'Disqualifizieren';

  @override
  String errorSaveResult(String name) {
    return 'Ergebnis von $name konnte nicht gespeichert werden';
  }

  @override
  String get resultsSubtitle => 'Wertung je Kategorie, live aktualisiert.';

  @override
  String get resultsOverall => 'Gesamtwertung';

  @override
  String resultsDoneOf(int done, int total) {
    return '$done von $total';
  }

  @override
  String resultsMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Disziplinen fehlen',
      one: '1 Disziplin fehlt',
    );
    return '$_temp0';
  }

  @override
  String get resultsOut => 'DNS, DNF oder DSQ';

  @override
  String get resultsNoCategory => 'Keine Altersklasse: nicht gewertet';

  @override
  String get resultsNone => 'Noch keine Ergebnisse';

  @override
  String get columnPlace => 'Platz';

  @override
  String get columnOrder => 'Nr.';

  @override
  String get columnName => 'Name';

  @override
  String get columnClub => 'Verein';

  @override
  String get columnBorn => 'Jahrgang';

  @override
  String get columnTime => 'Zeit';

  @override
  String get columnGap => 'Rückstand';

  @override
  String get columnTotal => 'Gesamt';

  @override
  String get columnCategory => 'Wertungsklasse';

  @override
  String get columnDiscipline => 'Disziplin';

  @override
  String get columnDisciplines => 'Disziplinen';

  @override
  String get columnLanes => 'Bahnen';

  @override
  String get columnRegistered => 'Gemeldet';

  @override
  String get columnAgeGroup => 'Altersklasse';

  @override
  String get columnFemale => 'Weiblich';

  @override
  String get columnMale => 'Männlich';

  @override
  String get columnDate => 'Datum';

  @override
  String get columnLocation => 'Ort';

  @override
  String get scoreboardOpen => 'Anzeigetafel';

  @override
  String get scoreboardFollow => 'Neueste Ergebnisse';

  @override
  String get scoreboardAlternate => 'Neueste Ergebnisse und nächste Läufe';

  @override
  String get scoreboardNextHeats => 'Nächste Läufe';

  @override
  String scoreboardLatest(String what) {
    return 'Zuletzt: $what';
  }

  @override
  String scoreboardThen(String what) {
    return 'Danach: $what';
  }

  @override
  String scoreboardHeatCategory(int heat, String category) {
    return 'Lauf $heat, $category';
  }

  @override
  String scoreboardInDiscipline(String discipline, String what) {
    return '$discipline, $what';
  }

  @override
  String get scoreboardNoNextHeats => 'Alle Läufe haben ihre Zeiten';

  @override
  String scoreboardPage(int page, int count) {
    return '$page / $count';
  }

  @override
  String get scoreboardClose => 'Anzeigetafel schließen';

  @override
  String registrationHasResult(String name, String discipline) {
    return '$name hat eine Zeit in $discipline und bleibt gemeldet.';
  }

  @override
  String get scoreboardFullScreen => 'Vollbild';

  @override
  String get scoreboardExitFullScreen => 'Vollbild beenden';

  @override
  String disciplineShort(int distance, String stroke) {
    return '$distance $stroke';
  }

  @override
  String get closeWithDevicesTitle => 'Für alle schließen?';

  @override
  String closeWithDevicesMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere Geräte sind',
      one: 'Ein weiteres Gerät ist',
    );
    return '$_temp0 mit den Daten auf diesem Computer verbunden. Beim Schließen von Tempo wird ihre Verbindung beendet.';
  }

  @override
  String get closeWithDevicesAction => 'Tempo schließen';

  @override
  String get aboutTitle => 'Info';

  @override
  String get aboutSubtitle => 'Version, Fehler melden und mitmachen';

  @override
  String get aboutVersions => 'Versionen';

  @override
  String get aboutClient => 'Diese App';

  @override
  String get aboutServer => 'Server';

  @override
  String get aboutServerNone => 'Mit keinem Server verbunden';

  @override
  String get aboutServerUnknown => 'Unbekannt';

  @override
  String get aboutVersionDiffers =>
      'App und Server haben unterschiedliche Versionen. Aktualisiere die ältere, wenn etwas nicht funktioniert.';

  @override
  String get aboutBugTitle => 'Etwas funktioniert nicht?';

  @override
  String get aboutBugText =>
      'Beschreibe, was passiert ist und was du erwartet hast. Nenne bitte beide Versionen von oben.';

  @override
  String get aboutBugButton => 'Fehler melden';

  @override
  String get aboutContributeTitle => 'Mitmachen';

  @override
  String get aboutContributeText =>
      'Tempo ist Open Source. Korrekturen, Übersetzungen und Ideen sind auf GitHub willkommen.';

  @override
  String get aboutContributeButton => 'Repository öffnen';

  @override
  String get aboutLicense =>
      'Lizenziert unter der GNU Affero General Public License, nur Version 3.';

  @override
  String aboutOpenFailed(String url) {
    return '$url konnte nicht geöffnet werden. Kopiere die Adresse in einen Browser.';
  }

  @override
  String get aboutBack => 'Zurück';
}
