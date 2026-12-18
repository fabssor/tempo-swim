import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Tempo'**
  String get appTitle;

  /// intl DateFormat pattern for dates, e.g. 17 May 2026.
  ///
  /// In en, this message translates to:
  /// **'d MMM y'**
  String get dateFormat;

  /// No description provided for @strokeFreestyle.
  ///
  /// In en, this message translates to:
  /// **'Freestyle'**
  String get strokeFreestyle;

  /// No description provided for @strokeBackstroke.
  ///
  /// In en, this message translates to:
  /// **'Backstroke'**
  String get strokeBackstroke;

  /// No description provided for @strokeBreaststroke.
  ///
  /// In en, this message translates to:
  /// **'Breaststroke'**
  String get strokeBreaststroke;

  /// No description provided for @strokeButterfly.
  ///
  /// In en, this message translates to:
  /// **'Butterfly'**
  String get strokeButterfly;

  /// No description provided for @strokeMedley.
  ///
  /// In en, this message translates to:
  /// **'Medley'**
  String get strokeMedley;

  /// No description provided for @strokeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown stroke'**
  String get strokeUnknown;

  /// No description provided for @strokeShortFreestyle.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get strokeShortFreestyle;

  /// No description provided for @strokeShortBackstroke.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get strokeShortBackstroke;

  /// No description provided for @strokeShortBreaststroke.
  ///
  /// In en, this message translates to:
  /// **'Breast'**
  String get strokeShortBreaststroke;

  /// No description provided for @strokeShortButterfly.
  ///
  /// In en, this message translates to:
  /// **'Fly'**
  String get strokeShortButterfly;

  /// No description provided for @strokeShortMedley.
  ///
  /// In en, this message translates to:
  /// **'IM'**
  String get strokeShortMedley;

  /// Generated discipline name, e.g. 50 m Freestyle.
  ///
  /// In en, this message translates to:
  /// **'{distance} m {stroke}'**
  String disciplineName(int distance, String stroke);

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get genderUnknown;

  /// Ranking category, e.g. Female 8–9.
  ///
  /// In en, this message translates to:
  /// **'{gender} {ageGroup}'**
  String categoryLabel(String gender, String ageGroup);

  /// Age group without limits.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get ageGroupOpen;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// No description provided for @fieldFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get fieldFirstName;

  /// No description provided for @fieldLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get fieldLastName;

  /// No description provided for @errorFieldEmpty.
  ///
  /// In en, this message translates to:
  /// **'{field} must not be empty'**
  String errorFieldEmpty(String field);

  /// No description provided for @errorFieldTooLong.
  ///
  /// In en, this message translates to:
  /// **'{field} is too long (max. {max} characters)'**
  String errorFieldTooLong(String field, int max);

  /// No description provided for @errorBirthYearMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter a birth year'**
  String get errorBirthYearMissing;

  /// No description provided for @errorBirthYearRange.
  ///
  /// In en, this message translates to:
  /// **'Birth year must be between {min} and {max}'**
  String errorBirthYearRange(int min, int max);

  /// No description provided for @errorGenderMissing.
  ///
  /// In en, this message translates to:
  /// **'Select a gender'**
  String get errorGenderMissing;

  /// No description provided for @errorAgesRange.
  ///
  /// In en, this message translates to:
  /// **'Ages must be between 0 and 150'**
  String get errorAgesRange;

  /// No description provided for @errorFromGreaterThanTo.
  ///
  /// In en, this message translates to:
  /// **'\"From\" must not be greater than \"to\"'**
  String get errorFromGreaterThanTo;

  /// No description provided for @errorBandWidth.
  ///
  /// In en, this message translates to:
  /// **'Band width must be at least 1'**
  String get errorBandWidth;

  /// No description provided for @errorOpenBelowZero.
  ///
  /// In en, this message translates to:
  /// **'No open group below age 0 possible'**
  String get errorOpenBelowZero;

  /// No description provided for @errorGroupAgesRange.
  ///
  /// In en, this message translates to:
  /// **'Group {number}: ages must be between 0 and 150'**
  String errorGroupAgesRange(int number);

  /// No description provided for @errorGroupFromGreaterThanTo.
  ///
  /// In en, this message translates to:
  /// **'Group {number}: \"from\" is greater than \"to\"'**
  String errorGroupFromGreaterThanTo(int number);

  /// No description provided for @errorGroupOpenTop.
  ///
  /// In en, this message translates to:
  /// **'Group {number}: only the last group may be open at the top'**
  String errorGroupOpenTop(int number);

  /// No description provided for @errorGroupOpenBottom.
  ///
  /// In en, this message translates to:
  /// **'Group {number}: only the first group may be open at the bottom'**
  String errorGroupOpenBottom(int number);

  /// No description provided for @errorGroupOverlap.
  ///
  /// In en, this message translates to:
  /// **'Group {number} overlaps group {previous} (order groups from youngest to oldest)'**
  String errorGroupOverlap(int number, int previous);

  /// No description provided for @bornRange.
  ///
  /// In en, this message translates to:
  /// **'born {from}–{to}'**
  String bornRange(int from, int to);

  /// No description provided for @bornYear.
  ///
  /// In en, this message translates to:
  /// **'born {year}'**
  String bornYear(int year);

  /// No description provided for @bornOrLater.
  ///
  /// In en, this message translates to:
  /// **'born {year} or later'**
  String bornOrLater(int year);

  /// No description provided for @bornOrEarlier.
  ///
  /// In en, this message translates to:
  /// **'born {year} or earlier'**
  String bornOrEarlier(int year);

  /// No description provided for @bornAll.
  ///
  /// In en, this message translates to:
  /// **'all birth years'**
  String get bornAll;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get actionCreate;

  /// No description provided for @actionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get actionAdd;

  /// No description provided for @actionTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionTryAgain;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @errorLoadData.
  ///
  /// In en, this message translates to:
  /// **'Could not load the data'**
  String get errorLoadData;

  /// No description provided for @errorUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server at {address}. Check that it is running and that the address is correct.'**
  String errorUnreachable(String address);

  /// No description provided for @errorNotTempo.
  ///
  /// In en, this message translates to:
  /// **'Something at {address} answered, but it is not a Tempo server. Check the address and the port.'**
  String errorNotTempo(String address);

  /// No description provided for @errorOutdatedServer.
  ///
  /// In en, this message translates to:
  /// **'The server is older than this app. Restart or update the server.'**
  String get errorOutdatedServer;

  /// No description provided for @errorGone.
  ///
  /// In en, this message translates to:
  /// **'It no longer exists. Someone may have deleted it on another device.'**
  String get errorGone;

  /// No description provided for @errorRejected.
  ///
  /// In en, this message translates to:
  /// **'The server did not accept the change.'**
  String get errorRejected;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on the server. Try again; if it keeps happening, restart the server.'**
  String get errorServer;

  /// No description provided for @errorUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something unexpected went wrong.'**
  String get errorUnexpected;

  /// No description provided for @errorDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get errorDetails;

  /// No description provided for @errorDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Technical details'**
  String get errorDetailsTitle;

  /// No description provided for @connectionLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get connectionLive;

  /// No description provided for @connectionConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get connectionConnecting;

  /// No description provided for @connectionReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get connectionReconnecting;

  /// No description provided for @connectionOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get connectionOffline;

  /// No description provided for @connectionSemantics.
  ///
  /// In en, this message translates to:
  /// **'Connection: {status}'**
  String connectionSemantics(String status);

  /// No description provided for @competitionNew.
  ///
  /// In en, this message translates to:
  /// **'New competition'**
  String get competitionNew;

  /// No description provided for @competitionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit competition'**
  String get competitionEdit;

  /// No description provided for @competitionNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Club Championship 2026'**
  String get competitionNameHint;

  /// No description provided for @competitionNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get competitionNameMissing;

  /// No description provided for @competitionLocation.
  ///
  /// In en, this message translates to:
  /// **'Location (optional)'**
  String get competitionLocation;

  /// No description provided for @competitionDate.
  ///
  /// In en, this message translates to:
  /// **'Date (optional)'**
  String get competitionDate;

  /// No description provided for @competitionDateHelper.
  ///
  /// In en, this message translates to:
  /// **'Its year is used to calculate the swimmers\' ages'**
  String get competitionDateHelper;

  /// No description provided for @competitionDateRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove date'**
  String get competitionDateRemove;

  /// No description provided for @competitionDatePick.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get competitionDatePick;

  /// No description provided for @competitionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Competitions'**
  String get competitionsTitle;

  /// No description provided for @competitionsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No competitions yet'**
  String get competitionsEmptyTitle;

  /// No description provided for @competitionsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Create a competition, then add its disciplines and age groups.'**
  String get competitionsEmptyMessage;

  /// No description provided for @competitionsAll.
  ///
  /// In en, this message translates to:
  /// **'All competitions'**
  String get competitionsAll;

  /// No description provided for @competitionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} on this server, newest first'**
  String competitionsCount(int count);

  /// No description provided for @competitionNoDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get competitionNoDate;

  /// No description provided for @errorCreateCompetition.
  ///
  /// In en, this message translates to:
  /// **'Could not create the competition'**
  String get errorCreateCompetition;

  /// No description provided for @errorSaveCompetition.
  ///
  /// In en, this message translates to:
  /// **'Could not save the competition'**
  String get errorSaveCompetition;

  /// No description provided for @errorDeleteCompetition.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the competition'**
  String get errorDeleteCompetition;

  /// No description provided for @competitionDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete competition?'**
  String get competitionDeleteTitle;

  /// No description provided for @competitionDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" with all its disciplines, participants, clubs and age groups will be deleted on every connected device. This cannot be undone.'**
  String competitionDeleteMessage(String name);

  /// No description provided for @competitionDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete competition'**
  String get competitionDeleteAction;

  /// No description provided for @competitionDeleteMenu.
  ///
  /// In en, this message translates to:
  /// **'Delete competition…'**
  String get competitionDeleteMenu;

  /// No description provided for @participantDeleteMenu.
  ///
  /// In en, this message translates to:
  /// **'Delete swimmer…'**
  String get participantDeleteMenu;

  /// No description provided for @competitionFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Competition'**
  String get competitionFallbackTitle;

  /// No description provided for @tabDisciplines.
  ///
  /// In en, this message translates to:
  /// **'Disciplines'**
  String get tabDisciplines;

  /// No description provided for @tabParticipants.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get tabParticipants;

  /// No description provided for @tabRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get tabRegistration;

  /// No description provided for @tabAgeGroups.
  ///
  /// In en, this message translates to:
  /// **'Age groups'**
  String get tabAgeGroups;

  /// No description provided for @competitionDeletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Competition deleted'**
  String get competitionDeletedTitle;

  /// No description provided for @competitionDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Another device deleted this competition.'**
  String get competitionDeletedMessage;

  /// No description provided for @competitionsBack.
  ///
  /// In en, this message translates to:
  /// **'Back to competitions'**
  String get competitionsBack;

  /// No description provided for @disciplineAdd.
  ///
  /// In en, this message translates to:
  /// **'Add discipline'**
  String get disciplineAdd;

  /// No description provided for @disciplineEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit discipline'**
  String get disciplineEdit;

  /// No description provided for @disciplineDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get disciplineDistance;

  /// No description provided for @disciplineStroke.
  ///
  /// In en, this message translates to:
  /// **'Stroke'**
  String get disciplineStroke;

  /// No description provided for @disciplineDistanceItem.
  ///
  /// In en, this message translates to:
  /// **'{distance} m'**
  String disciplineDistanceItem(int distance);

  /// No description provided for @disciplineLanes.
  ///
  /// In en, this message translates to:
  /// **'Number of lanes'**
  String get disciplineLanes;

  /// No description provided for @disciplineLanesHelper.
  ///
  /// In en, this message translates to:
  /// **'Lanes used for this discipline (1–{max})'**
  String disciplineLanesHelper(int max);

  /// No description provided for @disciplineLanesError.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from 1 to {max}'**
  String disciplineLanesError(int max);

  /// No description provided for @disciplineDuplicate.
  ///
  /// In en, this message translates to:
  /// **'{name} already exists in this competition.'**
  String disciplineDuplicate(String name);

  /// No description provided for @errorAddDiscipline.
  ///
  /// In en, this message translates to:
  /// **'Could not add the discipline'**
  String get errorAddDiscipline;

  /// No description provided for @errorSaveDiscipline.
  ///
  /// In en, this message translates to:
  /// **'Could not save the discipline'**
  String get errorSaveDiscipline;

  /// No description provided for @errorDeleteDiscipline.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the discipline'**
  String get errorDeleteDiscipline;

  /// No description provided for @errorReorder.
  ///
  /// In en, this message translates to:
  /// **'Could not change the order'**
  String get errorReorder;

  /// No description provided for @disciplineDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete discipline?'**
  String get disciplineDeleteTitle;

  /// No description provided for @disciplineDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed from the running order.'**
  String disciplineDeleteMessage(String name);

  /// No description provided for @disciplineDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete discipline'**
  String get disciplineDeleteAction;

  /// No description provided for @disciplinesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No disciplines yet'**
  String get disciplinesEmptyTitle;

  /// No description provided for @disciplinesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add the races of this competition. You can change their running order later.'**
  String get disciplinesEmptyMessage;

  /// No description provided for @disciplinesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 discipline} other{{count} disciplines}} in running order'**
  String disciplinesSubtitle(int count);

  /// No description provided for @disciplinePosition.
  ///
  /// In en, this message translates to:
  /// **'Position {position}'**
  String disciplinePosition(int position);

  /// No description provided for @disciplineLaneCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 lane} other{{count} lanes}}'**
  String disciplineLaneCount(int count);

  /// No description provided for @moreActionsFor.
  ///
  /// In en, this message translates to:
  /// **'More actions for {name}'**
  String moreActionsFor(String name);

  /// No description provided for @moveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get moveUp;

  /// No description provided for @moveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get moveDown;

  /// No description provided for @deleteEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Delete…'**
  String get deleteEllipsis;

  /// No description provided for @dragToReorder.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get dragToReorder;

  /// No description provided for @errorSaveAgeGroups.
  ///
  /// In en, this message translates to:
  /// **'Could not save the age groups'**
  String get errorSaveAgeGroups;

  /// No description provided for @ageGroupsSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set up age groups'**
  String get ageGroupsSetUp;

  /// No description provided for @ageGroupsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit age groups'**
  String get ageGroupsEdit;

  /// No description provided for @ageGroupsTitle.
  ///
  /// In en, this message translates to:
  /// **'Age groups'**
  String get ageGroupsTitle;

  /// No description provided for @ageGroupsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Female and male swimmers are ranked separately in each group.'**
  String get ageGroupsSubtitle;

  /// No description provided for @ageGroupsNone.
  ///
  /// In en, this message translates to:
  /// **'No age groups'**
  String get ageGroupsNone;

  /// No description provided for @ageGroupsNoneMessage.
  ///
  /// In en, this message translates to:
  /// **'All swimmers compete in one open group per gender.'**
  String get ageGroupsNoneMessage;

  /// No description provided for @ageGroupsUnassigned.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 swimmer has no group} other{{count} swimmers have no group}}'**
  String ageGroupsUnassigned(int count);

  /// No description provided for @ageGroupsUnassignedDetail.
  ///
  /// In en, this message translates to:
  /// **'Their age is not covered by any group, so they would not be ranked.'**
  String get ageGroupsUnassignedDetail;

  /// No description provided for @ageGroupsUnassignedHint.
  ///
  /// In en, this message translates to:
  /// **'Edit the age groups to include them.'**
  String get ageGroupsUnassignedHint;

  /// No description provided for @ageGroupsGaps.
  ///
  /// In en, this message translates to:
  /// **'Ages without a group: {ages}'**
  String ageGroupsGaps(String ages);

  /// No description provided for @ageGroupsGapsDetail.
  ///
  /// In en, this message translates to:
  /// **'Swimmers of these ages would not be ranked.'**
  String get ageGroupsGapsDetail;

  /// No description provided for @ageGroupsGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate groups'**
  String get ageGroupsGenerate;

  /// No description provided for @ageGroupsGenerateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Creates groups of equal width. This replaces the list below.'**
  String get ageGroupsGenerateSubtitle;

  /// No description provided for @ageGroupsSwimmerAges.
  ///
  /// In en, this message translates to:
  /// **'Swimmers are {min}–{max} years old.'**
  String ageGroupsSwimmerAges(int min, int max);

  /// No description provided for @ageGroupsFromAge.
  ///
  /// In en, this message translates to:
  /// **'From age'**
  String get ageGroupsFromAge;

  /// No description provided for @ageGroupsToAge.
  ///
  /// In en, this message translates to:
  /// **'To age'**
  String get ageGroupsToAge;

  /// No description provided for @ageGroupsYearsPerGroup.
  ///
  /// In en, this message translates to:
  /// **'Years per group'**
  String get ageGroupsYearsPerGroup;

  /// No description provided for @ageGroupsOpenBelow.
  ///
  /// In en, this message translates to:
  /// **'Open group for younger swimmers'**
  String get ageGroupsOpenBelow;

  /// No description provided for @ageGroupsOpenAbove.
  ///
  /// In en, this message translates to:
  /// **'Open group for older swimmers'**
  String get ageGroupsOpenAbove;

  /// No description provided for @ageGroupsGenerateAction.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get ageGroupsGenerateAction;

  /// No description provided for @ageGroupsList.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get ageGroupsList;

  /// No description provided for @ageGroupsDraftSubtitle.
  ///
  /// In en, this message translates to:
  /// **'From youngest to oldest. Leave a field empty for \"open\".'**
  String get ageGroupsDraftSubtitle;

  /// No description provided for @ageGroupsDraftEmpty.
  ///
  /// In en, this message translates to:
  /// **'No groups: all swimmers compete in one open group per gender.'**
  String get ageGroupsDraftEmpty;

  /// No description provided for @ageGroupsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add group'**
  String get ageGroupsAdd;

  /// No description provided for @ageGroupsFixToSave.
  ///
  /// In en, this message translates to:
  /// **'Fix the highlighted group to save.'**
  String get ageGroupsFixToSave;

  /// No description provided for @ageGroupsNotSaved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 group} other{{count} groups}}, not saved yet'**
  String ageGroupsNotSaved(int count);

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @ageGroupsSave.
  ///
  /// In en, this message translates to:
  /// **'Save age groups'**
  String get ageGroupsSave;

  /// No description provided for @ageGroupNumber.
  ///
  /// In en, this message translates to:
  /// **'Group {number}'**
  String ageGroupNumber(int number);

  /// No description provided for @ageGroupFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get ageGroupFrom;

  /// No description provided for @ageGroupTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get ageGroupTo;

  /// No description provided for @ageGroupOpenHint.
  ///
  /// In en, this message translates to:
  /// **'open'**
  String get ageGroupOpenHint;

  /// No description provided for @ageGroupRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove group {number}'**
  String ageGroupRemove(int number);

  /// No description provided for @ageGroupNoSwimmers.
  ///
  /// In en, this message translates to:
  /// **'no swimmers'**
  String get ageGroupNoSwimmers;

  /// No description provided for @ageGroupCounts.
  ///
  /// In en, this message translates to:
  /// **'{female} female, {male} male'**
  String ageGroupCounts(int female, int male);

  /// No description provided for @clubName.
  ///
  /// In en, this message translates to:
  /// **'Club name'**
  String get clubName;

  /// No description provided for @errorAddClub.
  ///
  /// In en, this message translates to:
  /// **'Could not add the club'**
  String get errorAddClub;

  /// No description provided for @errorRenameClub.
  ///
  /// In en, this message translates to:
  /// **'Could not rename the club'**
  String get errorRenameClub;

  /// No description provided for @errorDeleteClub.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the club'**
  String get errorDeleteClub;

  /// No description provided for @clubDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete club?'**
  String get clubDeleteTitle;

  /// No description provided for @clubDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be deleted.'**
  String clubDeleteMessage(String name);

  /// No description provided for @clubDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete club'**
  String get clubDeleteAction;

  /// No description provided for @clubsTitle.
  ///
  /// In en, this message translates to:
  /// **'Clubs'**
  String get clubsTitle;

  /// No description provided for @clubsInfo.
  ///
  /// In en, this message translates to:
  /// **'Clubs appear on start lists and results. Renaming changes the club for all its swimmers.'**
  String get clubsInfo;

  /// No description provided for @clubsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No clubs yet.'**
  String get clubsEmpty;

  /// No description provided for @clubNew.
  ///
  /// In en, this message translates to:
  /// **'New club'**
  String get clubNew;

  /// No description provided for @clubDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This club already exists'**
  String get clubDuplicate;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @swimmerCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 swimmer} other{{count} swimmers}}'**
  String swimmerCount(int count);

  /// No description provided for @renameItem.
  ///
  /// In en, this message translates to:
  /// **'Rename {name}'**
  String renameItem(String name);

  /// No description provided for @deleteItem.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String deleteItem(String name);

  /// No description provided for @clubDeleteLocked.
  ///
  /// In en, this message translates to:
  /// **'Clubs with swimmers cannot be deleted'**
  String get clubDeleteLocked;

  /// No description provided for @clubRename.
  ///
  /// In en, this message translates to:
  /// **'Rename club'**
  String get clubRename;

  /// No description provided for @actionRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get actionRename;

  /// No description provided for @errorImportParticipants.
  ///
  /// In en, this message translates to:
  /// **'Could not import the participants'**
  String get errorImportParticipants;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Import participants'**
  String get importTitle;

  /// No description provided for @importInfo.
  ///
  /// In en, this message translates to:
  /// **'Copies swimmers with their clubs. Registrations are not copied, since the disciplines differ.'**
  String get importInfo;

  /// No description provided for @importFrom.
  ///
  /// In en, this message translates to:
  /// **'From competition'**
  String get importFrom;

  /// No description provided for @importAction.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Import 1 participant} other{Import {count} participants}}'**
  String importAction(int count);

  /// No description provided for @importChooseSource.
  ///
  /// In en, this message translates to:
  /// **'Choose the competition to copy from.'**
  String get importChooseSource;

  /// No description provided for @errorLoadParticipants.
  ///
  /// In en, this message translates to:
  /// **'Could not load the participants'**
  String get errorLoadParticipants;

  /// No description provided for @importSourceEmpty.
  ///
  /// In en, this message translates to:
  /// **'This competition has no participants.'**
  String get importSourceEmpty;

  /// No description provided for @importSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all ({count})'**
  String importSelectAll(int count);

  /// No description provided for @importAlreadyCount.
  ///
  /// In en, this message translates to:
  /// **'{count} already in this competition'**
  String importAlreadyCount(int count);

  /// No description provided for @importAlready.
  ///
  /// In en, this message translates to:
  /// **'already in this competition'**
  String get importAlready;

  /// No description provided for @participantAdd.
  ///
  /// In en, this message translates to:
  /// **'Add participant'**
  String get participantAdd;

  /// No description provided for @participantEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit participant'**
  String get participantEdit;

  /// No description provided for @participantAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {name}'**
  String participantAdded(String name);

  /// No description provided for @participantAddedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} participants added so far.'**
  String participantAddedCount(int count);

  /// No description provided for @fieldBirthYear.
  ///
  /// In en, this message translates to:
  /// **'Birth year'**
  String get fieldBirthYear;

  /// No description provided for @birthYearHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 2015'**
  String get birthYearHint;

  /// No description provided for @fieldGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get fieldGender;

  /// No description provided for @participantDuplicate.
  ///
  /// In en, this message translates to:
  /// **'{name} ({year}) is already in this competition.'**
  String participantDuplicate(String name, int year);

  /// No description provided for @participantNoDisciplines.
  ///
  /// In en, this message translates to:
  /// **'The competition has no disciplines yet.'**
  String get participantNoDisciplines;

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// No description provided for @participantSaveAndAdd.
  ///
  /// In en, this message translates to:
  /// **'Save and add another'**
  String get participantSaveAndAdd;

  /// No description provided for @fieldClubOptional.
  ///
  /// In en, this message translates to:
  /// **'Club (optional)'**
  String get fieldClubOptional;

  /// No description provided for @clubWillBeCreated.
  ///
  /// In en, this message translates to:
  /// **'New club \"{name}\" will be created'**
  String clubWillBeCreated(String name);

  /// No description provided for @noClub.
  ///
  /// In en, this message translates to:
  /// **'No club'**
  String get noClub;

  /// No description provided for @categoryHint.
  ///
  /// In en, this message translates to:
  /// **'The category follows from birth year and gender.'**
  String get categoryHint;

  /// No description provided for @categoryNoAgeGroup.
  ///
  /// In en, this message translates to:
  /// **'No age group for age {age}'**
  String categoryNoAgeGroup(int age);

  /// No description provided for @categoryNoAgeGroupDetail.
  ///
  /// In en, this message translates to:
  /// **'The swimmer would not be ranked. Adjust the age groups to include this age.'**
  String get categoryNoAgeGroupDetail;

  /// No description provided for @categoryInfo.
  ///
  /// In en, this message translates to:
  /// **'Category: {category}'**
  String categoryInfo(String category);

  /// No description provided for @categoryAge.
  ///
  /// In en, this message translates to:
  /// **'Age {age} in {year}.'**
  String categoryAge(int age, int year);

  /// No description provided for @errorSaveParticipant.
  ///
  /// In en, this message translates to:
  /// **'Could not save the participant'**
  String get errorSaveParticipant;

  /// No description provided for @errorDeleteParticipant.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the participant'**
  String get errorDeleteParticipant;

  /// No description provided for @participantDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete participant?'**
  String get participantDeleteTitle;

  /// No description provided for @participantDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} will be removed from this competition{count, plural, =0{} =1{ together with one registration} other{ together with {count} registrations}}.'**
  String participantDeleteMessage(String name, int count);

  /// No description provided for @participantDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete participant'**
  String get participantDeleteAction;

  /// No description provided for @importResult.
  ///
  /// In en, this message translates to:
  /// **'Imported {count, plural, =1{1 participant} other{{count} participants}}{skipped, plural, =0{} other{, {skipped} already existed}}.'**
  String importResult(int count, int skipped);

  /// No description provided for @participantsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No participants yet'**
  String get participantsEmptyTitle;

  /// No description provided for @participantsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add swimmers one by one, or copy them from a previous competition.'**
  String get participantsEmptyMessage;

  /// No description provided for @importEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Import…'**
  String get importEllipsis;

  /// No description provided for @participantsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{participants, plural, =1{1 participant} other{{participants} participants}}{clubs, plural, =0{} =1{ from 1 club} other{ from {clubs} clubs}}'**
  String participantsSubtitle(int participants, int clubs);

  /// No description provided for @participantsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name, birth year or club'**
  String get participantsSearchHint;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @searchNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No participant matches \"{query}\".'**
  String searchNoMatch(String query);

  /// No description provided for @noAgeGroup.
  ///
  /// In en, this message translates to:
  /// **'{gender}, no age group'**
  String noAgeGroup(String gender);

  /// No description provided for @notRegistered.
  ///
  /// In en, this message translates to:
  /// **'not registered'**
  String get notRegistered;

  /// No description provided for @errorChangeRegistration.
  ///
  /// In en, this message translates to:
  /// **'Could not change the registration of {name}'**
  String errorChangeRegistration(String name);

  /// No description provided for @registrationEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to register yet'**
  String get registrationEmptyTitle;

  /// No description provided for @registrationNeedDisciplines.
  ///
  /// In en, this message translates to:
  /// **'Add disciplines first, then register participants for them here.'**
  String get registrationNeedDisciplines;

  /// No description provided for @registrationNeedParticipants.
  ///
  /// In en, this message translates to:
  /// **'Add participants first, then register them for disciplines here.'**
  String get registrationNeedParticipants;

  /// No description provided for @registrationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 registration} other{{count} registrations}}'**
  String registrationSubtitle(int count);

  /// No description provided for @registrationSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or club'**
  String get registrationSearchHint;

  /// No description provided for @registrationParticipant.
  ///
  /// In en, this message translates to:
  /// **'Participant'**
  String get registrationParticipant;

  /// No description provided for @registrationAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get registrationAll;

  /// No description provided for @registrationAllFor.
  ///
  /// In en, this message translates to:
  /// **'All disciplines for {name}'**
  String registrationAllFor(String name);

  /// No description provided for @localFolderMissing.
  ///
  /// In en, this message translates to:
  /// **'The data folder does not exist.'**
  String get localFolderMissing;

  /// No description provided for @localPortInUse.
  ///
  /// In en, this message translates to:
  /// **'Port {port} is already in use by another program on this computer.'**
  String localPortInUse(int port);

  /// No description provided for @localPortInUseHint.
  ///
  /// In en, this message translates to:
  /// **'Close that program, or turn off access from other devices.'**
  String get localPortInUseHint;

  /// No description provided for @localStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start.'**
  String get localStartFailed;

  /// No description provided for @localOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'The data could not be opened.'**
  String get localOpenFailed;

  /// No description provided for @connectUseFolder.
  ///
  /// In en, this message translates to:
  /// **'Use this folder'**
  String get connectUseFolder;

  /// No description provided for @connectOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the data'**
  String get connectOpenFailed;

  /// No description provided for @connectFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not connect'**
  String get connectFailed;

  /// No description provided for @connectIntro.
  ///
  /// In en, this message translates to:
  /// **'Keep the competition on this computer, or join one that runs elsewhere on the network.'**
  String get connectIntro;

  /// No description provided for @connectIntroRemoteOnly.
  ///
  /// In en, this message translates to:
  /// **'Join a competition that runs on a computer elsewhere on the network.'**
  String get connectIntroRemoteOnly;

  /// No description provided for @connectModeLocal.
  ///
  /// In en, this message translates to:
  /// **'On this computer'**
  String get connectModeLocal;

  /// No description provided for @connectModeRemote.
  ///
  /// In en, this message translates to:
  /// **'Connect to server'**
  String get connectModeRemote;

  /// No description provided for @connectLocalTitle.
  ///
  /// In en, this message translates to:
  /// **'Data on this computer'**
  String get connectLocalTitle;

  /// No description provided for @connectLocalInfo.
  ///
  /// In en, this message translates to:
  /// **'All competitions are saved in one folder.'**
  String get connectLocalInfo;

  /// No description provided for @connectLocalUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available in this installation'**
  String get connectLocalUnavailable;

  /// No description provided for @connectLocalUnavailableDetail.
  ///
  /// In en, this message translates to:
  /// **'Keeping data on this computer needs the full desktop version. You can still connect to a server.'**
  String get connectLocalUnavailableDetail;

  /// No description provided for @connectChooseOther.
  ///
  /// In en, this message translates to:
  /// **'Choose another folder…'**
  String get connectChooseOther;

  /// No description provided for @connectShare.
  ///
  /// In en, this message translates to:
  /// **'Allow other devices to connect'**
  String get connectShare;

  /// No description provided for @connectShareDetail.
  ///
  /// In en, this message translates to:
  /// **'Other computers and tablets on the same network can view and enter data. When off, only this computer can open it.'**
  String get connectShareDetail;

  /// No description provided for @connectDataClosed.
  ///
  /// In en, this message translates to:
  /// **'The data was closed'**
  String get connectDataClosed;

  /// No description provided for @connectOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening…'**
  String get connectOpening;

  /// No description provided for @connectChooseAndOpen.
  ///
  /// In en, this message translates to:
  /// **'Choose folder and open'**
  String get connectChooseAndOpen;

  /// No description provided for @connectOpenFolder.
  ///
  /// In en, this message translates to:
  /// **'Open {folder}'**
  String connectOpenFolder(String folder);

  /// No description provided for @connectRemoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Server on the network'**
  String get connectRemoteTitle;

  /// No description provided for @connectRemoteInfo.
  ///
  /// In en, this message translates to:
  /// **'Use the address shown on the computer that holds the competition.'**
  String get connectRemoteInfo;

  /// No description provided for @connectHost.
  ///
  /// In en, this message translates to:
  /// **'Host or IP address'**
  String get connectHost;

  /// No description provided for @connectHostHelper.
  ///
  /// In en, this message translates to:
  /// **'For example 192.168.1.20'**
  String get connectHostHelper;

  /// No description provided for @connectHostMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the server address'**
  String get connectHostMissing;

  /// No description provided for @connectPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get connectPort;

  /// No description provided for @connectPortInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a port between 1 and 65535'**
  String get connectPortInvalid;

  /// No description provided for @connectConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connectConnect;

  /// No description provided for @localOnlyHere.
  ///
  /// In en, this message translates to:
  /// **'Only on this computer'**
  String get localOnlyHere;

  /// No description provided for @localDataFolder.
  ///
  /// In en, this message translates to:
  /// **'Data folder: {folder}'**
  String localDataFolder(String folder);

  /// No description provided for @sidebarCloseLocal.
  ///
  /// In en, this message translates to:
  /// **'Close data folder'**
  String get sidebarCloseLocal;

  /// No description provided for @sidebarSetup.
  ///
  /// In en, this message translates to:
  /// **'Setup'**
  String get sidebarSetup;

  /// No description provided for @sidebarExecution.
  ///
  /// In en, this message translates to:
  /// **'Execution'**
  String get sidebarExecution;

  /// No description provided for @sidebarDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get sidebarDisconnect;

  /// No description provided for @otherDevices.
  ///
  /// In en, this message translates to:
  /// **'Other devices'**
  String get otherDevices;

  /// No description provided for @otherDevicesIntro.
  ///
  /// In en, this message translates to:
  /// **'On another computer or tablet in this network, choose “{mode}” and enter:'**
  String otherDevicesIntro(String mode);

  /// No description provided for @otherDevicesNoAddress.
  ///
  /// In en, this message translates to:
  /// **'This computer has no network address. Connect it to the network that the other devices use.'**
  String get otherDevicesNoAddress;

  /// No description provided for @footerServer.
  ///
  /// In en, this message translates to:
  /// **'{name}, version {version}'**
  String footerServer(String name, String version);

  /// No description provided for @heatsClearThis.
  ///
  /// In en, this message translates to:
  /// **'This discipline'**
  String get heatsClearThis;

  /// No description provided for @heatsClearEvery.
  ///
  /// In en, this message translates to:
  /// **'All disciplines'**
  String get heatsClearEvery;

  /// No description provided for @tabHeats.
  ///
  /// In en, this message translates to:
  /// **'Heats'**
  String get tabHeats;

  /// No description provided for @heatsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Drag a swimmer onto a lane, or tap the swimmer and then the lane.'**
  String get heatsSubtitle;

  /// No description provided for @heatsNeedDisciplines.
  ///
  /// In en, this message translates to:
  /// **'Add disciplines and register swimmers first.'**
  String get heatsNeedDisciplines;

  /// No description provided for @heatsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No heats yet'**
  String get heatsEmptyTitle;

  /// No description provided for @heatsNotSeeded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nobody is registered for this discipline yet.} =1{1 swimmer is registered. Seed the heats to assign a lane.} other{{count} swimmers are registered. Seed the heats to assign lanes.}}'**
  String heatsNotSeeded(int count);

  /// No description provided for @heatsSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 heat} other{{count} heats}} with {lanes} lanes'**
  String heatsSummary(int count, int lanes);

  /// No description provided for @heatsSeed.
  ///
  /// In en, this message translates to:
  /// **'Seed heats'**
  String get heatsSeed;

  /// No description provided for @heatsReseed.
  ///
  /// In en, this message translates to:
  /// **'Reseed'**
  String get heatsReseed;

  /// No description provided for @heatsReseedTitle.
  ///
  /// In en, this message translates to:
  /// **'Reseed {discipline}?'**
  String heatsReseedTitle(String discipline);

  /// No description provided for @heatsReseedMessage.
  ///
  /// In en, this message translates to:
  /// **'All heats and lanes of this discipline are replaced by a new random seeding on all connected devices. Manual changes are lost.'**
  String get heatsReseedMessage;

  /// No description provided for @heatsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear heats'**
  String get heatsClear;

  /// No description provided for @heatsClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear the heats of {discipline}?'**
  String heatsClearTitle(String discipline);

  /// No description provided for @heatsClearMessage.
  ///
  /// In en, this message translates to:
  /// **'All heats and lanes of this discipline are removed on all connected devices.'**
  String get heatsClearMessage;

  /// No description provided for @heatsClearAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear all heats?'**
  String get heatsClearAllTitle;

  /// No description provided for @heatsClearAllMessage.
  ///
  /// In en, this message translates to:
  /// **'The heats and lanes of every discipline are removed on all connected devices.'**
  String get heatsClearAllMessage;

  /// No description provided for @heatsAddHeat.
  ///
  /// In en, this message translates to:
  /// **'Add heat'**
  String get heatsAddHeat;

  /// No description provided for @heatLabel.
  ///
  /// In en, this message translates to:
  /// **'Heat {number}'**
  String heatLabel(int number);

  /// No description provided for @heatOccupancy.
  ///
  /// In en, this message translates to:
  /// **'{used} of {lanes} lanes'**
  String heatOccupancy(int used, int lanes);

  /// No description provided for @heatDelete.
  ///
  /// In en, this message translates to:
  /// **'Remove empty heat'**
  String get heatDelete;

  /// No description provided for @laneFree.
  ///
  /// In en, this message translates to:
  /// **'free'**
  String get laneFree;

  /// No description provided for @laneSemantic.
  ///
  /// In en, this message translates to:
  /// **'Lane {lane}: {swimmer}'**
  String laneSemantic(int lane, String swimmer);

  /// No description provided for @heatsRemoveSwimmer.
  ///
  /// In en, this message translates to:
  /// **'Remove from heat'**
  String get heatsRemoveSwimmer;

  /// No description provided for @heatsUnassignedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not in a heat'**
  String get heatsUnassignedTitle;

  /// No description provided for @heatsUnassignedNone.
  ///
  /// In en, this message translates to:
  /// **'Every registered swimmer has a lane.'**
  String get heatsUnassignedNone;

  /// No description provided for @heatsNoCategory.
  ///
  /// In en, this message translates to:
  /// **'No age group: cannot be put into a heat'**
  String get heatsNoCategory;

  /// No description provided for @heatsSelected.
  ///
  /// In en, this message translates to:
  /// **'{name} selected: tap a lane in a heat of the same category.'**
  String heatsSelected(String name);

  /// No description provided for @errorSeedHeats.
  ///
  /// In en, this message translates to:
  /// **'Could not seed the heats'**
  String get errorSeedHeats;

  /// No description provided for @errorSaveHeats.
  ///
  /// In en, this message translates to:
  /// **'Could not save the heats'**
  String get errorSaveHeats;

  /// No description provided for @errorHeatLaneRange.
  ///
  /// In en, this message translates to:
  /// **'Heat {heat}: lane {lane} does not exist (the discipline has {laneCount} lanes)'**
  String errorHeatLaneRange(int heat, int lane, int laneCount);

  /// No description provided for @errorHeatLaneTwice.
  ///
  /// In en, this message translates to:
  /// **'Heat {heat}: lane {lane} is used twice'**
  String errorHeatLaneTwice(int heat, int lane);

  /// No description provided for @errorHeatNotRegistered.
  ///
  /// In en, this message translates to:
  /// **'Heat {heat}: a swimmer is not registered for the discipline'**
  String errorHeatNotRegistered(int heat);

  /// No description provided for @errorHeatSwimmerTwice.
  ///
  /// In en, this message translates to:
  /// **'Heat {heat}: a swimmer has more than one lane'**
  String errorHeatSwimmerTwice(int heat);

  /// No description provided for @errorHeatCategory.
  ///
  /// In en, this message translates to:
  /// **'Heat {heat}: a swimmer belongs to another category'**
  String errorHeatCategory(int heat);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System language'**
  String get languageSystem;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsSystem;

  /// No description provided for @settingsLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsLight;

  /// No description provided for @settingsDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsDark;

  /// No description provided for @tabTimes.
  ///
  /// In en, this message translates to:
  /// **'Times'**
  String get tabTimes;

  /// No description provided for @tabResults.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get tabResults;

  /// No description provided for @timesPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous heat'**
  String get timesPrevious;

  /// No description provided for @timesNext.
  ///
  /// In en, this message translates to:
  /// **'Next heat'**
  String get timesNext;

  /// No description provided for @timesHelp.
  ///
  /// In en, this message translates to:
  /// **'Type 5589 for 0:55.89, or DNS, DNF, DSQ. Enter saves and moves on; Page Up and Page Down change the heat.'**
  String get timesHelp;

  /// No description provided for @timesPreviousKey.
  ///
  /// In en, this message translates to:
  /// **'Page Up'**
  String get timesPreviousKey;

  /// No description provided for @timesNextKey.
  ///
  /// In en, this message translates to:
  /// **'Page Down'**
  String get timesNextKey;

  /// No description provided for @timesHeatOf.
  ///
  /// In en, this message translates to:
  /// **'Heat {number} of {count}'**
  String timesHeatOf(int number, int count);

  /// No description provided for @timesStripLabel.
  ///
  /// In en, this message translates to:
  /// **'Running order'**
  String get timesStripLabel;

  /// No description provided for @timesStripEntry.
  ///
  /// In en, this message translates to:
  /// **'{discipline}, {page}'**
  String timesStripEntry(String discipline, String page);

  /// No description provided for @timesUnlikelyTitle.
  ///
  /// In en, this message translates to:
  /// **'Is {time} right?'**
  String timesUnlikelyTitle(String time);

  /// No description provided for @timesUnlikelyMessage.
  ///
  /// In en, this message translates to:
  /// **'The time of {name} is far off the others in this discipline and category, which are around {median}. Check for a typo.'**
  String timesUnlikelyMessage(String name, String median);

  /// No description provided for @timesUnlikelyCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct it'**
  String get timesUnlikelyCorrect;

  /// No description provided for @timesUnlikelySave.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get timesUnlikelySave;

  /// No description provided for @startTitle.
  ///
  /// In en, this message translates to:
  /// **'Start the competition?'**
  String get startTitle;

  /// No description provided for @startMessage.
  ///
  /// In en, this message translates to:
  /// **'The whole setup is locked on all devices: disciplines, age groups, participants, clubs, registrations and heats. You can go back to setup under Times at any time; entered times are kept.'**
  String get startMessage;

  /// No description provided for @startAction.
  ///
  /// In en, this message translates to:
  /// **'Start competition'**
  String get startAction;

  /// No description provided for @reopenTitle.
  ///
  /// In en, this message translates to:
  /// **'Go back to setup?'**
  String get reopenTitle;

  /// No description provided for @reopenMessage.
  ///
  /// In en, this message translates to:
  /// **'The setup can be changed again on all devices; entered times are kept and their swimmers stay. No times can be entered until the competition is started again.'**
  String get reopenMessage;

  /// No description provided for @reopenAction.
  ///
  /// In en, this message translates to:
  /// **'Back to setup'**
  String get reopenAction;

  /// No description provided for @errorStart.
  ///
  /// In en, this message translates to:
  /// **'Could not start the competition'**
  String get errorStart;

  /// No description provided for @errorReopen.
  ///
  /// In en, this message translates to:
  /// **'Could not go back to setup'**
  String get errorReopen;

  /// No description provided for @timesNotStartedTitle.
  ///
  /// In en, this message translates to:
  /// **'The competition has not started'**
  String get timesNotStartedTitle;

  /// No description provided for @timesNotStartedMessage.
  ///
  /// In en, this message translates to:
  /// **'Start it to enter times. This locks the setup.'**
  String get timesNotStartedMessage;

  /// No description provided for @resumeTitle.
  ///
  /// In en, this message translates to:
  /// **'Resume the competition?'**
  String get resumeTitle;

  /// No description provided for @resumeAction.
  ///
  /// In en, this message translates to:
  /// **'Resume competition'**
  String get resumeAction;

  /// No description provided for @timesPausedTitle.
  ///
  /// In en, this message translates to:
  /// **'The competition is paused for setup changes'**
  String get timesPausedTitle;

  /// No description provided for @timesPausedMessage.
  ///
  /// In en, this message translates to:
  /// **'Resume it to enter times again. This locks the setup; entered times are kept.'**
  String get timesPausedMessage;

  /// No description provided for @timesNoSwimmers.
  ///
  /// In en, this message translates to:
  /// **'Nobody is registered yet. Go back to setup to add disciplines and register swimmers.'**
  String get timesNoSwimmers;

  /// No description provided for @setupLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked while the competition runs.'**
  String get setupLocked;

  /// No description provided for @timesKeptMessage.
  ///
  /// In en, this message translates to:
  /// **'Swimmers with a time stay registered, in their heats and in their category: {names}.'**
  String timesKeptMessage(String names);

  /// No description provided for @disciplineHasTimes.
  ///
  /// In en, this message translates to:
  /// **'The discipline has times: it cannot be deleted, and its distance and stroke cannot change.'**
  String get disciplineHasTimes;

  /// No description provided for @lanesLostTitle.
  ///
  /// In en, this message translates to:
  /// **'Take swimmers out of their heats?'**
  String get lanesLostTitle;

  /// No description provided for @lanesLostMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 swimmer loses their lane} other{{count} swimmers lose their lanes}} in the heats because of this change. Place them again afterwards, or seed anew.'**
  String lanesLostMessage(int count);

  /// No description provided for @competitionYearLocked.
  ///
  /// In en, this message translates to:
  /// **'The year of the date cannot change while the competition has started: the swimmers\' ages, and so their categories, would change.'**
  String get competitionYearLocked;

  /// No description provided for @competitionYearTimes.
  ///
  /// In en, this message translates to:
  /// **'A different year changes the category of swimmers who already have a time: {names}. Their times stay as they are, so the date keeps its year.'**
  String competitionYearTimes(String names);

  /// No description provided for @lanesLostAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get lanesLostAction;

  /// No description provided for @disciplineChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change the discipline?'**
  String get disciplineChangeTitle;

  /// No description provided for @disciplineChangeRace.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 swimmer is} other{{count} swimmers are}} registered for it and will swim the changed race.'**
  String disciplineChangeRace(int count);

  /// No description provided for @disciplineDeleteRegistered.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed from the running order. {count, plural, =1{1 swimmer is} other{{count} swimmers are}} unregistered from it, and its heats are removed.'**
  String disciplineDeleteRegistered(String name, int count);

  /// No description provided for @participantDeleteLocked.
  ///
  /// In en, this message translates to:
  /// **'{name} has a time and cannot be deleted. Times can only be cleared while the competition is running.'**
  String participantDeleteLocked(String name);

  /// No description provided for @timesRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registered swimmers'**
  String get timesRegistered;

  /// No description provided for @timesEntered.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} entered'**
  String timesEntered(int done, int total);

  /// No description provided for @resultFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Result of {name}'**
  String resultFieldLabel(String name);

  /// No description provided for @resultInvalid.
  ///
  /// In en, this message translates to:
  /// **'Not a time'**
  String get resultInvalid;

  /// No description provided for @resultMenu.
  ///
  /// In en, this message translates to:
  /// **'Status of {name}'**
  String resultMenu(String name);

  /// No description provided for @statusDns.
  ///
  /// In en, this message translates to:
  /// **'Did not start (DNS)'**
  String get statusDns;

  /// No description provided for @statusDnf.
  ///
  /// In en, this message translates to:
  /// **'Did not finish (DNF)'**
  String get statusDnf;

  /// No description provided for @statusDsq.
  ///
  /// In en, this message translates to:
  /// **'Disqualify (DSQ)…'**
  String get statusDsq;

  /// No description provided for @resultClear.
  ///
  /// In en, this message translates to:
  /// **'Clear result'**
  String get resultClear;

  /// No description provided for @dsqTitle.
  ///
  /// In en, this message translates to:
  /// **'Disqualify {name}?'**
  String dsqTitle(String name);

  /// No description provided for @dsqReason.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get dsqReason;

  /// No description provided for @dsqAction.
  ///
  /// In en, this message translates to:
  /// **'Disqualify'**
  String get dsqAction;

  /// No description provided for @errorSaveResult.
  ///
  /// In en, this message translates to:
  /// **'Could not save the result of {name}'**
  String errorSaveResult(String name);

  /// No description provided for @resultsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Rankings per category, updated live.'**
  String get resultsSubtitle;

  /// No description provided for @resultsOverall.
  ///
  /// In en, this message translates to:
  /// **'Overall'**
  String get resultsOverall;

  /// No description provided for @resultsDoneOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String resultsDoneOf(int done, int total);

  /// No description provided for @resultsMissing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Missing 1 discipline} other{Missing {count} disciplines}}'**
  String resultsMissing(int count);

  /// No description provided for @resultsOut.
  ///
  /// In en, this message translates to:
  /// **'DNS, DNF or DSQ'**
  String get resultsOut;

  /// No description provided for @resultsNoCategory.
  ///
  /// In en, this message translates to:
  /// **'No age group: not ranked'**
  String get resultsNoCategory;

  /// No description provided for @resultsNone.
  ///
  /// In en, this message translates to:
  /// **'No results yet'**
  String get resultsNone;

  /// No description provided for @columnPlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get columnPlace;

  /// No description provided for @columnOrder.
  ///
  /// In en, this message translates to:
  /// **'No.'**
  String get columnOrder;

  /// No description provided for @columnName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get columnName;

  /// No description provided for @columnClub.
  ///
  /// In en, this message translates to:
  /// **'Club'**
  String get columnClub;

  /// No description provided for @columnBorn.
  ///
  /// In en, this message translates to:
  /// **'Born'**
  String get columnBorn;

  /// No description provided for @columnTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get columnTime;

  /// No description provided for @columnGap.
  ///
  /// In en, this message translates to:
  /// **'Gap'**
  String get columnGap;

  /// No description provided for @columnTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get columnTotal;

  /// No description provided for @columnCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get columnCategory;

  /// No description provided for @columnDiscipline.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get columnDiscipline;

  /// No description provided for @columnDisciplines.
  ///
  /// In en, this message translates to:
  /// **'Disciplines'**
  String get columnDisciplines;

  /// No description provided for @columnLanes.
  ///
  /// In en, this message translates to:
  /// **'Lanes'**
  String get columnLanes;

  /// No description provided for @columnRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registered'**
  String get columnRegistered;

  /// No description provided for @columnAgeGroup.
  ///
  /// In en, this message translates to:
  /// **'Age group'**
  String get columnAgeGroup;

  /// No description provided for @columnFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get columnFemale;

  /// No description provided for @columnMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get columnMale;

  /// No description provided for @columnDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get columnDate;

  /// No description provided for @columnLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get columnLocation;

  /// No description provided for @scoreboardOpen.
  ///
  /// In en, this message translates to:
  /// **'Scoreboard'**
  String get scoreboardOpen;

  /// No description provided for @scoreboardFollow.
  ///
  /// In en, this message translates to:
  /// **'Latest results'**
  String get scoreboardFollow;

  /// No description provided for @scoreboardAlternate.
  ///
  /// In en, this message translates to:
  /// **'Latest results and next heats'**
  String get scoreboardAlternate;

  /// No description provided for @scoreboardNextHeats.
  ///
  /// In en, this message translates to:
  /// **'Next heats'**
  String get scoreboardNextHeats;

  /// No description provided for @scoreboardLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest: {what}'**
  String scoreboardLatest(String what);

  /// No description provided for @scoreboardThen.
  ///
  /// In en, this message translates to:
  /// **'Then: {what}'**
  String scoreboardThen(String what);

  /// No description provided for @scoreboardHeatCategory.
  ///
  /// In en, this message translates to:
  /// **'heat {heat}, {category}'**
  String scoreboardHeatCategory(int heat, String category);

  /// No description provided for @scoreboardInDiscipline.
  ///
  /// In en, this message translates to:
  /// **'{discipline}, {what}'**
  String scoreboardInDiscipline(String discipline, String what);

  /// No description provided for @scoreboardNoNextHeats.
  ///
  /// In en, this message translates to:
  /// **'Every heat has its times'**
  String get scoreboardNoNextHeats;

  /// No description provided for @scoreboardPage.
  ///
  /// In en, this message translates to:
  /// **'{page} / {count}'**
  String scoreboardPage(int page, int count);

  /// No description provided for @scoreboardClose.
  ///
  /// In en, this message translates to:
  /// **'Close scoreboard'**
  String get scoreboardClose;

  /// No description provided for @registrationHasResult.
  ///
  /// In en, this message translates to:
  /// **'{name} has a time in {discipline} and stays registered.'**
  String registrationHasResult(String name, String discipline);

  /// No description provided for @scoreboardFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get scoreboardFullScreen;

  /// No description provided for @scoreboardExitFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Exit full screen'**
  String get scoreboardExitFullScreen;

  /// No description provided for @disciplineShort.
  ///
  /// In en, this message translates to:
  /// **'{distance} {stroke}'**
  String disciplineShort(int distance, String stroke);

  /// No description provided for @closeWithDevicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Close for everyone?'**
  String get closeWithDevicesTitle;

  /// No description provided for @closeWithDevicesMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 other device is} other{{count} other devices are}} connected to the data on this computer. Closing Tempo ends their connection.'**
  String closeWithDevicesMessage(int count);

  /// No description provided for @closeWithDevicesAction.
  ///
  /// In en, this message translates to:
  /// **'Close Tempo'**
  String get closeWithDevicesAction;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Version, bug reports and how to contribute'**
  String get aboutSubtitle;

  /// No description provided for @aboutVersions.
  ///
  /// In en, this message translates to:
  /// **'Versions'**
  String get aboutVersions;

  /// No description provided for @aboutClient.
  ///
  /// In en, this message translates to:
  /// **'This app'**
  String get aboutClient;

  /// No description provided for @aboutServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get aboutServer;

  /// No description provided for @aboutServerNone.
  ///
  /// In en, this message translates to:
  /// **'Not connected to a server'**
  String get aboutServerNone;

  /// No description provided for @aboutServerUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get aboutServerUnknown;

  /// No description provided for @aboutVersionDiffers.
  ///
  /// In en, this message translates to:
  /// **'The app and the server have different versions. Update the older one if something does not work.'**
  String get aboutVersionDiffers;

  /// No description provided for @aboutBugTitle.
  ///
  /// In en, this message translates to:
  /// **'Something not working?'**
  String get aboutBugTitle;

  /// No description provided for @aboutBugText.
  ///
  /// In en, this message translates to:
  /// **'Tell us what happened and what you expected. Please mention both versions above.'**
  String get aboutBugText;

  /// No description provided for @aboutBugButton.
  ///
  /// In en, this message translates to:
  /// **'Report a bug'**
  String get aboutBugButton;

  /// No description provided for @aboutContributeTitle.
  ///
  /// In en, this message translates to:
  /// **'Contribute'**
  String get aboutContributeTitle;

  /// No description provided for @aboutContributeText.
  ///
  /// In en, this message translates to:
  /// **'Tempo is open source. Fixes, translations and ideas are welcome on GitHub.'**
  String get aboutContributeText;

  /// No description provided for @aboutContributeButton.
  ///
  /// In en, this message translates to:
  /// **'Open repository'**
  String get aboutContributeButton;

  /// No description provided for @aboutLicense.
  ///
  /// In en, this message translates to:
  /// **'Licensed under the GNU Affero General Public License, version 3 only.'**
  String get aboutLicense;

  /// No description provided for @aboutOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open {url}. Copy the address into a browser.'**
  String aboutOpenFailed(String url);

  /// No description provided for @aboutBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get aboutBack;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
