import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L
/// returned by `L.of(context)`.
///
/// Applications need to include `L.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L.localizationsDelegates,
///   supportedLocales: L.supportedLocales,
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
/// be consistent with the languages listed in the L.supportedLocales
/// property.
abstract class L {
  L(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L of(BuildContext context) {
    return Localizations.of<L>(context, L)!;
  }

  static const LocalizationsDelegate<L> delegate = _LDelegate();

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
    Locale('hi'),
    Locale('mr'),
  ];

  /// Ten digit characters used for times, dates and distances in this language. Empty = normal digits 0-9.
  ///
  /// In en, this message translates to:
  /// **''**
  String get localDigits;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Kaam Mitra'**
  String get appName;

  /// No description provided for @appNameSub.
  ///
  /// In en, this message translates to:
  /// **'काम मित्र'**
  String get appNameSub;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @comingSoonSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get comingSoonSub;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @langMarathi.
  ///
  /// In en, this message translates to:
  /// **'मराठी'**
  String get langMarathi;

  /// No description provided for @langHindi.
  ///
  /// In en, this message translates to:
  /// **'हिंदी'**
  String get langHindi;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @chooseLanguageSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get chooseLanguageSub;

  /// No description provided for @chooseOnce.
  ///
  /// In en, this message translates to:
  /// **'Choose once — you can change it later'**
  String get chooseOnce;

  /// No description provided for @chooseOnceSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get chooseOnceSub;

  /// No description provided for @speakLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language. Marathi, Hindi or English.'**
  String get speakLanguage;

  /// No description provided for @homeHello.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get homeHello;

  /// No description provided for @homeHelloSub.
  ///
  /// In en, this message translates to:
  /// **'What do you need today?'**
  String get homeHelloSub;

  /// No description provided for @needWork.
  ///
  /// In en, this message translates to:
  /// **'I need work'**
  String get needWork;

  /// No description provided for @needWorkSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get needWorkSub;

  /// No description provided for @needWorkers.
  ///
  /// In en, this message translates to:
  /// **'I need workers'**
  String get needWorkers;

  /// No description provided for @needWorkersSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get needWorkersSub;

  /// No description provided for @bookVehicle.
  ///
  /// In en, this message translates to:
  /// **'Book vehicle'**
  String get bookVehicle;

  /// No description provided for @bookVehicleSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get bookVehicleSub;

  /// No description provided for @imDriver.
  ///
  /// In en, this message translates to:
  /// **'I\'m a driver'**
  String get imDriver;

  /// No description provided for @imDriverSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get imDriverSub;

  /// No description provided for @speakInstead.
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get speakInstead;

  /// No description provided for @speakInsteadSub.
  ///
  /// In en, this message translates to:
  /// **'Speak instead'**
  String get speakInsteadSub;

  /// No description provided for @callHelp.
  ///
  /// In en, this message translates to:
  /// **'Call help'**
  String get callHelp;

  /// No description provided for @callHelpSub.
  ///
  /// In en, this message translates to:
  /// **'Call for help'**
  String get callHelpSub;

  /// No description provided for @speakHome.
  ///
  /// In en, this message translates to:
  /// **'Hello. If you need work, press the green button. If you need workers, press the orange button. To call for help, press the black button.'**
  String get speakHome;

  /// No description provided for @workTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Which work?'**
  String get workTypeTitle;

  /// No description provided for @workTypeSub.
  ///
  /// In en, this message translates to:
  /// **'Tap a picture'**
  String get workTypeSub;

  /// No description provided for @verifyBanner.
  ///
  /// In en, this message translates to:
  /// **'Want a permanent job? Get verified'**
  String get verifyBanner;

  /// No description provided for @verifyBannerSub.
  ///
  /// In en, this message translates to:
  /// **'To see shop & permanent jobs'**
  String get verifyBannerSub;

  /// No description provided for @workTypeSave.
  ///
  /// In en, this message translates to:
  /// **'Send me alerts'**
  String get workTypeSave;

  /// No description provided for @workTypeSaveSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get workTypeSaveSub;

  /// No description provided for @workTypeChosen.
  ///
  /// In en, this message translates to:
  /// **'{count} chosen'**
  String workTypeChosen(String count);

  /// No description provided for @workTypeSaved.
  ///
  /// In en, this message translates to:
  /// **'Done! We will send you nearby work'**
  String get workTypeSaved;

  /// No description provided for @workTypeSavedSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get workTypeSavedSub;

  /// No description provided for @speakWorkType.
  ///
  /// In en, this message translates to:
  /// **'Which work can you do? Tap all the pictures that fit, then press the green button.'**
  String get speakWorkType;

  /// No description provided for @jobAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'New work!'**
  String get jobAlertTitle;

  /// No description provided for @jobAlertSub.
  ///
  /// In en, this message translates to:
  /// **'New work near you'**
  String get jobAlertSub;

  /// No description provided for @jobWorkSub.
  ///
  /// In en, this message translates to:
  /// **'{count} workers needed'**
  String jobWorkSub(String workEn, String count);

  /// No description provided for @perDay.
  ///
  /// In en, this message translates to:
  /// **'/ day'**
  String get perDay;

  /// No description provided for @perDaySub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get perDaySub;

  /// No description provided for @dayToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dayToday;

  /// No description provided for @dayTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dayTomorrow;

  /// No description provided for @dayAfter.
  ///
  /// In en, this message translates to:
  /// **'Day after'**
  String get dayAfter;

  /// No description provided for @timeMorning.
  ///
  /// In en, this message translates to:
  /// **'{time} in the morning'**
  String timeMorning(String time);

  /// No description provided for @timeAfternoon.
  ///
  /// In en, this message translates to:
  /// **'{time} in the afternoon'**
  String timeAfternoon(String time);

  /// No description provided for @timeEvening.
  ///
  /// In en, this message translates to:
  /// **'{time} in the evening'**
  String timeEvening(String time);

  /// No description provided for @whenAt.
  ///
  /// In en, this message translates to:
  /// **'{day}, {time}'**
  String whenAt(String day, String time);

  /// No description provided for @placeKm.
  ///
  /// In en, this message translates to:
  /// **'{place} · {km} km'**
  String placeKm(String place, String km);

  /// No description provided for @farmerName.
  ///
  /// In en, this message translates to:
  /// **'Farmer: {name}'**
  String farmerName(String name);

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'I will come'**
  String get accept;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @callSub.
  ///
  /// In en, this message translates to:
  /// **'Call farmer'**
  String get callSub;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get decline;

  /// No description provided for @declineSub.
  ///
  /// In en, this message translates to:
  /// **'Not interested'**
  String get declineSub;

  /// No description provided for @acceptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Farmer has been told!'**
  String get acceptedTitle;

  /// No description provided for @acceptedSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get acceptedSub;

  /// No description provided for @checkInLink.
  ///
  /// In en, this message translates to:
  /// **'Check in when you reach the farm →'**
  String get checkInLink;

  /// No description provided for @speakJobAlert.
  ///
  /// In en, this message translates to:
  /// **'New work. {work}. {count} workers needed. {rate} rupees per day. {when}. {place}, {km} kilometres away. To accept, press I will come.'**
  String speakJobAlert(
    String work,
    String count,
    String rate,
    String when,
    String place,
    String km,
  );

  /// No description provided for @postNeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Need workers'**
  String get postNeedTitle;

  /// No description provided for @postNeedSub.
  ///
  /// In en, this message translates to:
  /// **'Ask for workers in 4 taps'**
  String get postNeedSub;

  /// No description provided for @stepWork.
  ///
  /// In en, this message translates to:
  /// **'1. Work'**
  String get stepWork;

  /// No description provided for @stepWorkSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get stepWorkSub;

  /// No description provided for @stepHowMany.
  ///
  /// In en, this message translates to:
  /// **'2. How many?'**
  String get stepHowMany;

  /// No description provided for @stepHowManySub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get stepHowManySub;

  /// No description provided for @stepWhen.
  ///
  /// In en, this message translates to:
  /// **'3. When?'**
  String get stepWhen;

  /// No description provided for @stepWhenSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get stepWhenSub;

  /// No description provided for @stepPay.
  ///
  /// In en, this message translates to:
  /// **'4. Pay per day'**
  String get stepPay;

  /// No description provided for @stepPaySub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get stepPaySub;

  /// No description provided for @fewer.
  ///
  /// In en, this message translates to:
  /// **'Fewer'**
  String get fewer;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @sentTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby workers told'**
  String get sentTitle;

  /// No description provided for @sentSub.
  ///
  /// In en, this message translates to:
  /// **'Tap to see who accepted'**
  String get sentSub;

  /// No description provided for @speakPostNeed.
  ///
  /// In en, this message translates to:
  /// **'Ask for workers. First pick the work. Then how many workers, which day, and pay per day. Then press Send.'**
  String get speakPostNeed;

  /// No description provided for @previewTitle.
  ///
  /// In en, this message translates to:
  /// **'Screen preview'**
  String get previewTitle;

  /// No description provided for @previewSub.
  ///
  /// In en, this message translates to:
  /// **'Demo data · for testing only'**
  String get previewSub;
}

class _LDelegate extends LocalizationsDelegate<L> {
  const _LDelegate();

  @override
  Future<L> load(Locale locale) {
    return SynchronousFuture<L>(lookupL(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'mr'].contains(locale.languageCode);

  @override
  bool shouldReload(_LDelegate old) => false;
}

L lookupL(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return LEn();
    case 'hi':
      return LHi();
    case 'mr':
      return LMr();
  }

  throw FlutterError(
    'L.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
