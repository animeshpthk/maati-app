import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi')
  ];

  /// No description provided for @approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approved;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// No description provided for @takeAction.
  ///
  /// In en, this message translates to:
  /// **'Take Action'**
  String get takeAction;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @verifier.
  ///
  /// In en, this message translates to:
  /// **'Verifier'**
  String get verifier;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @currentStatus.
  ///
  /// In en, this message translates to:
  /// **'Current Status'**
  String get currentStatus;

  /// No description provided for @statusHistory.
  ///
  /// In en, this message translates to:
  /// **'Status History'**
  String get statusHistory;

  /// No description provided for @feedbackDetails.
  ///
  /// In en, this message translates to:
  /// **'Feedback Details'**
  String get feedbackDetails;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @pleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait a moment'**
  String get pleaseWait;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not Available'**
  String get notAvailable;

  /// No description provided for @viewFeedbacks.
  ///
  /// In en, this message translates to:
  /// **'View Feedbacks'**
  String get viewFeedbacks;

  /// No description provided for @maxSize.
  ///
  /// In en, this message translates to:
  /// **'Max Size'**
  String get maxSize;

  /// No description provided for @perFile.
  ///
  /// In en, this message translates to:
  /// **'per file'**
  String get perFile;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @feedbackType.
  ///
  /// In en, this message translates to:
  /// **'Feedback Type'**
  String get feedbackType;

  /// No description provided for @plot.
  ///
  /// In en, this message translates to:
  /// **'Plot'**
  String get plot;

  /// No description provided for @family.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get family;

  /// No description provided for @village.
  ///
  /// In en, this message translates to:
  /// **'Village'**
  String get village;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get other;

  /// No description provided for @feedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedback;

  /// No description provided for @complaint.
  ///
  /// In en, this message translates to:
  /// **'Complaint'**
  String get complaint;

  /// No description provided for @feedbackOrComplete.
  ///
  /// In en, this message translates to:
  /// **'Feedback or Complaint'**
  String get feedbackOrComplete;

  /// No description provided for @viewDocs.
  ///
  /// In en, this message translates to:
  /// **'View Docs'**
  String get viewDocs;

  /// No description provided for @selectRole.
  ///
  /// In en, this message translates to:
  /// **'Select Role'**
  String get selectRole;

  /// No description provided for @id.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get id;

  /// No description provided for @officerID.
  ///
  /// In en, this message translates to:
  /// **'Officer ID'**
  String get officerID;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @giveFeedback.
  ///
  /// In en, this message translates to:
  /// **'Give Feedback'**
  String get giveFeedback;

  /// No description provided for @officialLogin.
  ///
  /// In en, this message translates to:
  /// **'Official Login'**
  String get officialLogin;

  /// No description provided for @heldByYou.
  ///
  /// In en, this message translates to:
  /// **'Held by you'**
  String get heldByYou;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'days ago'**
  String get daysAgo;

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'hours ago'**
  String get hoursAgo;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @meetings.
  ///
  /// In en, this message translates to:
  /// **'Meetings'**
  String get meetings;

  /// No description provided for @houses.
  ///
  /// In en, this message translates to:
  /// **'Houses'**
  String get houses;

  /// No description provided for @houseMaterials.
  ///
  /// In en, this message translates to:
  /// **'House Materials'**
  String get houseMaterials;

  /// No description provided for @communityFacilities.
  ///
  /// In en, this message translates to:
  /// **'Community Facilities'**
  String get communityFacilities;

  /// No description provided for @communityFacilityMaterials.
  ///
  /// In en, this message translates to:
  /// **'Community Facility Materials'**
  String get communityFacilityMaterials;

  /// No description provided for @facilities.
  ///
  /// In en, this message translates to:
  /// **'Facilities'**
  String get facilities;

  /// No description provided for @verifyFacilities.
  ///
  /// In en, this message translates to:
  /// **'Verify Facilities'**
  String get verifyFacilities;

  /// No description provided for @newFacilityVerification.
  ///
  /// In en, this message translates to:
  /// **'New Facility Verification'**
  String get newFacilityVerification;

  /// No description provided for @families.
  ///
  /// In en, this message translates to:
  /// **'Families'**
  String get families;

  /// No description provided for @userName.
  ///
  /// In en, this message translates to:
  /// **'User Name'**
  String get userName;

  /// No description provided for @userId.
  ///
  /// In en, this message translates to:
  /// **'User Id'**
  String get userId;

  /// No description provided for @userRank.
  ///
  /// In en, this message translates to:
  /// **'User Rank'**
  String get userRank;

  /// No description provided for @forestGuard.
  ///
  /// In en, this message translates to:
  /// **'Forest Guard'**
  String get forestGuard;

  /// No description provided for @rangeAssistant.
  ///
  /// In en, this message translates to:
  /// **'Range Assistant'**
  String get rangeAssistant;

  /// No description provided for @rangeOfficer.
  ///
  /// In en, this message translates to:
  /// **'Range Officer'**
  String get rangeOfficer;

  /// No description provided for @assistantDirector.
  ///
  /// In en, this message translates to:
  /// **'Assistant Director'**
  String get assistantDirector;

  /// No description provided for @mobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get mobile;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @villages.
  ///
  /// In en, this message translates to:
  /// **'Villages'**
  String get villages;

  /// No description provided for @sessionExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'Session expires in'**
  String get sessionExpiresIn;

  /// No description provided for @reAuthenticateEmployee.
  ///
  /// In en, this message translates to:
  /// **'Re-Authenticate Employee'**
  String get reAuthenticateEmployee;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @logoutCnf.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutCnf;

  /// No description provided for @changeTheme.
  ///
  /// In en, this message translates to:
  /// **'Change Theme'**
  String get changeTheme;

  /// No description provided for @switchToHindi.
  ///
  /// In en, this message translates to:
  /// **'हिंदी में बदलें'**
  String get switchToHindi;

  /// No description provided for @heldBy.
  ///
  /// In en, this message translates to:
  /// **'held by'**
  String get heldBy;

  /// No description provided for @venue.
  ///
  /// In en, this message translates to:
  /// **'venue'**
  String get venue;

  /// No description provided for @attendees.
  ///
  /// In en, this message translates to:
  /// **'attendees'**
  String get attendees;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'photos'**
  String get photos;

  /// No description provided for @documents.
  ///
  /// In en, this message translates to:
  /// **'documents'**
  String get documents;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'delete'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'cancel'**
  String get cancel;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'notes'**
  String get notes;

  /// No description provided for @by.
  ///
  /// In en, this message translates to:
  /// **'द्वारा'**
  String get by;

  /// No description provided for @addPhotos.
  ///
  /// In en, this message translates to:
  /// **'add photos'**
  String get addPhotos;

  /// No description provided for @addDocs.
  ///
  /// In en, this message translates to:
  /// **'add docs'**
  String get addDocs;

  /// No description provided for @selectDateAndTime.
  ///
  /// In en, this message translates to:
  /// **'select date and time'**
  String get selectDateAndTime;

  /// No description provided for @enterVenue.
  ///
  /// In en, this message translates to:
  /// **'enter venue'**
  String get enterVenue;

  /// No description provided for @enterNote.
  ///
  /// In en, this message translates to:
  /// **'enter note'**
  String get enterNote;

  /// No description provided for @addAttendee.
  ///
  /// In en, this message translates to:
  /// **'add attendee'**
  String get addAttendee;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'submit'**
  String get submit;

  /// No description provided for @searchFeedbacks.
  ///
  /// In en, this message translates to:
  /// **'Search Feedbacks'**
  String get searchFeedbacks;

  /// No description provided for @searchMeetings.
  ///
  /// In en, this message translates to:
  /// **'search meetings'**
  String get searchMeetings;

  /// No description provided for @searchHouses.
  ///
  /// In en, this message translates to:
  /// **'search houses'**
  String get searchHouses;

  /// No description provided for @searchCommunityFacilities.
  ///
  /// In en, this message translates to:
  /// **'search community facilities'**
  String get searchCommunityFacilities;

  /// No description provided for @searchMaterialVerifications.
  ///
  /// In en, this message translates to:
  /// **'Search Material Verifications'**
  String get searchMaterialVerifications;

  /// No description provided for @searchFacilities.
  ///
  /// In en, this message translates to:
  /// **'search facilities'**
  String get searchFacilities;

  /// No description provided for @searchFamilies.
  ///
  /// In en, this message translates to:
  /// **'search families'**
  String get searchFamilies;

  /// No description provided for @materials.
  ///
  /// In en, this message translates to:
  /// **'materials'**
  String get materials;

  /// No description provided for @familyId.
  ///
  /// In en, this message translates to:
  /// **'familyId'**
  String get familyId;

  /// No description provided for @mukhiyaName.
  ///
  /// In en, this message translates to:
  /// **'mukhiya name'**
  String get mukhiyaName;

  /// No description provided for @mukhiyaAge.
  ///
  /// In en, this message translates to:
  /// **'mukhiya age'**
  String get mukhiyaAge;

  /// No description provided for @mukhiyaHealth.
  ///
  /// In en, this message translates to:
  /// **'mukhiya health'**
  String get mukhiyaHealth;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// No description provided for @stages.
  ///
  /// In en, this message translates to:
  /// **'Stages'**
  String get stages;

  /// No description provided for @familyUpdates.
  ///
  /// In en, this message translates to:
  /// **'Family Updates'**
  String get familyUpdates;

  /// No description provided for @showMore.
  ///
  /// In en, this message translates to:
  /// **'show more'**
  String get showMore;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'show less'**
  String get showLess;

  /// No description provided for @created.
  ///
  /// In en, this message translates to:
  /// **'created'**
  String get created;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'verified'**
  String get verified;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'filter'**
  String get filter;

  /// No description provided for @newPlot.
  ///
  /// In en, this message translates to:
  /// **'new plot'**
  String get newPlot;

  /// No description provided for @searchPlot.
  ///
  /// In en, this message translates to:
  /// **'search plot'**
  String get searchPlot;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'type'**
  String get type;

  /// No description provided for @villageId.
  ///
  /// In en, this message translates to:
  /// **'villageId'**
  String get villageId;

  /// No description provided for @newVerification.
  ///
  /// In en, this message translates to:
  /// **'New verification'**
  String get newVerification;

  /// No description provided for @newMaterialVerification.
  ///
  /// In en, this message translates to:
  /// **'New Material Verification'**
  String get newMaterialVerification;

  /// No description provided for @comments.
  ///
  /// In en, this message translates to:
  /// **'comments'**
  String get comments;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'quantity'**
  String get quantity;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'unit'**
  String get unit;

  /// No description provided for @noOfHouses.
  ///
  /// In en, this message translates to:
  /// **'no. of houses'**
  String get noOfHouses;

  /// No description provided for @homes.
  ///
  /// In en, this message translates to:
  /// **'homes'**
  String get homes;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'invalid credentials'**
  String get invalidCredentials;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'hi': return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
