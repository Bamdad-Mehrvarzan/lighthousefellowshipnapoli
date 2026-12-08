import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';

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
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Lighthouse Fellowship Napoli'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get navEvents;

  /// No description provided for @navGrow.
  ///
  /// In en, this message translates to:
  /// **'Grow'**
  String get navGrow;

  /// No description provided for @navNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get navNotes;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @sundayWorship.
  ///
  /// In en, this message translates to:
  /// **'Sunday Worship'**
  String get sundayWorship;

  /// No description provided for @wednesdayBibleStudy.
  ///
  /// In en, this message translates to:
  /// **'Wednesday Bible Study'**
  String get wednesdayBibleStudy;

  /// No description provided for @upcomingEvents.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Events'**
  String get upcomingEvents;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @todayDevotional.
  ///
  /// In en, this message translates to:
  /// **'Daily Devotional'**
  String get todayDevotional;

  /// No description provided for @readMore.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get readMore;

  /// No description provided for @latestSermons.
  ///
  /// In en, this message translates to:
  /// **'Latest Sermons'**
  String get latestSermons;

  /// No description provided for @latestSermonNotes.
  ///
  /// In en, this message translates to:
  /// **'Sermon Notes'**
  String get latestSermonNotes;

  /// No description provided for @fillNotesDuringService.
  ///
  /// In en, this message translates to:
  /// **'Fill in the blanks and take notes during service'**
  String get fillNotesDuringService;

  /// No description provided for @eventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get eventsTitle;

  /// No description provided for @eventsHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Together in Faith'**
  String get eventsHeroTitle;

  /// No description provided for @eventsHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join our church gatherings and community events'**
  String get eventsHeroSubtitle;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get filterServices;

  /// No description provided for @filterStudies.
  ///
  /// In en, this message translates to:
  /// **'Studies'**
  String get filterStudies;

  /// No description provided for @filterCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get filterCommunity;

  /// No description provided for @scopeUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get scopeUpcoming;

  /// No description provided for @scopePast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get scopePast;

  /// No description provided for @scopeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get scopeAll;

  /// No description provided for @eventLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get eventLocation;

  /// No description provided for @getDirections.
  ///
  /// In en, this message translates to:
  /// **'Get Directions'**
  String get getDirections;

  /// No description provided for @noEventsTitle.
  ///
  /// In en, this message translates to:
  /// **'No events scheduled'**
  String get noEventsTitle;

  /// No description provided for @noEventsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check back soon for upcoming services and gatherings.'**
  String get noEventsSubtitle;

  /// No description provided for @growTitle.
  ///
  /// In en, this message translates to:
  /// **'Grow & Resources'**
  String get growTitle;

  /// No description provided for @growHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Grow in Christ'**
  String get growHeroTitle;

  /// No description provided for @growHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Read. Pray. Be encouraged.'**
  String get growHeroSubtitle;

  /// No description provided for @verseOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'Verse of the Day'**
  String get verseOfTheDay;

  /// No description provided for @prayerPrompt.
  ///
  /// In en, this message translates to:
  /// **'Prayer Prompt'**
  String get prayerPrompt;

  /// No description provided for @prayerRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer Request'**
  String get prayerRequestTitle;

  /// No description provided for @prayerRequestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send us your prayer request'**
  String get prayerRequestSubtitle;

  /// No description provided for @prayerNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your Name (Optional)'**
  String get prayerNameLabel;

  /// No description provided for @prayerEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email (Optional)'**
  String get prayerEmailLabel;

  /// No description provided for @prayerMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'How can we pray for you?'**
  String get prayerMessageLabel;

  /// No description provided for @prayerMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Share your prayer need...'**
  String get prayerMessageHint;

  /// No description provided for @prayerConfidentialLabel.
  ///
  /// In en, this message translates to:
  /// **'Keep confidential (Pastoral team only)'**
  String get prayerConfidentialLabel;

  /// No description provided for @prayerSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send Prayer Request'**
  String get prayerSubmit;

  /// No description provided for @prayerSubmittedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your prayer request has been received. Our church family is praying with you.'**
  String get prayerSubmittedSuccess;

  /// No description provided for @prayerValidationTooShort.
  ///
  /// In en, this message translates to:
  /// **'Please enter at least 5 characters.'**
  String get prayerValidationTooShort;

  /// No description provided for @sermonsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sermons'**
  String get sermonsTitle;

  /// No description provided for @searchSermonsHint.
  ///
  /// In en, this message translates to:
  /// **'Search sermons, speakers, or scripture...'**
  String get searchSermonsHint;

  /// No description provided for @watchVideo.
  ///
  /// In en, this message translates to:
  /// **'Watch Video'**
  String get watchVideo;

  /// No description provided for @listenAudio.
  ///
  /// In en, this message translates to:
  /// **'Listen to Audio'**
  String get listenAudio;

  /// No description provided for @openSermonNotes.
  ///
  /// In en, this message translates to:
  /// **'Open Sermon Notes'**
  String get openSermonNotes;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @sermonNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Sermon Notes'**
  String get sermonNotesTitle;

  /// No description provided for @fillInBlanksHeader.
  ///
  /// In en, this message translates to:
  /// **'Fill-in-the-Blank Sermon Points'**
  String get fillInBlanksHeader;

  /// No description provided for @myNotesHeader.
  ///
  /// In en, this message translates to:
  /// **'My Notes'**
  String get myNotesHeader;

  /// No description provided for @myNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Write your reflections, key takeaways, or questions here...'**
  String get myNotesHint;

  /// No description provided for @saveNotes.
  ///
  /// In en, this message translates to:
  /// **'Save Notes'**
  String get saveNotes;

  /// No description provided for @notesSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Notes saved on this device.'**
  String get notesSavedMessage;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'Share / Export (PDF)'**
  String get exportPdf;

  /// No description provided for @revealAnswers.
  ///
  /// In en, this message translates to:
  /// **'Reveal Answers'**
  String get revealAnswers;

  /// No description provided for @hideAnswers.
  ///
  /// In en, this message translates to:
  /// **'Hide Answers'**
  String get hideAnswers;

  /// No description provided for @clearBlanks.
  ///
  /// In en, this message translates to:
  /// **'Reset Blanks'**
  String get clearBlanks;

  /// No description provided for @selectNotePrompt.
  ///
  /// In en, this message translates to:
  /// **'Select a sermon note from the list to begin.'**
  String get selectNotePrompt;

  /// No description provided for @noNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'No sermon notes available'**
  String get noNotesTitle;

  /// No description provided for @noNotesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sermon note templates will appear here ahead of services.'**
  String get noNotesSubtitle;

  /// No description provided for @moreTitle.
  ///
  /// In en, this message translates to:
  /// **'More & Settings'**
  String get moreTitle;

  /// No description provided for @languageSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Language / Lingua / Langue / Idioma'**
  String get languageSectionTitle;

  /// No description provided for @aboutOurChurch.
  ///
  /// In en, this message translates to:
  /// **'About Our Church'**
  String get aboutOurChurch;

  /// No description provided for @coreBeliefs.
  ///
  /// In en, this message translates to:
  /// **'Core Beliefs'**
  String get coreBeliefs;

  /// No description provided for @coreBeliefsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'16 Fundamental Truths'**
  String get coreBeliefsSubtitle;

  /// No description provided for @locationAndMap.
  ///
  /// In en, this message translates to:
  /// **'Location & Map'**
  String get locationAndMap;

  /// No description provided for @eslCourseInfo.
  ///
  /// In en, this message translates to:
  /// **'ESL Course Information'**
  String get eslCourseInfo;

  /// No description provided for @supportTheMission.
  ///
  /// In en, this message translates to:
  /// **'Support the Mission / Giving'**
  String get supportTheMission;

  /// No description provided for @pushNotifications.
  ///
  /// In en, this message translates to:
  /// **'Push Notifications'**
  String get pushNotifications;

  /// No description provided for @pushNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Announcements & service updates'**
  String get pushNotificationsSubtitle;

  /// No description provided for @pushNotificationsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Push notifications will activate once configured.'**
  String get pushNotificationsUnavailable;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// No description provided for @openWebsite.
  ///
  /// In en, this message translates to:
  /// **'Visit Website'**
  String get openWebsite;

  /// No description provided for @callChurch.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callChurch;

  /// No description provided for @emailChurch.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailChurch;

  /// No description provided for @whatsappChurch.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsappChurch;

  /// No description provided for @ourMission.
  ///
  /// In en, this message translates to:
  /// **'Our Mission'**
  String get ourMission;

  /// No description provided for @ourPastors.
  ///
  /// In en, this message translates to:
  /// **'Our Pastors'**
  String get ourPastors;

  /// No description provided for @directionsNote.
  ///
  /// In en, this message translates to:
  /// **'How to Reach Us'**
  String get directionsNote;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @errorGenericTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGenericTitle;

  /// No description provided for @errorOfflineHint.
  ///
  /// In en, this message translates to:
  /// **'Showing saved content. Connect to the internet to refresh.'**
  String get errorOfflineHint;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;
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
      <String>['en', 'es', 'fr', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
