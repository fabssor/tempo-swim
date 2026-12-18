// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Tempo';

  @override
  String get dateFormat => 'd MMM y';

  @override
  String get strokeFreestyle => 'Freestyle';

  @override
  String get strokeBackstroke => 'Backstroke';

  @override
  String get strokeBreaststroke => 'Breaststroke';

  @override
  String get strokeButterfly => 'Butterfly';

  @override
  String get strokeMedley => 'Medley';

  @override
  String get strokeUnknown => 'Unknown stroke';

  @override
  String get strokeShortFreestyle => 'Free';

  @override
  String get strokeShortBackstroke => 'Back';

  @override
  String get strokeShortBreaststroke => 'Breast';

  @override
  String get strokeShortButterfly => 'Fly';

  @override
  String get strokeShortMedley => 'IM';

  @override
  String disciplineName(int distance, String stroke) {
    return '$distance m $stroke';
  }

  @override
  String get genderFemale => 'Female';

  @override
  String get genderMale => 'Male';

  @override
  String get genderUnknown => 'Unknown';

  @override
  String categoryLabel(String gender, String ageGroup) {
    return '$gender $ageGroup';
  }

  @override
  String get ageGroupOpen => 'Open';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldFirstName => 'First name';

  @override
  String get fieldLastName => 'Last name';

  @override
  String errorFieldEmpty(String field) {
    return '$field must not be empty';
  }

  @override
  String errorFieldTooLong(String field, int max) {
    return '$field is too long (max. $max characters)';
  }

  @override
  String get errorBirthYearMissing => 'Enter a birth year';

  @override
  String errorBirthYearRange(int min, int max) {
    return 'Birth year must be between $min and $max';
  }

  @override
  String get errorGenderMissing => 'Select a gender';

  @override
  String get errorAgesRange => 'Ages must be between 0 and 150';

  @override
  String get errorFromGreaterThanTo =>
      '\"From\" must not be greater than \"to\"';

  @override
  String get errorBandWidth => 'Band width must be at least 1';

  @override
  String get errorOpenBelowZero => 'No open group below age 0 possible';

  @override
  String errorGroupAgesRange(int number) {
    return 'Group $number: ages must be between 0 and 150';
  }

  @override
  String errorGroupFromGreaterThanTo(int number) {
    return 'Group $number: \"from\" is greater than \"to\"';
  }

  @override
  String errorGroupOpenTop(int number) {
    return 'Group $number: only the last group may be open at the top';
  }

  @override
  String errorGroupOpenBottom(int number) {
    return 'Group $number: only the first group may be open at the bottom';
  }

  @override
  String errorGroupOverlap(int number, int previous) {
    return 'Group $number overlaps group $previous (order groups from youngest to oldest)';
  }

  @override
  String bornRange(int from, int to) {
    return 'born $from–$to';
  }

  @override
  String bornYear(int year) {
    return 'born $year';
  }

  @override
  String bornOrLater(int year) {
    return 'born $year or later';
  }

  @override
  String bornOrEarlier(int year) {
    return 'born $year or earlier';
  }

  @override
  String get bornAll => 'all birth years';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCreate => 'Create';

  @override
  String get actionAdd => 'Add';

  @override
  String get actionTryAgain => 'Try again';

  @override
  String get loading => 'Loading';

  @override
  String get errorLoadData => 'Could not load the data';

  @override
  String errorUnreachable(String address) {
    return 'Cannot reach the server at $address. Check that it is running and that the address is correct.';
  }

  @override
  String errorNotTempo(String address) {
    return 'Something at $address answered, but it is not a Tempo server. Check the address and the port.';
  }

  @override
  String get errorOutdatedServer =>
      'The server is older than this app. Restart or update the server.';

  @override
  String get errorGone =>
      'It no longer exists. Someone may have deleted it on another device.';

  @override
  String get errorRejected => 'The server did not accept the change.';

  @override
  String get errorServer =>
      'Something went wrong on the server. Try again; if it keeps happening, restart the server.';

  @override
  String get errorUnexpected => 'Something unexpected went wrong.';

  @override
  String get errorDetails => 'Details';

  @override
  String get errorDetailsTitle => 'Technical details';

  @override
  String get connectionLive => 'Live';

  @override
  String get connectionConnecting => 'Connecting…';

  @override
  String get connectionReconnecting => 'Reconnecting…';

  @override
  String get connectionOffline => 'Offline';

  @override
  String connectionSemantics(String status) {
    return 'Connection: $status';
  }

  @override
  String get competitionNew => 'New competition';

  @override
  String get competitionEdit => 'Edit competition';

  @override
  String get competitionNameHint => 'e.g. Club Championship 2026';

  @override
  String get competitionNameMissing => 'Enter a name';

  @override
  String get competitionLocation => 'Location (optional)';

  @override
  String get competitionDate => 'Date (optional)';

  @override
  String get competitionDateHelper =>
      'Its year is used to calculate the swimmers\' ages';

  @override
  String get competitionDateRemove => 'Remove date';

  @override
  String get competitionDatePick => 'Pick a date';

  @override
  String get competitionsTitle => 'Competitions';

  @override
  String get competitionsEmptyTitle => 'No competitions yet';

  @override
  String get competitionsEmptyMessage =>
      'Create a competition, then add its disciplines and age groups.';

  @override
  String get competitionsAll => 'All competitions';

  @override
  String competitionsCount(int count) {
    return '$count on this server, newest first';
  }

  @override
  String get competitionNoDate => 'No date';

  @override
  String get errorCreateCompetition => 'Could not create the competition';

  @override
  String get errorSaveCompetition => 'Could not save the competition';

  @override
  String get errorDeleteCompetition => 'Could not delete the competition';

  @override
  String get competitionDeleteTitle => 'Delete competition?';

  @override
  String competitionDeleteMessage(String name) {
    return '\"$name\" with all its disciplines, participants, clubs and age groups will be deleted on every connected device. This cannot be undone.';
  }

  @override
  String get competitionDeleteAction => 'Delete competition';

  @override
  String get competitionDeleteMenu => 'Delete competition…';

  @override
  String get participantDeleteMenu => 'Delete swimmer…';

  @override
  String get competitionFallbackTitle => 'Competition';

  @override
  String get tabDisciplines => 'Disciplines';

  @override
  String get tabParticipants => 'Participants';

  @override
  String get tabRegistration => 'Registration';

  @override
  String get tabAgeGroups => 'Age groups';

  @override
  String get competitionDeletedTitle => 'Competition deleted';

  @override
  String get competitionDeletedMessage =>
      'Another device deleted this competition.';

  @override
  String get competitionsBack => 'Back to competitions';

  @override
  String get disciplineAdd => 'Add discipline';

  @override
  String get disciplineEdit => 'Edit discipline';

  @override
  String get disciplineDistance => 'Distance';

  @override
  String get disciplineStroke => 'Stroke';

  @override
  String disciplineDistanceItem(int distance) {
    return '$distance m';
  }

  @override
  String get disciplineLanes => 'Number of lanes';

  @override
  String disciplineLanesHelper(int max) {
    return 'Lanes used for this discipline (1–$max)';
  }

  @override
  String disciplineLanesError(int max) {
    return 'Enter a number from 1 to $max';
  }

  @override
  String disciplineDuplicate(String name) {
    return '$name already exists in this competition.';
  }

  @override
  String get errorAddDiscipline => 'Could not add the discipline';

  @override
  String get errorSaveDiscipline => 'Could not save the discipline';

  @override
  String get errorDeleteDiscipline => 'Could not delete the discipline';

  @override
  String get errorReorder => 'Could not change the order';

  @override
  String get disciplineDeleteTitle => 'Delete discipline?';

  @override
  String disciplineDeleteMessage(String name) {
    return '\"$name\" will be removed from the running order.';
  }

  @override
  String get disciplineDeleteAction => 'Delete discipline';

  @override
  String get disciplinesEmptyTitle => 'No disciplines yet';

  @override
  String get disciplinesEmptyMessage =>
      'Add the races of this competition. You can change their running order later.';

  @override
  String disciplinesSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count disciplines',
      one: '1 discipline',
    );
    return '$_temp0 in running order';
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
      other: '$count lanes',
      one: '1 lane',
    );
    return '$_temp0';
  }

  @override
  String moreActionsFor(String name) {
    return 'More actions for $name';
  }

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String get deleteEllipsis => 'Delete…';

  @override
  String get dragToReorder => 'Drag to reorder';

  @override
  String get errorSaveAgeGroups => 'Could not save the age groups';

  @override
  String get ageGroupsSetUp => 'Set up age groups';

  @override
  String get ageGroupsEdit => 'Edit age groups';

  @override
  String get ageGroupsTitle => 'Age groups';

  @override
  String get ageGroupsSubtitle =>
      'Female and male swimmers are ranked separately in each group.';

  @override
  String get ageGroupsNone => 'No age groups';

  @override
  String get ageGroupsNoneMessage =>
      'All swimmers compete in one open group per gender.';

  @override
  String ageGroupsUnassigned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count swimmers have no group',
      one: '1 swimmer has no group',
    );
    return '$_temp0';
  }

  @override
  String get ageGroupsUnassignedDetail =>
      'Their age is not covered by any group, so they would not be ranked.';

  @override
  String get ageGroupsUnassignedHint => 'Edit the age groups to include them.';

  @override
  String ageGroupsGaps(String ages) {
    return 'Ages without a group: $ages';
  }

  @override
  String get ageGroupsGapsDetail =>
      'Swimmers of these ages would not be ranked.';

  @override
  String get ageGroupsGenerate => 'Generate groups';

  @override
  String get ageGroupsGenerateSubtitle =>
      'Creates groups of equal width. This replaces the list below.';

  @override
  String ageGroupsSwimmerAges(int min, int max) {
    return 'Swimmers are $min–$max years old.';
  }

  @override
  String get ageGroupsFromAge => 'From age';

  @override
  String get ageGroupsToAge => 'To age';

  @override
  String get ageGroupsYearsPerGroup => 'Years per group';

  @override
  String get ageGroupsOpenBelow => 'Open group for younger swimmers';

  @override
  String get ageGroupsOpenAbove => 'Open group for older swimmers';

  @override
  String get ageGroupsGenerateAction => 'Generate';

  @override
  String get ageGroupsList => 'Groups';

  @override
  String get ageGroupsDraftSubtitle =>
      'From youngest to oldest. Leave a field empty for \"open\".';

  @override
  String get ageGroupsDraftEmpty =>
      'No groups: all swimmers compete in one open group per gender.';

  @override
  String get ageGroupsAdd => 'Add group';

  @override
  String get ageGroupsFixToSave => 'Fix the highlighted group to save.';

  @override
  String ageGroupsNotSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count groups',
      one: '1 group',
    );
    return '$_temp0, not saved yet';
  }

  @override
  String get saving => 'Saving…';

  @override
  String get ageGroupsSave => 'Save age groups';

  @override
  String ageGroupNumber(int number) {
    return 'Group $number';
  }

  @override
  String get ageGroupFrom => 'From';

  @override
  String get ageGroupTo => 'To';

  @override
  String get ageGroupOpenHint => 'open';

  @override
  String ageGroupRemove(int number) {
    return 'Remove group $number';
  }

  @override
  String get ageGroupNoSwimmers => 'no swimmers';

  @override
  String ageGroupCounts(int female, int male) {
    return '$female female, $male male';
  }

  @override
  String get clubName => 'Club name';

  @override
  String get errorAddClub => 'Could not add the club';

  @override
  String get errorRenameClub => 'Could not rename the club';

  @override
  String get errorDeleteClub => 'Could not delete the club';

  @override
  String get clubDeleteTitle => 'Delete club?';

  @override
  String clubDeleteMessage(String name) {
    return '\"$name\" will be deleted.';
  }

  @override
  String get clubDeleteAction => 'Delete club';

  @override
  String get clubsTitle => 'Clubs';

  @override
  String get clubsInfo =>
      'Clubs appear on start lists and results. Renaming changes the club for all its swimmers.';

  @override
  String get clubsEmpty => 'No clubs yet.';

  @override
  String get clubNew => 'New club';

  @override
  String get clubDuplicate => 'This club already exists';

  @override
  String get actionClose => 'Close';

  @override
  String swimmerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count swimmers',
      one: '1 swimmer',
    );
    return '$_temp0';
  }

  @override
  String renameItem(String name) {
    return 'Rename $name';
  }

  @override
  String deleteItem(String name) {
    return 'Delete $name';
  }

  @override
  String get clubDeleteLocked => 'Clubs with swimmers cannot be deleted';

  @override
  String get clubRename => 'Rename club';

  @override
  String get actionRename => 'Rename';

  @override
  String get errorImportParticipants => 'Could not import the participants';

  @override
  String get importTitle => 'Import participants';

  @override
  String get importInfo =>
      'Copies swimmers with their clubs. Registrations are not copied, since the disciplines differ.';

  @override
  String get importFrom => 'From competition';

  @override
  String importAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count participants',
      one: 'Import 1 participant',
    );
    return '$_temp0';
  }

  @override
  String get importChooseSource => 'Choose the competition to copy from.';

  @override
  String get errorLoadParticipants => 'Could not load the participants';

  @override
  String get importSourceEmpty => 'This competition has no participants.';

  @override
  String importSelectAll(int count) {
    return 'Select all ($count)';
  }

  @override
  String importAlreadyCount(int count) {
    return '$count already in this competition';
  }

  @override
  String get importAlready => 'already in this competition';

  @override
  String get participantAdd => 'Add participant';

  @override
  String get participantEdit => 'Edit participant';

  @override
  String participantAdded(String name) {
    return 'Added $name';
  }

  @override
  String participantAddedCount(int count) {
    return '$count participants added so far.';
  }

  @override
  String get fieldBirthYear => 'Birth year';

  @override
  String get birthYearHint => 'e.g. 2015';

  @override
  String get fieldGender => 'Gender';

  @override
  String participantDuplicate(String name, int year) {
    return '$name ($year) is already in this competition.';
  }

  @override
  String get participantNoDisciplines =>
      'The competition has no disciplines yet.';

  @override
  String get actionDone => 'Done';

  @override
  String get participantSaveAndAdd => 'Save and add another';

  @override
  String get fieldClubOptional => 'Club (optional)';

  @override
  String clubWillBeCreated(String name) {
    return 'New club \"$name\" will be created';
  }

  @override
  String get noClub => 'No club';

  @override
  String get categoryHint => 'The category follows from birth year and gender.';

  @override
  String categoryNoAgeGroup(int age) {
    return 'No age group for age $age';
  }

  @override
  String get categoryNoAgeGroupDetail =>
      'The swimmer would not be ranked. Adjust the age groups to include this age.';

  @override
  String categoryInfo(String category) {
    return 'Category: $category';
  }

  @override
  String categoryAge(int age, int year) {
    return 'Age $age in $year.';
  }

  @override
  String get errorSaveParticipant => 'Could not save the participant';

  @override
  String get errorDeleteParticipant => 'Could not delete the participant';

  @override
  String get participantDeleteTitle => 'Delete participant?';

  @override
  String participantDeleteMessage(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' together with $count registrations',
      one: ' together with one registration',
      zero: '',
    );
    return '$name will be removed from this competition$_temp0.';
  }

  @override
  String get participantDeleteAction => 'Delete participant';

  @override
  String importResult(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: ', $skipped already existed',
      zero: '',
    );
    return 'Imported $_temp0$_temp1.';
  }

  @override
  String get participantsEmptyTitle => 'No participants yet';

  @override
  String get participantsEmptyMessage =>
      'Add swimmers one by one, or copy them from a previous competition.';

  @override
  String get importEllipsis => 'Import…';

  @override
  String participantsSubtitle(int participants, int clubs) {
    String _temp0 = intl.Intl.pluralLogic(
      participants,
      locale: localeName,
      other: '$participants participants',
      one: '1 participant',
    );
    String _temp1 = intl.Intl.pluralLogic(
      clubs,
      locale: localeName,
      other: ' from $clubs clubs',
      one: ' from 1 club',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get participantsSearchHint => 'Search by name, birth year or club';

  @override
  String get clearSearch => 'Clear search';

  @override
  String searchNoMatch(String query) {
    return 'No participant matches \"$query\".';
  }

  @override
  String noAgeGroup(String gender) {
    return '$gender, no age group';
  }

  @override
  String get notRegistered => 'not registered';

  @override
  String errorChangeRegistration(String name) {
    return 'Could not change the registration of $name';
  }

  @override
  String get registrationEmptyTitle => 'Nothing to register yet';

  @override
  String get registrationNeedDisciplines =>
      'Add disciplines first, then register participants for them here.';

  @override
  String get registrationNeedParticipants =>
      'Add participants first, then register them for disciplines here.';

  @override
  String registrationSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registrations',
      one: '1 registration',
    );
    return '$_temp0';
  }

  @override
  String get registrationSearchHint => 'Search by name or club';

  @override
  String get registrationParticipant => 'Participant';

  @override
  String get registrationAll => 'All';

  @override
  String registrationAllFor(String name) {
    return 'All disciplines for $name';
  }

  @override
  String get localFolderMissing => 'The data folder does not exist.';

  @override
  String localPortInUse(int port) {
    return 'Port $port is already in use by another program on this computer.';
  }

  @override
  String get localPortInUseHint =>
      'Close that program, or turn off access from other devices.';

  @override
  String get localStartFailed => 'Could not start.';

  @override
  String get localOpenFailed => 'The data could not be opened.';

  @override
  String get connectUseFolder => 'Use this folder';

  @override
  String get connectOpenFailed => 'Could not open the data';

  @override
  String get connectFailed => 'Could not connect';

  @override
  String get connectIntro =>
      'Keep the competition on this computer, or join one that runs elsewhere on the network.';

  @override
  String get connectIntroRemoteOnly =>
      'Join a competition that runs on a computer elsewhere on the network.';

  @override
  String get connectModeLocal => 'On this computer';

  @override
  String get connectModeRemote => 'Connect to server';

  @override
  String get connectLocalTitle => 'Data on this computer';

  @override
  String get connectLocalInfo => 'All competitions are saved in one folder.';

  @override
  String get connectLocalUnavailable => 'Not available in this installation';

  @override
  String get connectLocalUnavailableDetail =>
      'Keeping data on this computer needs the full desktop version. You can still connect to a server.';

  @override
  String get connectChooseOther => 'Choose another folder…';

  @override
  String get connectShare => 'Allow other devices to connect';

  @override
  String get connectShareDetail =>
      'Other computers and tablets on the same network can view and enter data. When off, only this computer can open it.';

  @override
  String get connectDataClosed => 'The data was closed';

  @override
  String get connectOpening => 'Opening…';

  @override
  String get connectChooseAndOpen => 'Choose folder and open';

  @override
  String connectOpenFolder(String folder) {
    return 'Open $folder';
  }

  @override
  String get connectRemoteTitle => 'Server on the network';

  @override
  String get connectRemoteInfo =>
      'Use the address shown on the computer that holds the competition.';

  @override
  String get connectHost => 'Host or IP address';

  @override
  String get connectHostHelper => 'For example 192.168.1.20';

  @override
  String get connectHostMissing => 'Enter the server address';

  @override
  String get connectPort => 'Port';

  @override
  String get connectPortInvalid => 'Enter a port between 1 and 65535';

  @override
  String get connectConnect => 'Connect';

  @override
  String get localOnlyHere => 'Only on this computer';

  @override
  String localDataFolder(String folder) {
    return 'Data folder: $folder';
  }

  @override
  String get sidebarCloseLocal => 'Close data folder';

  @override
  String get sidebarSetup => 'Setup';

  @override
  String get sidebarExecution => 'Execution';

  @override
  String get sidebarDisconnect => 'Disconnect';

  @override
  String get otherDevices => 'Other devices';

  @override
  String otherDevicesIntro(String mode) {
    return 'On another computer or tablet in this network, choose “$mode” and enter:';
  }

  @override
  String get otherDevicesNoAddress =>
      'This computer has no network address. Connect it to the network that the other devices use.';

  @override
  String footerServer(String name, String version) {
    return '$name, version $version';
  }

  @override
  String get heatsClearThis => 'This discipline';

  @override
  String get heatsClearEvery => 'All disciplines';

  @override
  String get tabHeats => 'Heats';

  @override
  String get heatsSubtitle =>
      'Drag a swimmer onto a lane, or tap the swimmer and then the lane.';

  @override
  String get heatsNeedDisciplines =>
      'Add disciplines and register swimmers first.';

  @override
  String get heatsEmptyTitle => 'No heats yet';

  @override
  String heatsNotSeeded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count swimmers are registered. Seed the heats to assign lanes.',
      one: '1 swimmer is registered. Seed the heats to assign a lane.',
      zero: 'Nobody is registered for this discipline yet.',
    );
    return '$_temp0';
  }

  @override
  String heatsSummary(int count, int lanes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count heats',
      one: '1 heat',
    );
    return '$_temp0 with $lanes lanes';
  }

  @override
  String get heatsSeed => 'Seed heats';

  @override
  String get heatsReseed => 'Reseed';

  @override
  String heatsReseedTitle(String discipline) {
    return 'Reseed $discipline?';
  }

  @override
  String get heatsReseedMessage =>
      'All heats and lanes of this discipline are replaced by a new random seeding on all connected devices. Manual changes are lost.';

  @override
  String get heatsClear => 'Clear heats';

  @override
  String heatsClearTitle(String discipline) {
    return 'Clear the heats of $discipline?';
  }

  @override
  String get heatsClearMessage =>
      'All heats and lanes of this discipline are removed on all connected devices.';

  @override
  String get heatsClearAllTitle => 'Clear all heats?';

  @override
  String get heatsClearAllMessage =>
      'The heats and lanes of every discipline are removed on all connected devices.';

  @override
  String get heatsAddHeat => 'Add heat';

  @override
  String heatLabel(int number) {
    return 'Heat $number';
  }

  @override
  String heatOccupancy(int used, int lanes) {
    return '$used of $lanes lanes';
  }

  @override
  String get heatDelete => 'Remove empty heat';

  @override
  String get laneFree => 'free';

  @override
  String laneSemantic(int lane, String swimmer) {
    return 'Lane $lane: $swimmer';
  }

  @override
  String get heatsRemoveSwimmer => 'Remove from heat';

  @override
  String get heatsUnassignedTitle => 'Not in a heat';

  @override
  String get heatsUnassignedNone => 'Every registered swimmer has a lane.';

  @override
  String get heatsNoCategory => 'No age group: cannot be put into a heat';

  @override
  String heatsSelected(String name) {
    return '$name selected: tap a lane in a heat of the same category.';
  }

  @override
  String get errorSeedHeats => 'Could not seed the heats';

  @override
  String get errorSaveHeats => 'Could not save the heats';

  @override
  String errorHeatLaneRange(int heat, int lane, int laneCount) {
    return 'Heat $heat: lane $lane does not exist (the discipline has $laneCount lanes)';
  }

  @override
  String errorHeatLaneTwice(int heat, int lane) {
    return 'Heat $heat: lane $lane is used twice';
  }

  @override
  String errorHeatNotRegistered(int heat) {
    return 'Heat $heat: a swimmer is not registered for the discipline';
  }

  @override
  String errorHeatSwimmerTwice(int heat) {
    return 'Heat $heat: a swimmer has more than one lane';
  }

  @override
  String errorHeatCategory(int heat) {
    return 'Heat $heat: a swimmer belongs to another category';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'System language';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsSystem => 'System';

  @override
  String get settingsLight => 'Light';

  @override
  String get settingsDark => 'Dark';

  @override
  String get tabTimes => 'Times';

  @override
  String get tabResults => 'Results';

  @override
  String get timesPrevious => 'Previous heat';

  @override
  String get timesNext => 'Next heat';

  @override
  String get timesHelp =>
      'Type 5589 for 0:55.89, or DNS, DNF, DSQ. Enter saves and moves on; Page Up and Page Down change the heat.';

  @override
  String get timesPreviousKey => 'Page Up';

  @override
  String get timesNextKey => 'Page Down';

  @override
  String timesHeatOf(int number, int count) {
    return 'Heat $number of $count';
  }

  @override
  String get timesStripLabel => 'Running order';

  @override
  String timesStripEntry(String discipline, String page) {
    return '$discipline, $page';
  }

  @override
  String timesUnlikelyTitle(String time) {
    return 'Is $time right?';
  }

  @override
  String timesUnlikelyMessage(String name, String median) {
    return 'The time of $name is far off the others in this discipline and category, which are around $median. Check for a typo.';
  }

  @override
  String get timesUnlikelyCorrect => 'Correct it';

  @override
  String get timesUnlikelySave => 'Save anyway';

  @override
  String get startTitle => 'Start the competition?';

  @override
  String get startMessage =>
      'The whole setup is locked on all devices: disciplines, age groups, participants, clubs, registrations and heats. You can go back to setup under Times at any time; entered times are kept.';

  @override
  String get startAction => 'Start competition';

  @override
  String get reopenTitle => 'Go back to setup?';

  @override
  String get reopenMessage =>
      'The setup can be changed again on all devices; entered times are kept and their swimmers stay. No times can be entered until the competition is started again.';

  @override
  String get reopenAction => 'Back to setup';

  @override
  String get errorStart => 'Could not start the competition';

  @override
  String get errorReopen => 'Could not go back to setup';

  @override
  String get timesNotStartedTitle => 'The competition has not started';

  @override
  String get timesNotStartedMessage =>
      'Start it to enter times. This locks the setup.';

  @override
  String get resumeTitle => 'Resume the competition?';

  @override
  String get resumeAction => 'Resume competition';

  @override
  String get timesPausedTitle => 'The competition is paused for setup changes';

  @override
  String get timesPausedMessage =>
      'Resume it to enter times again. This locks the setup; entered times are kept.';

  @override
  String get timesNoSwimmers =>
      'Nobody is registered yet. Go back to setup to add disciplines and register swimmers.';

  @override
  String get setupLocked => 'Locked while the competition runs.';

  @override
  String timesKeptMessage(String names) {
    return 'Swimmers with a time stay registered, in their heats and in their category: $names.';
  }

  @override
  String get disciplineHasTimes =>
      'The discipline has times: it cannot be deleted, and its distance and stroke cannot change.';

  @override
  String get lanesLostTitle => 'Take swimmers out of their heats?';

  @override
  String lanesLostMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count swimmers lose their lanes',
      one: '1 swimmer loses their lane',
    );
    return '$_temp0 in the heats because of this change. Place them again afterwards, or seed anew.';
  }

  @override
  String get competitionYearLocked =>
      'The year of the date cannot change while the competition has started: the swimmers\' ages, and so their categories, would change.';

  @override
  String competitionYearTimes(String names) {
    return 'A different year changes the category of swimmers who already have a time: $names. Their times stay as they are, so the date keeps its year.';
  }

  @override
  String get lanesLostAction => 'Continue';

  @override
  String get disciplineChangeTitle => 'Change the discipline?';

  @override
  String disciplineChangeRace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count swimmers are',
      one: '1 swimmer is',
    );
    return '$_temp0 registered for it and will swim the changed race.';
  }

  @override
  String disciplineDeleteRegistered(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count swimmers are',
      one: '1 swimmer is',
    );
    return '\"$name\" will be removed from the running order. $_temp0 unregistered from it, and its heats are removed.';
  }

  @override
  String participantDeleteLocked(String name) {
    return '$name has a time and cannot be deleted. Times can only be cleared while the competition is running.';
  }

  @override
  String get timesRegistered => 'Registered swimmers';

  @override
  String timesEntered(int done, int total) {
    return '$done of $total entered';
  }

  @override
  String resultFieldLabel(String name) {
    return 'Result of $name';
  }

  @override
  String get resultInvalid => 'Not a time';

  @override
  String resultMenu(String name) {
    return 'Status of $name';
  }

  @override
  String get statusDns => 'Did not start (DNS)';

  @override
  String get statusDnf => 'Did not finish (DNF)';

  @override
  String get statusDsq => 'Disqualify (DSQ)…';

  @override
  String get resultClear => 'Clear result';

  @override
  String dsqTitle(String name) {
    return 'Disqualify $name?';
  }

  @override
  String get dsqReason => 'Reason (optional)';

  @override
  String get dsqAction => 'Disqualify';

  @override
  String errorSaveResult(String name) {
    return 'Could not save the result of $name';
  }

  @override
  String get resultsSubtitle => 'Rankings per category, updated live.';

  @override
  String get resultsOverall => 'Overall';

  @override
  String resultsDoneOf(int done, int total) {
    return '$done of $total';
  }

  @override
  String resultsMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Missing $count disciplines',
      one: 'Missing 1 discipline',
    );
    return '$_temp0';
  }

  @override
  String get resultsOut => 'DNS, DNF or DSQ';

  @override
  String get resultsNoCategory => 'No age group: not ranked';

  @override
  String get resultsNone => 'No results yet';

  @override
  String get columnPlace => 'Place';

  @override
  String get columnOrder => 'No.';

  @override
  String get columnName => 'Name';

  @override
  String get columnClub => 'Club';

  @override
  String get columnBorn => 'Born';

  @override
  String get columnTime => 'Time';

  @override
  String get columnGap => 'Gap';

  @override
  String get columnTotal => 'Total';

  @override
  String get columnCategory => 'Category';

  @override
  String get columnDiscipline => 'Discipline';

  @override
  String get columnDisciplines => 'Disciplines';

  @override
  String get columnLanes => 'Lanes';

  @override
  String get columnRegistered => 'Registered';

  @override
  String get columnAgeGroup => 'Age group';

  @override
  String get columnFemale => 'Female';

  @override
  String get columnMale => 'Male';

  @override
  String get columnDate => 'Date';

  @override
  String get columnLocation => 'Location';

  @override
  String get scoreboardOpen => 'Scoreboard';

  @override
  String get scoreboardFollow => 'Latest results';

  @override
  String get scoreboardAlternate => 'Latest results and next heats';

  @override
  String get scoreboardNextHeats => 'Next heats';

  @override
  String scoreboardLatest(String what) {
    return 'Latest: $what';
  }

  @override
  String scoreboardThen(String what) {
    return 'Then: $what';
  }

  @override
  String scoreboardHeatCategory(int heat, String category) {
    return 'heat $heat, $category';
  }

  @override
  String scoreboardInDiscipline(String discipline, String what) {
    return '$discipline, $what';
  }

  @override
  String get scoreboardNoNextHeats => 'Every heat has its times';

  @override
  String scoreboardPage(int page, int count) {
    return '$page / $count';
  }

  @override
  String get scoreboardClose => 'Close scoreboard';

  @override
  String registrationHasResult(String name, String discipline) {
    return '$name has a time in $discipline and stays registered.';
  }

  @override
  String get scoreboardFullScreen => 'Full screen';

  @override
  String get scoreboardExitFullScreen => 'Exit full screen';

  @override
  String disciplineShort(int distance, String stroke) {
    return '$distance $stroke';
  }

  @override
  String get closeWithDevicesTitle => 'Close for everyone?';

  @override
  String closeWithDevicesMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count other devices are',
      one: '1 other device is',
    );
    return '$_temp0 connected to the data on this computer. Closing Tempo ends their connection.';
  }

  @override
  String get closeWithDevicesAction => 'Close Tempo';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutSubtitle => 'Version, bug reports and how to contribute';

  @override
  String get aboutVersions => 'Versions';

  @override
  String get aboutClient => 'This app';

  @override
  String get aboutServer => 'Server';

  @override
  String get aboutServerNone => 'Not connected to a server';

  @override
  String get aboutServerUnknown => 'Unknown';

  @override
  String get aboutVersionDiffers =>
      'The app and the server have different versions. Update the older one if something does not work.';

  @override
  String get aboutBugTitle => 'Something not working?';

  @override
  String get aboutBugText =>
      'Tell us what happened and what you expected. Please mention both versions above.';

  @override
  String get aboutBugButton => 'Report a bug';

  @override
  String get aboutContributeTitle => 'Contribute';

  @override
  String get aboutContributeText =>
      'Tempo is open source. Fixes, translations and ideas are welcome on GitHub.';

  @override
  String get aboutContributeButton => 'Open repository';

  @override
  String get aboutLicense =>
      'Licensed under the GNU Affero General Public License, version 3 only.';

  @override
  String aboutOpenFailed(String url) {
    return 'Could not open $url. Copy the address into a browser.';
  }

  @override
  String get aboutBack => 'Back';
}
