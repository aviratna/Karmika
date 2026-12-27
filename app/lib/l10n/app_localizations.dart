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
  /// **'Complaint'**
  String get speakInstead;

  /// No description provided for @speakInsteadSub.
  ///
  /// In en, this message translates to:
  /// **'Speak or write'**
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
  /// **'Save my work types'**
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
  /// **'Saved. Open \"I need work\" to see work near you.'**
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
  /// **'{c, plural, =1{{count} worker needed} other{{count} workers needed}}'**
  String jobWorkSub(String workEn, String count, int c);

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
  /// **'Saved. The farmer will see it in the app.'**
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
  /// **'New work. {work}. {c, plural, =1{{count} worker needed} other{{count} workers needed}}. {rate} rupees per day. {when}. {place}, {km} kilometres away. To accept, press I will come.'**
  String speakJobAlert(
    String work,
    String count,
    String rate,
    String when,
    String place,
    String km,
    int c,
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
  /// **'Saved. Nearby workers will see it in the app.'**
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

  /// No description provided for @cancelWork.
  ///
  /// In en, this message translates to:
  /// **'Cancel work'**
  String get cancelWork;

  /// No description provided for @cancelWorkSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get cancelWorkSub;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @goBackSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get goBackSub;

  /// No description provided for @callHelpCentre.
  ///
  /// In en, this message translates to:
  /// **'Call help centre'**
  String get callHelpCentre;

  /// No description provided for @recordOptional.
  ///
  /// In en, this message translates to:
  /// **'Speak (optional)'**
  String get recordOptional;

  /// No description provided for @recordedAgain.
  ///
  /// In en, this message translates to:
  /// **'Voice recorded ✓ (again)'**
  String get recordedAgain;

  /// No description provided for @recordingNow.
  ///
  /// In en, this message translates to:
  /// **'Recording… tap to stop'**
  String get recordingNow;

  /// No description provided for @kmShort.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String kmShort(String km);

  /// No description provided for @jobsDone.
  ///
  /// In en, this message translates to:
  /// **'{n} jobs'**
  String jobsDone(String n);

  /// No description provided for @workerN.
  ///
  /// In en, this message translates to:
  /// **'Worker {n}'**
  String workerN(String n);

  /// No description provided for @callAria.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callAria;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get myProfile;

  /// No description provided for @responsesTitle.
  ///
  /// In en, this message translates to:
  /// **'Who is coming?'**
  String get responsesTitle;

  /// No description provided for @confirmedOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {need} confirmed'**
  String confirmedOf(String done, String need);

  /// No description provided for @bidEndsIn.
  ///
  /// In en, this message translates to:
  /// **'Bids close in'**
  String get bidEndsIn;

  /// No description provided for @durationHM.
  ///
  /// In en, this message translates to:
  /// **'{h} h {m} min'**
  String durationHM(String h, String m);

  /// No description provided for @tabAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted ({n})'**
  String tabAccepted(String n);

  /// No description provided for @tabBids.
  ///
  /// In en, this message translates to:
  /// **'Bids ({n})'**
  String tabBids(String n);

  /// No description provided for @asked.
  ///
  /// In en, this message translates to:
  /// **'asked'**
  String get asked;

  /// No description provided for @noBids.
  ///
  /// In en, this message translates to:
  /// **'No bids waiting'**
  String get noBids;

  /// No description provided for @noOneYet.
  ///
  /// In en, this message translates to:
  /// **'No one has accepted yet. Nearby workers see your work in the app.'**
  String get noOneYet;

  /// No description provided for @newAccept.
  ///
  /// In en, this message translates to:
  /// **'{name} accepted the work'**
  String newAccept(String name);

  /// No description provided for @newAcceptSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get newAcceptSub;

  /// No description provided for @bidAccepted.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s bid accepted'**
  String bidAccepted(String name);

  /// No description provided for @acceptBid.
  ///
  /// In en, this message translates to:
  /// **'Accept bid'**
  String get acceptBid;

  /// No description provided for @rejectBid.
  ///
  /// In en, this message translates to:
  /// **'Reject bid'**
  String get rejectBid;

  /// No description provided for @startWork.
  ///
  /// In en, this message translates to:
  /// **'Start work'**
  String get startWork;

  /// No description provided for @startWorkSub.
  ///
  /// In en, this message translates to:
  /// **'Show code'**
  String get startWorkSub;

  /// No description provided for @changeRate.
  ///
  /// In en, this message translates to:
  /// **'Change price / time'**
  String get changeRate;

  /// No description provided for @changeRateSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get changeRateSub;

  /// No description provided for @speakResponses.
  ///
  /// In en, this message translates to:
  /// **'{done} of {need} workers have accepted. When workers reach the farm, press Start work and tell them the code.'**
  String speakResponses(String done, String need);

  /// No description provided for @cancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel work'**
  String get cancelTitle;

  /// No description provided for @cancelSub.
  ///
  /// In en, this message translates to:
  /// **'Cancel or reject this work'**
  String get cancelSub;

  /// No description provided for @pickReason.
  ///
  /// In en, this message translates to:
  /// **'Pick a reason'**
  String get pickReason;

  /// No description provided for @pickReasonSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get pickReasonSub;

  /// No description provided for @rwHome.
  ///
  /// In en, this message translates to:
  /// **'Personal / family work'**
  String get rwHome;

  /// No description provided for @rwHomeSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get rwHomeSub;

  /// No description provided for @rwIll.
  ///
  /// In en, this message translates to:
  /// **'Not feeling well'**
  String get rwIll;

  /// No description provided for @rwIllSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get rwIllSub;

  /// No description provided for @rwOther.
  ///
  /// In en, this message translates to:
  /// **'Got other work'**
  String get rwOther;

  /// No description provided for @rwOtherSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get rwOtherSub;

  /// No description provided for @rwTransport.
  ///
  /// In en, this message translates to:
  /// **'No transport'**
  String get rwTransport;

  /// No description provided for @rwTransportSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get rwTransportSub;

  /// No description provided for @rfPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan changed'**
  String get rfPlan;

  /// No description provided for @rfPlanSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get rfPlanSub;

  /// No description provided for @rfRain.
  ///
  /// In en, this message translates to:
  /// **'Rain / weather'**
  String get rfRain;

  /// No description provided for @rfRainSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get rfRainSub;

  /// No description provided for @rfHave.
  ///
  /// In en, this message translates to:
  /// **'Already have workers'**
  String get rfHave;

  /// No description provided for @rfHaveSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get rfHaveSub;

  /// No description provided for @rfCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop not ready'**
  String get rfCrop;

  /// No description provided for @rfCropSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get rfCropSub;

  /// No description provided for @ruleWorkerFree.
  ///
  /// In en, this message translates to:
  /// **'No penalty if you cancel {h}+ hours before work starts.'**
  String ruleWorkerFree(String h);

  /// No description provided for @ruleWorkerFreeSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String ruleWorkerFreeSub(String h);

  /// No description provided for @ruleWorkerLate.
  ///
  /// In en, this message translates to:
  /// **'Work starts in less than {h} hours: cancelling now gives {n} strike.'**
  String ruleWorkerLate(String h, String n);

  /// No description provided for @ruleWorkerLateSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String ruleWorkerLateSub(String h, String n);

  /// No description provided for @ruleFarmer.
  ///
  /// In en, this message translates to:
  /// **'If you cancel, the workers who accepted will see it in the app.'**
  String get ruleFarmer;

  /// No description provided for @ruleFarmerSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get ruleFarmerSub;

  /// No description provided for @cancelBtn.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelBtn;

  /// No description provided for @cancelledToldFarmer.
  ///
  /// In en, this message translates to:
  /// **'Cancelled. The farmer sees it on Who is coming.'**
  String get cancelledToldFarmer;

  /// No description provided for @cancelledToldWorkers.
  ///
  /// In en, this message translates to:
  /// **'Cancelled. The workers will see it in the app.'**
  String get cancelledToldWorkers;

  /// No description provided for @cancelledSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get cancelledSub;

  /// No description provided for @strikeAdded.
  ///
  /// In en, this message translates to:
  /// **'{n} strike added'**
  String strikeAdded(String n);

  /// No description provided for @rateLine.
  ///
  /// In en, this message translates to:
  /// **'{rate}/day · {place}'**
  String rateLine(String place, String rate);

  /// No description provided for @speakCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel work. Pick a reason, then press the red Cancel button. The other side will see it in the app.'**
  String get speakCancel;

  /// No description provided for @noShowWarnTitle.
  ///
  /// In en, this message translates to:
  /// **'Warning!'**
  String get noShowWarnTitle;

  /// No description provided for @noShowWarnSub.
  ///
  /// In en, this message translates to:
  /// **'You missed work'**
  String get noShowWarnSub;

  /// No description provided for @noShowBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Account blocked for {days} days'**
  String noShowBlockedTitle(String days);

  /// No description provided for @noShowBlockedSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String noShowBlockedSub(String days);

  /// No description provided for @noShowWarnBody.
  ///
  /// In en, this message translates to:
  /// **'You did not come to {n} jobs without telling. At {max} strikes the app is blocked for {days} days.'**
  String noShowWarnBody(String days, String max, String n);

  /// No description provided for @noShowWarnBodySub.
  ///
  /// In en, this message translates to:
  /// **''**
  String noShowWarnBodySub(String days, String max, String n);

  /// No description provided for @noShowBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'You missed {n} jobs without telling. The app opens again on {date}.'**
  String noShowBlockedBody(String date, String n);

  /// No description provided for @noShowBlockedBodySub.
  ///
  /// In en, this message translates to:
  /// **''**
  String noShowBlockedBodySub(String date, String n);

  /// No description provided for @strikesLine.
  ///
  /// In en, this message translates to:
  /// **'{n} / {max} strikes'**
  String strikesLine(String max, String n);

  /// No description provided for @rules.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get rules;

  /// No description provided for @rulesSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get rulesSub;

  /// No description provided for @rule1.
  ///
  /// In en, this message translates to:
  /// **'Cancel {h}+ hours before: no strike.'**
  String rule1(String h);

  /// No description provided for @rule1Sub.
  ///
  /// In en, this message translates to:
  /// **''**
  String rule1Sub(String h);

  /// No description provided for @rule2.
  ///
  /// In en, this message translates to:
  /// **'No-show without telling = 1 strike. {max} strikes = {days}-day block.'**
  String rule2(String days, String max);

  /// No description provided for @rule2Sub.
  ///
  /// In en, this message translates to:
  /// **''**
  String rule2Sub(String days, String max);

  /// No description provided for @rule3.
  ///
  /// In en, this message translates to:
  /// **'{d} days of showing up clears one strike.'**
  String rule3(String d);

  /// No description provided for @rule3Sub.
  ///
  /// In en, this message translates to:
  /// **''**
  String rule3Sub(String d);

  /// No description provided for @understand.
  ///
  /// In en, this message translates to:
  /// **'I understand'**
  String get understand;

  /// No description provided for @understandSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get understandSub;

  /// No description provided for @mistakeCall.
  ///
  /// In en, this message translates to:
  /// **'Mistake? Call help'**
  String get mistakeCall;

  /// No description provided for @speakNoShowWarn.
  ///
  /// In en, this message translates to:
  /// **'Warning. You did not come to {n} jobs without telling. If you cannot come, cancel {h} hours before. Then there is no strike.'**
  String speakNoShowWarn(String h, String n);

  /// No description provided for @speakNoShowBlocked.
  ///
  /// In en, this message translates to:
  /// **'Your account is blocked. The app opens again on {date}. If this is a mistake, call help.'**
  String speakNoShowBlocked(String date);

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'How was the work?'**
  String get reviewTitle;

  /// No description provided for @reviewSub.
  ///
  /// In en, this message translates to:
  /// **'Rate after work · 10 seconds'**
  String get reviewSub;

  /// No description provided for @rateWho.
  ///
  /// In en, this message translates to:
  /// **'Rate {name}'**
  String rateWho(String name);

  /// No description provided for @faceGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get faceGood;

  /// No description provided for @faceOk.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get faceOk;

  /// No description provided for @faceBad.
  ///
  /// In en, this message translates to:
  /// **'Bad'**
  String get faceBad;

  /// No description provided for @whatGood.
  ///
  /// In en, this message translates to:
  /// **'What was good?'**
  String get whatGood;

  /// No description provided for @whatBad.
  ///
  /// In en, this message translates to:
  /// **'What went wrong?'**
  String get whatBad;

  /// No description provided for @tapAllSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get tapAllSub;

  /// No description provided for @pickFace.
  ///
  /// In en, this message translates to:
  /// **'Pick one face above'**
  String get pickFace;

  /// No description provided for @tagFwGood1.
  ///
  /// In en, this message translates to:
  /// **'Came on time'**
  String get tagFwGood1;

  /// No description provided for @tagFwGood2.
  ///
  /// In en, this message translates to:
  /// **'Good work'**
  String get tagFwGood2;

  /// No description provided for @tagFwGood3.
  ///
  /// In en, this message translates to:
  /// **'Hardworking'**
  String get tagFwGood3;

  /// No description provided for @tagFwGood4.
  ///
  /// In en, this message translates to:
  /// **'Will hire again'**
  String get tagFwGood4;

  /// No description provided for @tagFwBad1.
  ///
  /// In en, this message translates to:
  /// **'Came late'**
  String get tagFwBad1;

  /// No description provided for @tagFwBad2.
  ///
  /// In en, this message translates to:
  /// **'Work left half done'**
  String get tagFwBad2;

  /// No description provided for @tagFwBad3.
  ///
  /// In en, this message translates to:
  /// **'Left early'**
  String get tagFwBad3;

  /// No description provided for @tagFwBad4.
  ///
  /// In en, this message translates to:
  /// **'Bad behaviour'**
  String get tagFwBad4;

  /// No description provided for @tagWfGood1.
  ///
  /// In en, this message translates to:
  /// **'Paid on time'**
  String get tagWfGood1;

  /// No description provided for @tagWfGood2.
  ///
  /// In en, this message translates to:
  /// **'Good behaviour'**
  String get tagWfGood2;

  /// No description provided for @tagWfGood3.
  ///
  /// In en, this message translates to:
  /// **'Water / shade given'**
  String get tagWfGood3;

  /// No description provided for @tagWfGood4.
  ///
  /// In en, this message translates to:
  /// **'Same work as promised'**
  String get tagWfGood4;

  /// No description provided for @tagWfBad1.
  ///
  /// In en, this message translates to:
  /// **'Paid late'**
  String get tagWfBad1;

  /// No description provided for @tagWfBad2.
  ///
  /// In en, this message translates to:
  /// **'Paid less'**
  String get tagWfBad2;

  /// No description provided for @tagWfBad3.
  ///
  /// In en, this message translates to:
  /// **'Made to do extra work'**
  String get tagWfBad3;

  /// No description provided for @tagWfBad4.
  ///
  /// In en, this message translates to:
  /// **'Bad behaviour'**
  String get tagWfBad4;

  /// No description provided for @bigProblem.
  ///
  /// In en, this message translates to:
  /// **'Big problem? File a complaint →'**
  String get bigProblem;

  /// No description provided for @thanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you!'**
  String get thanks;

  /// No description provided for @thanksSub.
  ///
  /// In en, this message translates to:
  /// **'Shown after both sides rate'**
  String get thanksSub;

  /// No description provided for @ratingHiddenNote.
  ///
  /// In en, this message translates to:
  /// **'Ratings show only after both sides rate — no one can take revenge.'**
  String get ratingHiddenNote;

  /// No description provided for @ratingHiddenNoteSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get ratingHiddenNoteSub;

  /// No description provided for @appHelpLink.
  ///
  /// In en, this message translates to:
  /// **'App suggestion / help'**
  String get appHelpLink;

  /// No description provided for @speakReview.
  ///
  /// In en, this message translates to:
  /// **'How was the work? Press one face: good, okay or bad. Then tap what fits and press Send.'**
  String get speakReview;

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help and complaints'**
  String get helpTitle;

  /// No description provided for @helpSub.
  ///
  /// In en, this message translates to:
  /// **'Help, complaint or idea'**
  String get helpSub;

  /// No description provided for @danger.
  ///
  /// In en, this message translates to:
  /// **'In danger? Call {num} now'**
  String danger(String num);

  /// No description provided for @dangerSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String dangerSub(String num);

  /// No description provided for @whatHappened.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get whatHappened;

  /// No description provided for @whatHappenedSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get whatHappenedSub;

  /// No description provided for @cPay.
  ///
  /// In en, this message translates to:
  /// **'Not paid'**
  String get cPay;

  /// No description provided for @cPaySub.
  ///
  /// In en, this message translates to:
  /// **'Not paid / paid less'**
  String get cPaySub;

  /// No description provided for @cBehave.
  ///
  /// In en, this message translates to:
  /// **'Misbehaviour'**
  String get cBehave;

  /// No description provided for @cBehaveSub.
  ///
  /// In en, this message translates to:
  /// **'Misbehaviour / unsafe'**
  String get cBehaveSub;

  /// No description provided for @cApp.
  ///
  /// In en, this message translates to:
  /// **'App problem'**
  String get cApp;

  /// No description provided for @cAppSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get cAppSub;

  /// No description provided for @cIdea.
  ///
  /// In en, this message translates to:
  /// **'New idea'**
  String get cIdea;

  /// No description provided for @cIdeaSub.
  ///
  /// In en, this message translates to:
  /// **'Idea to improve'**
  String get cIdeaSub;

  /// No description provided for @speakWords.
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get speakWords;

  /// No description provided for @speakWordsSub.
  ///
  /// In en, this message translates to:
  /// **'Tell us in your own words'**
  String get speakWordsSub;

  /// No description provided for @recordedTick.
  ///
  /// In en, this message translates to:
  /// **'Voice recorded ✓'**
  String get recordedTick;

  /// No description provided for @recordedTickSub.
  ///
  /// In en, this message translates to:
  /// **'Tap to record again'**
  String get recordedTickSub;

  /// No description provided for @myComplaints.
  ///
  /// In en, this message translates to:
  /// **'My complaints'**
  String get myComplaints;

  /// No description provided for @myComplaintsSub.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get myComplaintsSub;

  /// No description provided for @statusNew.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get statusNew;

  /// No description provided for @statusOpen.
  ///
  /// In en, this message translates to:
  /// **'Being checked'**
  String get statusOpen;

  /// No description provided for @statusDone.
  ///
  /// In en, this message translates to:
  /// **'Solved'**
  String get statusDone;

  /// No description provided for @complaintReceived.
  ///
  /// In en, this message translates to:
  /// **'Received · we will call you within {h} hours'**
  String complaintReceived(String h);

  /// No description provided for @complaintReceivedSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String complaintReceivedSub(String h);

  /// No description provided for @noComplaints.
  ///
  /// In en, this message translates to:
  /// **'No complaints yet'**
  String get noComplaints;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{n} days ago'**
  String daysAgo(String n);

  /// No description provided for @speakHelp.
  ///
  /// In en, this message translates to:
  /// **'Help and complaints. If you are in danger, press the red button to call {num}. Otherwise pick what happened, speak, and press Send.'**
  String speakHelp(String num);

  /// No description provided for @startTitle.
  ///
  /// In en, this message translates to:
  /// **'Start work'**
  String get startTitle;

  /// No description provided for @startSub.
  ///
  /// In en, this message translates to:
  /// **'Show this code'**
  String get startSub;

  /// No description provided for @atFarm.
  ///
  /// In en, this message translates to:
  /// **'You are at the farm ✓'**
  String get atFarm;

  /// No description provided for @atFarmSub.
  ///
  /// In en, this message translates to:
  /// **'GPS: inside your farm area · {work}'**
  String atFarmSub(String work);

  /// No description provided for @notAtFarm.
  ///
  /// In en, this message translates to:
  /// **'You are not at the farm'**
  String get notAtFarm;

  /// No description provided for @notAtFarmSub.
  ///
  /// In en, this message translates to:
  /// **'GPS: {m} m from your farm pin'**
  String notAtFarmSub(String m);

  /// No description provided for @tellCode.
  ///
  /// In en, this message translates to:
  /// **'Tell this code to each worker'**
  String get tellCode;

  /// No description provided for @tellCodeSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get tellCodeSub;

  /// No description provided for @codeChanges.
  ///
  /// In en, this message translates to:
  /// **'Code changes every {min} min'**
  String codeChanges(String min);

  /// No description provided for @codeChangesSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String codeChangesSub(String min);

  /// No description provided for @newCode.
  ///
  /// In en, this message translates to:
  /// **'New code'**
  String get newCode;

  /// No description provided for @seeAttendance.
  ///
  /// In en, this message translates to:
  /// **'See attendance'**
  String get seeAttendance;

  /// No description provided for @seeAttendanceSub.
  ///
  /// In en, this message translates to:
  /// **'{c, plural, =1{{n} worker checked in} other{{n} workers checked in}} · see list'**
  String seeAttendanceSub(String n, int c);

  /// No description provided for @speakStartCode.
  ///
  /// In en, this message translates to:
  /// **'Tell this code to each worker: {code}. The code changes every {min} minutes.'**
  String speakStartCode(String code, String min);

  /// No description provided for @checkInTitle.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get checkInTitle;

  /// No description provided for @checkInSub.
  ///
  /// In en, this message translates to:
  /// **'Check in at the farm'**
  String get checkInSub;

  /// No description provided for @nearFarm.
  ///
  /// In en, this message translates to:
  /// **'You are near the farm ✓'**
  String get nearFarm;

  /// No description provided for @nearFarmDist.
  ///
  /// In en, this message translates to:
  /// **'{m} m away · GPS accurate'**
  String nearFarmDist(String m);

  /// No description provided for @nearFarmSub.
  ///
  /// In en, this message translates to:
  /// **'Within the farm area · works without internet'**
  String get nearFarmSub;

  /// No description provided for @farFromFarm.
  ///
  /// In en, this message translates to:
  /// **'You are far from the farm'**
  String get farFromFarm;

  /// No description provided for @farFromFarmSub.
  ///
  /// In en, this message translates to:
  /// **'Come within {limit} m of the farm ({m} m now)'**
  String farFromFarmSub(String limit, String m);

  /// No description provided for @mockGps.
  ///
  /// In en, this message translates to:
  /// **'Fake GPS app found. Turn it off to check in.'**
  String get mockGps;

  /// No description provided for @mockGpsSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get mockGpsSub;

  /// No description provided for @enterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the code the farmer tells you'**
  String get enterCode;

  /// No description provided for @enterCodeSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get enterCodeSub;

  /// No description provided for @wrongCode.
  ///
  /// In en, this message translates to:
  /// **'Wrong code — ask again'**
  String get wrongCode;

  /// No description provided for @wrongCodeSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get wrongCodeSub;

  /// No description provided for @checkedIn.
  ///
  /// In en, this message translates to:
  /// **'Checked in!'**
  String get checkedIn;

  /// No description provided for @checkedInSub.
  ///
  /// In en, this message translates to:
  /// **'Time and place saved'**
  String get checkedInSub;

  /// No description provided for @farmerWillEnd.
  ///
  /// In en, this message translates to:
  /// **'When work ends, the farmer will press \"Work finished\"'**
  String get farmerWillEnd;

  /// No description provided for @savedOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet — saved on phone, will send later'**
  String get savedOffline;

  /// No description provided for @deleteKey.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteKey;

  /// No description provided for @speakCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in. Ask the farmer for the code and type it on the number pad.'**
  String get speakCheckIn;

  /// No description provided for @attendTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s attendance'**
  String get attendTitle;

  /// No description provided for @attendSub.
  ///
  /// In en, this message translates to:
  /// **'Attendance · {work}'**
  String attendSub(String work);

  /// No description provided for @tagCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get tagCode;

  /// No description provided for @tagVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get tagVehicle;

  /// No description provided for @tagYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get tagYou;

  /// No description provided for @tagNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get tagNo;

  /// No description provided for @howCode.
  ///
  /// In en, this message translates to:
  /// **'Present {t} · GPS ✓'**
  String howCode(String t);

  /// No description provided for @howVehicle.
  ///
  /// In en, this message translates to:
  /// **'Came by vehicle {t}'**
  String howVehicle(String t);

  /// No description provided for @howManual.
  ///
  /// In en, this message translates to:
  /// **'You marked {t} · GPS ✓'**
  String howManual(String t);

  /// No description provided for @howAbsent.
  ///
  /// In en, this message translates to:
  /// **'Not here yet'**
  String get howAbsent;

  /// No description provided for @legendCode.
  ///
  /// In en, this message translates to:
  /// **'Code = worker entered your code'**
  String get legendCode;

  /// No description provided for @legendVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle = driver ticked pickup'**
  String get legendVehicle;

  /// No description provided for @legendYou.
  ///
  /// In en, this message translates to:
  /// **'You = you marked (no smartphone) · tap a row to change'**
  String get legendYou;

  /// No description provided for @confirmAttend.
  ///
  /// In en, this message translates to:
  /// **'Confirm attendance'**
  String get confirmAttend;

  /// No description provided for @attendLocked.
  ///
  /// In en, this message translates to:
  /// **'Attendance confirmed · {n} present'**
  String attendLocked(String n);

  /// No description provided for @absentLine.
  ///
  /// In en, this message translates to:
  /// **'{names}: not here → no-show after {min} min'**
  String absentLine(String min, String names);

  /// No description provided for @allHere.
  ///
  /// In en, this message translates to:
  /// **'Everyone is here'**
  String get allHere;

  /// No description provided for @workFinished.
  ///
  /// In en, this message translates to:
  /// **'Work finished'**
  String get workFinished;

  /// No description provided for @speakAttend.
  ///
  /// In en, this message translates to:
  /// **'Today\'s attendance. {n} of {need} workers are here. Tap a name to mark a worker without a phone. Then press Confirm attendance.'**
  String speakAttend(String n, String need);

  /// No description provided for @receiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Work finished'**
  String get receiptTitle;

  /// No description provided for @receiptSub.
  ///
  /// In en, this message translates to:
  /// **'Check and confirm'**
  String get receiptSub;

  /// No description provided for @startWord.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startWord;

  /// No description provided for @endWord.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get endWord;

  /// No description provided for @startProof.
  ///
  /// In en, this message translates to:
  /// **'Code ✓ GPS ✓'**
  String get startProof;

  /// No description provided for @endProof.
  ///
  /// In en, this message translates to:
  /// **'Farmer ✓ GPS ✓'**
  String get endProof;

  /// No description provided for @totalTime.
  ///
  /// In en, this message translates to:
  /// **'Total time'**
  String get totalTime;

  /// No description provided for @placeWord.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get placeWord;

  /// No description provided for @farmWord.
  ///
  /// In en, this message translates to:
  /// **'farm'**
  String get farmWord;

  /// No description provided for @toGet.
  ///
  /// In en, this message translates to:
  /// **'You get'**
  String get toGet;

  /// No description provided for @isCorrect.
  ///
  /// In en, this message translates to:
  /// **'Is this correct?'**
  String get isCorrect;

  /// No description provided for @isCorrectSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get isCorrectSub;

  /// No description provided for @correct.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get correct;

  /// No description provided for @wrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong'**
  String get wrong;

  /// No description provided for @autoAccept.
  ///
  /// In en, this message translates to:
  /// **'No answer in {h} hours = accepted.'**
  String autoAccept(String h);

  /// No description provided for @autoAcceptSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String autoAcceptSub(String h);

  /// No description provided for @whatWrong.
  ///
  /// In en, this message translates to:
  /// **'What is wrong?'**
  String get whatWrong;

  /// No description provided for @whatWrongSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get whatWrongSub;

  /// No description provided for @dTime.
  ///
  /// In en, this message translates to:
  /// **'Time wrong'**
  String get dTime;

  /// No description provided for @dPay.
  ///
  /// In en, this message translates to:
  /// **'Paid less'**
  String get dPay;

  /// No description provided for @dWork.
  ///
  /// In en, this message translates to:
  /// **'Extra work'**
  String get dWork;

  /// No description provided for @sendComplaint.
  ///
  /// In en, this message translates to:
  /// **'Send complaint'**
  String get sendComplaint;

  /// No description provided for @disputeFiled.
  ///
  /// In en, this message translates to:
  /// **'Complaint filed · team will call both'**
  String get disputeFiled;

  /// No description provided for @disputeFiledSub.
  ///
  /// In en, this message translates to:
  /// **'We compare the saved GPS times and code check-in, then decide fairly.'**
  String get disputeFiledSub;

  /// No description provided for @receiptSent.
  ///
  /// In en, this message translates to:
  /// **'Receipt saved. It is in the app.'**
  String get receiptSent;

  /// No description provided for @receiptSentSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get receiptSentSub;

  /// No description provided for @smsText.
  ///
  /// In en, this message translates to:
  /// **'Kaam Mitra receipt: {work}, {place}. {start} to {end}. Wage {amount}. Receipt no. {no}'**
  String smsText(
    String amount,
    String end,
    String no,
    String place,
    String start,
    String work,
  );

  /// No description provided for @giveRating.
  ///
  /// In en, this message translates to:
  /// **'Give rating →'**
  String get giveRating;

  /// No description provided for @speakReceipt.
  ///
  /// In en, this message translates to:
  /// **'Work finished. You worked {hours}. You get {amount} rupees. If this is correct, press Correct. If not, press Wrong.'**
  String speakReceipt(String amount, String hours);

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Your mobile number'**
  String get loginTitle;

  /// No description provided for @loginSub.
  ///
  /// In en, this message translates to:
  /// **'We will send a code by SMS'**
  String get loginSub;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the SMS code'**
  String get otpTitle;

  /// No description provided for @otpSub.
  ///
  /// In en, this message translates to:
  /// **'Code sent to {phone}'**
  String otpSub(String phone);

  /// No description provided for @otpWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong code — try again'**
  String get otpWrong;

  /// No description provided for @resend.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get resend;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Send again in {s} s'**
  String resendIn(String s);

  /// No description provided for @changeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get changeNumber;

  /// No description provided for @speakLogin.
  ///
  /// In en, this message translates to:
  /// **'Type your mobile number on the number pad, then press Send code.'**
  String get speakLogin;

  /// No description provided for @speakOtp.
  ///
  /// In en, this message translates to:
  /// **'We sent a code by SMS. Type the code on the number pad.'**
  String get speakOtp;

  /// No description provided for @signupTitle.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get signupTitle;

  /// No description provided for @signupSub.
  ///
  /// In en, this message translates to:
  /// **'Only what is needed to find work'**
  String get signupSub;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @yourNameSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get yourNameSub;

  /// No description provided for @yourVillage.
  ///
  /// In en, this message translates to:
  /// **'Your village'**
  String get yourVillage;

  /// No description provided for @yourVillageSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get yourVillageSub;

  /// No description provided for @consentMain.
  ///
  /// In en, this message translates to:
  /// **'I agree that my number, name and village are used to match work.'**
  String get consentMain;

  /// No description provided for @consentMore.
  ///
  /// In en, this message translates to:
  /// **'Location is used only at check-in, check-out and during a ride. You can delete your data any time.'**
  String get consentMore;

  /// No description provided for @consentMoreSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get consentMoreSub;

  /// No description provided for @continueBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueBtn;

  /// No description provided for @speakSignup.
  ///
  /// In en, this message translates to:
  /// **'Tell us your name and village. Then tick the box to agree and press Continue.'**
  String get speakSignup;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get profileTitle;

  /// No description provided for @profileSub.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSub;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @myWorkTypes.
  ///
  /// In en, this message translates to:
  /// **'My work types'**
  String get myWorkTypes;

  /// No description provided for @eshramTitle.
  ///
  /// In en, this message translates to:
  /// **'e-Shram card number (UAN)'**
  String get eshramTitle;

  /// No description provided for @eshramScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'e-Shram number'**
  String get eshramScreenTitle;

  /// No description provided for @eshramSub.
  ///
  /// In en, this message translates to:
  /// **'UAN · optional · from your e-Shram card'**
  String get eshramSub;

  /// No description provided for @eshramWhy.
  ///
  /// In en, this message translates to:
  /// **'Helps us register you for e-Shram benefits later.'**
  String get eshramWhy;

  /// No description provided for @eshramNotAadhaar.
  ///
  /// In en, this message translates to:
  /// **'This is NOT your Aadhaar number. Do not enter Aadhaar.'**
  String get eshramNotAadhaar;

  /// No description provided for @eshramNotAadhaarSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get eshramNotAadhaarSub;

  /// No description provided for @eshramLooksAadhaar.
  ///
  /// In en, this message translates to:
  /// **'This looks like an Aadhaar number. Please check your e-Shram card.'**
  String get eshramLooksAadhaar;

  /// No description provided for @eshramLooksAadhaarSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get eshramLooksAadhaarSub;

  /// No description provided for @eshramConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, this is from the e-Shram card'**
  String get eshramConfirm;

  /// No description provided for @eshram12.
  ///
  /// In en, this message translates to:
  /// **'Enter all 12 digits'**
  String get eshram12;

  /// No description provided for @addBtn.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addBtn;

  /// No description provided for @changeBtn.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeBtn;

  /// No description provided for @removeBtn.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeBtn;

  /// No description provided for @saveBtn.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveBtn;

  /// No description provided for @notAdded.
  ///
  /// In en, this message translates to:
  /// **'Not added'**
  String get notAdded;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account and data'**
  String get deleteAccount;

  /// No description provided for @deleteAccountSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get deleteAccountSub;

  /// No description provided for @deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure? This cannot be undone.'**
  String get deleteConfirm;

  /// No description provided for @deleteYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, delete'**
  String get deleteYes;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @speakProfile.
  ///
  /// In en, this message translates to:
  /// **'Your profile. You can change language, your work types, add your e-Shram card number, or delete your account.'**
  String get speakProfile;

  /// No description provided for @speakEshram.
  ///
  /// In en, this message translates to:
  /// **'Type the 12-digit number from your e-Shram card. Do not type your Aadhaar number.'**
  String get speakEshram;

  /// No description provided for @tooManyTries.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong codes. Ask the farmer to mark you present.'**
  String get tooManyTries;

  /// No description provided for @demoOtpHint.
  ///
  /// In en, this message translates to:
  /// **'Test version: any code works'**
  String get demoOtpHint;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'Type or ask a helper to type'**
  String get nameHint;

  /// No description provided for @consentNeeded.
  ///
  /// In en, this message translates to:
  /// **'Tick the box to continue'**
  String get consentNeeded;

  /// No description provided for @eshramSaved.
  ///
  /// In en, this message translates to:
  /// **'e-Shram number saved'**
  String get eshramSaved;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account and data are deleted'**
  String get accountDeleted;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet. Try again.'**
  String get errNetwork;

  /// No description provided for @errNetworkSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get errNetworkSub;

  /// No description provided for @errBlocked.
  ///
  /// In en, this message translates to:
  /// **'Your account is blocked for now'**
  String get errBlocked;

  /// No description provided for @errBlockedSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get errBlockedSub;

  /// No description provided for @errJobFull.
  ///
  /// In en, this message translates to:
  /// **'This work already has enough workers'**
  String get errJobFull;

  /// No description provided for @errJobFullSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get errJobFullSub;

  /// No description provided for @errJobClosed.
  ///
  /// In en, this message translates to:
  /// **'This work is closed'**
  String get errJobClosed;

  /// No description provided for @errJobClosedSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get errJobClosedSub;

  /// No description provided for @errLimits.
  ///
  /// In en, this message translates to:
  /// **'Please check the numbers'**
  String get errLimits;

  /// No description provided for @errLimitsSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get errLimitsSub;

  /// No description provided for @errTimePassed.
  ///
  /// In en, this message translates to:
  /// **'That time has passed. Choose a later time or another day.'**
  String get errTimePassed;

  /// No description provided for @errTimePassedSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get errTimePassedSub;

  /// No description provided for @errTooEarlyStart.
  ///
  /// In en, this message translates to:
  /// **'Too early. You can start {h} hours before the work time.'**
  String errTooEarlyStart(String h);

  /// No description provided for @errTooEarlyStartSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String errTooEarlyStartSub(String h);

  /// No description provided for @errNotYours.
  ///
  /// In en, this message translates to:
  /// **'This is not your work'**
  String get errNotYours;

  /// No description provided for @errNotYoursSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get errNotYoursSub;

  /// No description provided for @errGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errGeneric;

  /// No description provided for @errGenericSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get errGenericSub;

  /// No description provided for @errNeedLocation.
  ///
  /// In en, this message translates to:
  /// **'Turn on location so we can mark your farm'**
  String get errNeedLocation;

  /// No description provided for @errNeedLocationSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get errNeedLocationSub;

  /// No description provided for @gpsOff.
  ///
  /// In en, this message translates to:
  /// **'Location (GPS) is off or not allowed'**
  String get gpsOff;

  /// No description provided for @gpsOffSub.
  ///
  /// In en, this message translates to:
  /// **'Turn it on, then press Try again'**
  String get gpsOffSub;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @gpsWeak.
  ///
  /// In en, this message translates to:
  /// **'GPS is weak. Step into the open and try again.'**
  String get gpsWeak;

  /// No description provided for @gpsWeakSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get gpsWeakSub;

  /// No description provided for @checkinTooEarly.
  ///
  /// In en, this message translates to:
  /// **'Check-in opens {h} hours before work'**
  String checkinTooEarly(String h);

  /// No description provided for @checkinTooEarlySub.
  ///
  /// In en, this message translates to:
  /// **''**
  String checkinTooEarlySub(String h);

  /// No description provided for @checkinTooLate.
  ///
  /// In en, this message translates to:
  /// **'Too late to check in. Ask the farmer to mark you.'**
  String get checkinTooLate;

  /// No description provided for @checkinTooLateSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get checkinTooLateSub;

  /// No description provided for @noWorkFarmer.
  ///
  /// In en, this message translates to:
  /// **'You have not asked for workers yet'**
  String get noWorkFarmer;

  /// No description provided for @noWorkFarmerSub.
  ///
  /// In en, this message translates to:
  /// **'Press below to ask for workers'**
  String get noWorkFarmerSub;

  /// No description provided for @noWorkWorker.
  ///
  /// In en, this message translates to:
  /// **'You have no accepted work right now'**
  String get noWorkWorker;

  /// No description provided for @noWorkWorkerSub.
  ///
  /// In en, this message translates to:
  /// **'Work alerts will come on your phone'**
  String get noWorkWorkerSub;

  /// No description provided for @noJobsNear.
  ///
  /// In en, this message translates to:
  /// **'No new work near you right now'**
  String get noJobsNear;

  /// No description provided for @noJobsNearSub.
  ///
  /// In en, this message translates to:
  /// **'Look again later'**
  String get noJobsNearSub;

  /// No description provided for @rateLowered.
  ///
  /// In en, this message translates to:
  /// **'The farmer lowered the rate to {rate}. Will you still come?'**
  String rateLowered(String rate);

  /// No description provided for @rateLoweredSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String rateLoweredSub(String rate);

  /// No description provided for @stillComing.
  ///
  /// In en, this message translates to:
  /// **'Yes, I will still come'**
  String get stillComing;

  /// No description provided for @receiptNotYet.
  ///
  /// In en, this message translates to:
  /// **'The farmer has not finished the work yet'**
  String get receiptNotYet;

  /// No description provided for @receiptNotYetSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get receiptNotYetSub;

  /// No description provided for @allRated.
  ///
  /// In en, this message translates to:
  /// **'All ratings given. Thank you!'**
  String get allRated;

  /// No description provided for @otpSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the code. Try again.'**
  String get otpSendFailed;

  /// No description provided for @micSpeak.
  ///
  /// In en, this message translates to:
  /// **'Speak to type'**
  String get micSpeak;

  /// No description provided for @micStop.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get micStop;

  /// No description provided for @listening.
  ///
  /// In en, this message translates to:
  /// **'Listening… speak now'**
  String get listening;

  /// No description provided for @voiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Speaking is not available here. Please type.'**
  String get voiceUnavailable;

  /// No description provided for @voiceUnavailableSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get voiceUnavailableSub;

  /// No description provided for @grpFarm.
  ///
  /// In en, this message translates to:
  /// **'Farm work'**
  String get grpFarm;

  /// No description provided for @grpFarmSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get grpFarmSub;

  /// No description provided for @grpDriving.
  ///
  /// In en, this message translates to:
  /// **'Driving'**
  String get grpDriving;

  /// No description provided for @grpDrivingSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get grpDrivingSub;

  /// No description provided for @grpBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building and labour'**
  String get grpBuilding;

  /// No description provided for @grpBuildingSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get grpBuildingSub;

  /// No description provided for @grpHomeShop.
  ///
  /// In en, this message translates to:
  /// **'Home and shop'**
  String get grpHomeShop;

  /// No description provided for @grpHomeShopSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get grpHomeShopSub;

  /// No description provided for @grpOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get grpOther;

  /// No description provided for @grpOtherSub.
  ///
  /// In en, this message translates to:
  /// **'Type the work in your own words'**
  String get grpOtherSub;

  /// No description provided for @moreWork.
  ///
  /// In en, this message translates to:
  /// **'More work'**
  String get moreWork;

  /// No description provided for @pickWorkTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the work'**
  String get pickWorkTitle;

  /// No description provided for @pickWorkSub.
  ///
  /// In en, this message translates to:
  /// **'Tap one, or search'**
  String get pickWorkSub;

  /// No description provided for @searchWorkHint.
  ///
  /// In en, this message translates to:
  /// **'Search work…'**
  String get searchWorkHint;

  /// No description provided for @noWorkFound.
  ///
  /// In en, this message translates to:
  /// **'No work type found. Choose “Other work” below.'**
  String get noWorkFound;

  /// No description provided for @otherWhat.
  ///
  /// In en, this message translates to:
  /// **'What work?'**
  String get otherWhat;

  /// No description provided for @otherWhatSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get otherWhatSub;

  /// No description provided for @otherWhatHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. fence repair'**
  String get otherWhatHint;

  /// No description provided for @otherDetails.
  ///
  /// In en, this message translates to:
  /// **'A few details (optional)'**
  String get otherDetails;

  /// No description provided for @otherDetailsSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get otherDetailsSub;

  /// No description provided for @otherDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. bring a hammer'**
  String get otherDetailsHint;

  /// No description provided for @otherNeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Type or say what work it is'**
  String get otherNeedTitle;

  /// No description provided for @changeWork.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeWork;

  /// No description provided for @villageSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Type or say your village'**
  String get villageSearchHint;

  /// No description provided for @villageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Village not in the list?'**
  String get villageNotFound;

  /// No description provided for @villageUseTyped.
  ///
  /// In en, this message translates to:
  /// **'Use “{name}” as my village'**
  String villageUseTyped(String name);

  /// No description provided for @villageChange.
  ///
  /// In en, this message translates to:
  /// **'Change village'**
  String get villageChange;

  /// No description provided for @villageNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No village found. Check the spelling or use the name as typed.'**
  String get villageNoMatch;

  /// No description provided for @voiceThinking.
  ///
  /// In en, this message translates to:
  /// **'Understanding what you said…'**
  String get voiceThinking;

  /// No description provided for @voiceLimit.
  ///
  /// In en, this message translates to:
  /// **'Speaking is used up for today. Please type.'**
  String get voiceLimit;

  /// No description provided for @voiceLimitSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get voiceLimitSub;

  /// No description provided for @voiceNoSpeech.
  ///
  /// In en, this message translates to:
  /// **'Could not hear you. Tap the mic and speak again.'**
  String get voiceNoSpeech;

  /// No description provided for @voiceNoSpeechSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get voiceNoSpeechSub;

  /// No description provided for @voiceNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet right now. Please type.'**
  String get voiceNetwork;

  /// No description provided for @voiceNetworkSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get voiceNetworkSub;

  /// No description provided for @voiceConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Speak instead of typing?'**
  String get voiceConsentTitle;

  /// No description provided for @voiceConsentTitleSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get voiceConsentTitleSub;

  /// No description provided for @voiceConsentBody.
  ///
  /// In en, this message translates to:
  /// **'Your voice is sent to Sarvam AI, an Indian company, only to turn it into words. Kaam Mitra does not keep your voice. Always check the words before you continue.'**
  String get voiceConsentBody;

  /// No description provided for @voiceConsentBodySub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get voiceConsentBodySub;

  /// No description provided for @voiceConsentYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, speak'**
  String get voiceConsentYes;

  /// No description provided for @voiceConsentNo.
  ///
  /// In en, this message translates to:
  /// **'No, I will type'**
  String get voiceConsentNo;

  /// No description provided for @savedOnPhone.
  ///
  /// In en, this message translates to:
  /// **'No internet. Saved on the phone; it will be sent by itself when the signal comes.'**
  String get savedOnPhone;

  /// No description provided for @savedOnPhoneSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get savedOnPhoneSub;

  /// No description provided for @waitingToSend.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting to be sent. Keep the phone on; no need to press again.'**
  String waitingToSend(String count);

  /// No description provided for @waitingToSendSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String waitingToSendSub(String count);

  /// No description provided for @checkInSaved.
  ///
  /// In en, this message translates to:
  /// **'Check-in saved on the phone'**
  String get checkInSaved;

  /// No description provided for @checkInSavedSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get checkInSavedSub;

  /// No description provided for @finishSaved.
  ///
  /// In en, this message translates to:
  /// **'Work finished. Receipts go to the workers when the signal comes.'**
  String get finishSaved;

  /// No description provided for @finishSavedSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get finishSavedSub;

  /// No description provided for @errSmsNotReady.
  ///
  /// In en, this message translates to:
  /// **'SMS codes are not switched on for this number yet.'**
  String get errSmsNotReady;

  /// No description provided for @errSmsNotReadySub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get errSmsNotReadySub;

  /// No description provided for @errTooManyCodes.
  ///
  /// In en, this message translates to:
  /// **'Too many codes asked for. Wait a few minutes and try again.'**
  String get errTooManyCodes;

  /// No description provided for @errTooManyCodesSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get errTooManyCodesSub;

  /// No description provided for @homeMyWork.
  ///
  /// In en, this message translates to:
  /// **'My work'**
  String get homeMyWork;

  /// No description provided for @homeMyWorkSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get homeMyWorkSub;

  /// No description provided for @homeMyPosts.
  ///
  /// In en, this message translates to:
  /// **'Work I gave'**
  String get homeMyPosts;

  /// No description provided for @homeMyPostsSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get homeMyPostsSub;

  /// No description provided for @myWorkSub.
  ///
  /// In en, this message translates to:
  /// **'Work you accepted, and new work near you'**
  String get myWorkSub;

  /// No description provided for @myPostsSub.
  ///
  /// In en, this message translates to:
  /// **'Work you asked workers for'**
  String get myPostsSub;

  /// No description provided for @speakMyWork.
  ///
  /// In en, this message translates to:
  /// **'My work. At the top, see new work near you. Below is the work you accepted. Tap a job to check in or cancel.'**
  String get speakMyWork;

  /// No description provided for @speakMyPosts.
  ///
  /// In en, this message translates to:
  /// **'Work I gave. Each job shows how many workers are coming. Tap a job to see who is coming, start work or take attendance.'**
  String get speakMyPosts;

  /// No description provided for @seeNewWork.
  ///
  /// In en, this message translates to:
  /// **'See new work near you'**
  String get seeNewWork;

  /// No description provided for @seeNewWorkSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get seeNewWorkSub;

  /// No description provided for @acceptedHeading.
  ///
  /// In en, this message translates to:
  /// **'Work you accepted'**
  String get acceptedHeading;

  /// No description provided for @acceptedHeadingSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get acceptedHeadingSub;

  /// No description provided for @noAccepted.
  ///
  /// In en, this message translates to:
  /// **'You have not accepted any work yet.'**
  String get noAccepted;

  /// No description provided for @noAcceptedSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get noAcceptedSub;

  /// No description provided for @noPosted.
  ///
  /// In en, this message translates to:
  /// **'You have not asked for workers yet.'**
  String get noPosted;

  /// No description provided for @noPostedSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get noPostedSub;

  /// No description provided for @askWorkers.
  ///
  /// In en, this message translates to:
  /// **'Ask for workers'**
  String get askWorkers;

  /// No description provided for @stOpen.
  ///
  /// In en, this message translates to:
  /// **'Waiting for workers'**
  String get stOpen;

  /// No description provided for @stFilled.
  ///
  /// In en, this message translates to:
  /// **'All workers found'**
  String get stFilled;

  /// No description provided for @stStarted.
  ///
  /// In en, this message translates to:
  /// **'Work going on'**
  String get stStarted;

  /// No description provided for @stFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get stFinished;

  /// No description provided for @stCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get stCancelled;

  /// No description provided for @stCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'You checked in'**
  String get stCheckedIn;

  /// No description provided for @stComing.
  ///
  /// In en, this message translates to:
  /// **'You are going'**
  String get stComing;

  /// No description provided for @seeReceipt.
  ///
  /// In en, this message translates to:
  /// **'See receipt'**
  String get seeReceipt;

  /// No description provided for @callFarmer.
  ///
  /// In en, this message translates to:
  /// **'Call farmer'**
  String get callFarmer;

  /// No description provided for @nextWork.
  ///
  /// In en, this message translates to:
  /// **'Your next work'**
  String get nextWork;

  /// No description provided for @nextWorkSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get nextWorkSub;

  /// No description provided for @confirmPay.
  ///
  /// In en, this message translates to:
  /// **'Confirm pay'**
  String get confirmPay;

  /// No description provided for @comingOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {need} coming'**
  String comingOf(String done, String need);

  /// No description provided for @placesLeft.
  ///
  /// In en, this message translates to:
  /// **'{c, plural, =1{{count} place left} other{{count} places left}}'**
  String placesLeft(String count, int c);

  /// No description provided for @nextJob.
  ///
  /// In en, this message translates to:
  /// **'Next work'**
  String get nextJob;

  /// No description provided for @nextJobSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get nextJobSub;

  /// No description provided for @jobNumberOf.
  ///
  /// In en, this message translates to:
  /// **'Work {n} of {total}'**
  String jobNumberOf(String n, String total);

  /// No description provided for @showAllWork.
  ///
  /// In en, this message translates to:
  /// **'Show all work'**
  String get showAllWork;

  /// No description provided for @showAllWorkSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get showAllWorkSub;

  /// No description provided for @findingLocation.
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get findingLocation;

  /// No description provided for @findingLocationSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get findingLocationSub;

  /// No description provided for @findingLocationHelp.
  ///
  /// In en, this message translates to:
  /// **'Stand in the open, away from walls. This takes up to 10 seconds.'**
  String get findingLocationHelp;

  /// No description provided for @findingLocationHelpSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get findingLocationHelpSub;

  /// No description provided for @sending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get sending;

  /// No description provided for @stepStartTime.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get stepStartTime;

  /// No description provided for @stepStartTimeSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get stepStartTimeSub;

  /// No description provided for @complaintHint.
  ///
  /// In en, this message translates to:
  /// **'Write or speak what happened (optional)'**
  String get complaintHint;

  /// No description provided for @aboutJob.
  ///
  /// In en, this message translates to:
  /// **'About: {work}, {when}'**
  String aboutJob(String work, String when);

  /// No description provided for @aboutJobSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get aboutJobSub;

  /// No description provided for @ratingNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get ratingNew;

  /// No description provided for @logoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logoutConfirm;

  /// No description provided for @logoutConfirmSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get logoutConfirmSub;

  /// No description provided for @logoutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You will need the SMS code to log in again.'**
  String get logoutConfirmBody;

  /// No description provided for @logoutYes.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logoutYes;

  /// No description provided for @roleWorker.
  ///
  /// In en, this message translates to:
  /// **'Worker'**
  String get roleWorker;

  /// No description provided for @roleEmployer.
  ///
  /// In en, this message translates to:
  /// **'Employer'**
  String get roleEmployer;

  /// No description provided for @roleContractor.
  ///
  /// In en, this message translates to:
  /// **'Contractor'**
  String get roleContractor;

  /// No description provided for @groupWork.
  ///
  /// In en, this message translates to:
  /// **'Work for my group'**
  String get groupWork;

  /// No description provided for @groupWorkSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get groupWorkSub;

  /// No description provided for @groupMyWork.
  ///
  /// In en, this message translates to:
  /// **'My group\'s work'**
  String get groupMyWork;

  /// No description provided for @groupMyWorkSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get groupMyWorkSub;

  /// No description provided for @speakHomeContractor.
  ///
  /// In en, this message translates to:
  /// **'You bring a group of workers. Press the green button to find work for your group. You say how many people you will bring.'**
  String get speakHomeContractor;

  /// No description provided for @howManyBring.
  ///
  /// In en, this message translates to:
  /// **'How many people will you bring?'**
  String get howManyBring;

  /// No description provided for @howManyBringSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get howManyBringSub;

  /// No description provided for @howManyCame.
  ///
  /// In en, this message translates to:
  /// **'How many people came?'**
  String get howManyCame;

  /// No description provided for @howManyCameSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get howManyCameSub;

  /// No description provided for @okWord.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get okWord;

  /// No description provided for @groupOf.
  ///
  /// In en, this message translates to:
  /// **'Group of {n}'**
  String groupOf(String n);

  /// No description provided for @peopleCame.
  ///
  /// In en, this message translates to:
  /// **'{came} of {n} came'**
  String peopleCame(String came, String n);

  /// No description provided for @speakHomeTabs.
  ///
  /// In en, this message translates to:
  /// **'At the top, choose: Worker, Employer or Contractor.'**
  String get speakHomeTabs;

  /// No description provided for @speakHomeWorker.
  ///
  /// In en, this message translates to:
  /// **'Press the green button to find work. Below it, see the work you took. For a complaint, press the microphone button. To call for help, press the black button.'**
  String get speakHomeWorker;

  /// No description provided for @speakHomeEmployer.
  ///
  /// In en, this message translates to:
  /// **'Press the orange button to ask for workers. Below it, see the work you gave. For a complaint, press the microphone button. To call for help, press the black button.'**
  String get speakHomeEmployer;

  /// No description provided for @rateTimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Price and time limit'**
  String get rateTimerTitle;

  /// No description provided for @rateTimerTitleSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get rateTimerTitleSub;

  /// No description provided for @rateStepPay.
  ///
  /// In en, this message translates to:
  /// **'1. Pay per day'**
  String get rateStepPay;

  /// No description provided for @rateStepPaySub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get rateStepPaySub;

  /// No description provided for @rateWas.
  ///
  /// In en, this message translates to:
  /// **'Was {rate}'**
  String rateWas(String rate);

  /// No description provided for @rateLowerWarn.
  ///
  /// In en, this message translates to:
  /// **'If you lower the pay, workers who already accepted will be asked again.'**
  String get rateLowerWarn;

  /// No description provided for @rateLowerWarnSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get rateLowerWarnSub;

  /// No description provided for @rateRaiseNote.
  ///
  /// In en, this message translates to:
  /// **'Raising the pay puts your work first in workers\' lists.'**
  String get rateRaiseNote;

  /// No description provided for @rateRaiseNoteSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get rateRaiseNoteSub;

  /// No description provided for @rateStepBids.
  ///
  /// In en, this message translates to:
  /// **'2. Let workers ask their own rate?'**
  String get rateStepBids;

  /// No description provided for @rateStepBidsSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get rateStepBidsSub;

  /// No description provided for @yesWord.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yesWord;

  /// No description provided for @yesWordSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get yesWordSub;

  /// No description provided for @noWord.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get noWord;

  /// No description provided for @noWordSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get noWordSub;

  /// No description provided for @allowBidsNote.
  ///
  /// In en, this message translates to:
  /// **'If you choose Yes, workers can ask their own rate. You can accept or refuse each one.'**
  String get allowBidsNote;

  /// No description provided for @rateStepLimit.
  ///
  /// In en, this message translates to:
  /// **'3. How long to keep bids open?'**
  String get rateStepLimit;

  /// No description provided for @rateStepLimitSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get rateStepLimitSub;

  /// No description provided for @limitHours.
  ///
  /// In en, this message translates to:
  /// **'{n} hours'**
  String limitHours(String n);

  /// No description provided for @limitOneHour.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get limitOneHour;

  /// No description provided for @limitMorning.
  ///
  /// In en, this message translates to:
  /// **'Until tomorrow morning'**
  String get limitMorning;

  /// No description provided for @limitNote.
  ///
  /// In en, this message translates to:
  /// **'When the time ends, bids still waiting are closed. Workers can still accept your pay.'**
  String get limitNote;

  /// No description provided for @sendChanges.
  ///
  /// In en, this message translates to:
  /// **'Send changes'**
  String get sendChanges;

  /// No description provided for @sendChangesSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get sendChangesSub;

  /// No description provided for @changesSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved. Workers will see it in the app.'**
  String get changesSaved;

  /// No description provided for @speakRateTimer.
  ///
  /// In en, this message translates to:
  /// **'Change the pay per day with the minus and plus buttons. Choose whether workers may ask their own rate, and for how long. Then press Send changes.'**
  String get speakRateTimer;

  /// No description provided for @askRate.
  ///
  /// In en, this message translates to:
  /// **'Ask a different rate'**
  String get askRate;

  /// No description provided for @askRateSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get askRateSub;

  /// No description provided for @askRateTitle.
  ///
  /// In en, this message translates to:
  /// **'What pay do you want per day?'**
  String get askRateTitle;

  /// No description provided for @askRateTitleSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get askRateTitleSub;

  /// No description provided for @bidSaved.
  ///
  /// In en, this message translates to:
  /// **'You asked {rate}. The farmer will see it in the app.'**
  String bidSaved(String rate);

  /// No description provided for @bidWaiting.
  ///
  /// In en, this message translates to:
  /// **'You asked {rate} · waiting for the farmer'**
  String bidWaiting(String rate);

  /// No description provided for @bidRefused.
  ///
  /// In en, this message translates to:
  /// **'The farmer did not accept {rate}. You can still come for {pay}.'**
  String bidRefused(String rate, String pay);

  /// No description provided for @bidsOpenTill.
  ///
  /// In en, this message translates to:
  /// **'Bids open till {time}'**
  String bidsOpenTill(String time);

  /// No description provided for @payRaised.
  ///
  /// In en, this message translates to:
  /// **'Pay raised {old} → {now}'**
  String payRaised(String old, String now);

  /// No description provided for @mapTitle.
  ///
  /// In en, this message translates to:
  /// **'Map nearby'**
  String get mapTitle;

  /// No description provided for @mapTitleSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get mapTitleSub;

  /// No description provided for @mapTabWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get mapTabWork;

  /// No description provided for @mapTabWorkers.
  ///
  /// In en, this message translates to:
  /// **'Workers'**
  String get mapTabWorkers;

  /// No description provided for @mapTabVehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get mapTabVehicles;

  /// No description provided for @mapAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get mapAll;

  /// No description provided for @mapDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get mapDistance;

  /// No description provided for @mapKm.
  ///
  /// In en, this message translates to:
  /// **'{n} km'**
  String mapKm(String n);

  /// No description provided for @mapJobsIn.
  ///
  /// In en, this message translates to:
  /// **'{n} jobs within {km} km'**
  String mapJobsIn(String n, String km);

  /// No description provided for @mapWorkersIn.
  ///
  /// In en, this message translates to:
  /// **'{c, plural, =1{{n} worker within} other{{n} workers within}} {km} km'**
  String mapWorkersIn(String n, String km, int c);

  /// No description provided for @mapYourVillage.
  ///
  /// In en, this message translates to:
  /// **'Your village'**
  String get mapYourVillage;

  /// No description provided for @mapView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get mapView;

  /// No description provided for @mapCallWorkers.
  ///
  /// In en, this message translates to:
  /// **'Ask for workers'**
  String get mapCallWorkers;

  /// No description provided for @mapWorkersHere.
  ///
  /// In en, this message translates to:
  /// **'{c, plural, =1{{n} worker ·} other{{n} workers ·}} {place}'**
  String mapWorkersHere(String n, String place, int c);

  /// No description provided for @mapNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing here. Try a bigger distance.'**
  String get mapNothing;

  /// No description provided for @mapNoVillage.
  ///
  /// In en, this message translates to:
  /// **'Add your village in the profile to see the map.'**
  String get mapNoVillage;

  /// No description provided for @mapVehiclesSoon.
  ///
  /// In en, this message translates to:
  /// **'Vehicles come on the map soon.'**
  String get mapVehiclesSoon;

  /// No description provided for @homeMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get homeMap;

  /// No description provided for @homeMapSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get homeMapSub;

  /// No description provided for @speakMap.
  ///
  /// In en, this message translates to:
  /// **'The map shows work and workers near your village. Choose Work or Workers at the top, then the kind of work and the distance. Tap a pin to see more.'**
  String get speakMap;

  /// No description provided for @driverTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get driverTitle;

  /// No description provided for @driverTitleSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get driverTitleSub;

  /// No description provided for @driverOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get driverOnline;

  /// No description provided for @driverOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get driverOffline;

  /// No description provided for @driverOfflineNote.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Go online to get bookings.'**
  String get driverOfflineNote;

  /// No description provided for @driverOfflineNoteSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get driverOfflineNoteSub;

  /// No description provided for @newBooking.
  ///
  /// In en, this message translates to:
  /// **'New booking'**
  String get newBooking;

  /// No description provided for @newBookingSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get newBookingSub;

  /// No description provided for @bookingRoute.
  ///
  /// In en, this message translates to:
  /// **'{c, plural, =1{{n} worker ·} other{{n} workers ·}} {from} → farm'**
  String bookingRoute(String n, String from, int c);

  /// No description provided for @bookingDetails.
  ///
  /// In en, this message translates to:
  /// **'{when} · {km} · {away} from you'**
  String bookingDetails(String when, String km, String away);

  /// No description provided for @bookingDetailsShort.
  ///
  /// In en, this message translates to:
  /// **'{when} · {km}'**
  String bookingDetailsShort(String when, String km);

  /// No description provided for @acceptRide.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get acceptRide;

  /// No description provided for @rideNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get rideNo;

  /// No description provided for @rideAccepted.
  ///
  /// In en, this message translates to:
  /// **'Trip accepted. The farmer will see it in the app.'**
  String get rideAccepted;

  /// No description provided for @currentTrip.
  ///
  /// In en, this message translates to:
  /// **'Current trip'**
  String get currentTrip;

  /// No description provided for @currentTripSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get currentTripSub;

  /// No description provided for @stopsDone.
  ///
  /// In en, this message translates to:
  /// **'{done} / {all} stops'**
  String stopsDone(String done, String all);

  /// No description provided for @stopWorkers.
  ///
  /// In en, this message translates to:
  /// **'{c, plural, =1{{n} worker} other{{n} workers}}'**
  String stopWorkers(String n, int c);

  /// No description provided for @stopDropAll.
  ///
  /// In en, this message translates to:
  /// **'Drop all'**
  String get stopDropAll;

  /// No description provided for @stopDropAllSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get stopDropAllSub;

  /// No description provided for @tickNote.
  ///
  /// In en, this message translates to:
  /// **'Tick when workers get in. The farmer will see it in the app.'**
  String get tickNote;

  /// No description provided for @tickNoteSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get tickNoteSub;

  /// No description provided for @tripDone.
  ///
  /// In en, this message translates to:
  /// **'Trip done. ₹{fare} added to today\'s earnings.'**
  String tripDone(String fare);

  /// No description provided for @noTrip.
  ///
  /// In en, this message translates to:
  /// **'No trip right now.'**
  String get noTrip;

  /// No description provided for @todayEarned.
  ///
  /// In en, this message translates to:
  /// **'Today\'s earnings'**
  String get todayEarned;

  /// No description provided for @todayTrips.
  ///
  /// In en, this message translates to:
  /// **'Today\'s trips'**
  String get todayTrips;

  /// No description provided for @showRoad.
  ///
  /// In en, this message translates to:
  /// **'Show the road (GPS)'**
  String get showRoad;

  /// No description provided for @showRoadSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get showRoadSub;

  /// No description provided for @callBooker.
  ///
  /// In en, this message translates to:
  /// **'Call farmer'**
  String get callBooker;

  /// No description provided for @changeVehicle.
  ///
  /// In en, this message translates to:
  /// **'Change my vehicle'**
  String get changeVehicle;

  /// No description provided for @changeVehicleSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get changeVehicleSub;

  /// No description provided for @vehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'My vehicle'**
  String get vehicleTitle;

  /// No description provided for @vehicleTitleSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get vehicleTitleSub;

  /// No description provided for @vehicleStepType.
  ///
  /// In en, this message translates to:
  /// **'Which vehicle?'**
  String get vehicleStepType;

  /// No description provided for @vehicleStepTypeSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get vehicleStepTypeSub;

  /// No description provided for @vehicleAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get vehicleAuto;

  /// No description provided for @vehiclePickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get vehiclePickup;

  /// No description provided for @vehicleTrolley.
  ///
  /// In en, this message translates to:
  /// **'Trolley'**
  String get vehicleTrolley;

  /// No description provided for @vehicleSeatsUpTo.
  ///
  /// In en, this message translates to:
  /// **'up to {c, plural, =1{{n} person} other{{n} people}}'**
  String vehicleSeatsUpTo(String n, int c);

  /// No description provided for @vehicleStepSeats.
  ///
  /// In en, this message translates to:
  /// **'How many people can sit?'**
  String get vehicleStepSeats;

  /// No description provided for @vehicleStepSeatsSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get vehicleStepSeatsSub;

  /// No description provided for @vehicleStepNumber.
  ///
  /// In en, this message translates to:
  /// **'Vehicle number'**
  String get vehicleStepNumber;

  /// No description provided for @vehicleStepNumberSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get vehicleStepNumberSub;

  /// No description provided for @vehicleNumberHint.
  ///
  /// In en, this message translates to:
  /// **'MH 32 AB 1234'**
  String get vehicleNumberHint;

  /// No description provided for @vehicleNumberWrong.
  ///
  /// In en, this message translates to:
  /// **'Check the number, like MH 32 AB 1234.'**
  String get vehicleNumberWrong;

  /// No description provided for @vehicleStepRate.
  ///
  /// In en, this message translates to:
  /// **'Your rate per km'**
  String get vehicleStepRate;

  /// No description provided for @vehicleStepRateSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get vehicleStepRateSub;

  /// No description provided for @vehicleRateExample.
  ///
  /// In en, this message translates to:
  /// **'A 10 km trip: {fare} (at least {min})'**
  String vehicleRateExample(String fare, String min);

  /// No description provided for @vehicleSave.
  ///
  /// In en, this message translates to:
  /// **'Save vehicle'**
  String get vehicleSave;

  /// No description provided for @vehicleSaveSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get vehicleSaveSub;

  /// No description provided for @vehicleSaved.
  ///
  /// In en, this message translates to:
  /// **'Vehicle saved.'**
  String get vehicleSaved;

  /// No description provided for @perKm.
  ///
  /// In en, this message translates to:
  /// **'{rate} / km'**
  String perKm(String rate);

  /// No description provided for @speakDriver.
  ///
  /// In en, this message translates to:
  /// **'This is the driver screen. The switch at the top puts you online or offline. A new booking shows with Accept and No. During a trip, tick each stop when the workers get in. Show the road opens Google Maps.'**
  String get speakDriver;

  /// No description provided for @speakVehicle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your vehicle: which vehicle, how many people can sit, its number, and your rate per kilometre. Then press Save vehicle.'**
  String get speakVehicle;

  /// No description provided for @bookTitle.
  ///
  /// In en, this message translates to:
  /// **'Book a vehicle'**
  String get bookTitle;

  /// No description provided for @bookTitleSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get bookTitleSub;

  /// No description provided for @bookStepVehicle.
  ///
  /// In en, this message translates to:
  /// **'1. Which vehicle?'**
  String get bookStepVehicle;

  /// No description provided for @bookStepVehicleSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get bookStepVehicleSub;

  /// No description provided for @seatsN.
  ///
  /// In en, this message translates to:
  /// **'{n} seats'**
  String seatsN(String n);

  /// No description provided for @bookStepRoute.
  ///
  /// In en, this message translates to:
  /// **'2. From — to'**
  String get bookStepRoute;

  /// No description provided for @bookStepRouteSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get bookStepRouteSub;

  /// No description provided for @bookPickupNote.
  ///
  /// In en, this message translates to:
  /// **'Pickup · workers wait here'**
  String get bookPickupNote;

  /// No description provided for @bookChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get bookChange;

  /// No description provided for @bookFarm.
  ///
  /// In en, this message translates to:
  /// **'My farm'**
  String get bookFarm;

  /// No description provided for @bookFarmKm.
  ///
  /// In en, this message translates to:
  /// **'My farm · {km}'**
  String bookFarmKm(String km);

  /// No description provided for @bookFarmNote.
  ///
  /// In en, this message translates to:
  /// **'Drop · everyone gets down here'**
  String get bookFarmNote;

  /// No description provided for @bookStepDrivers.
  ///
  /// In en, this message translates to:
  /// **'3. Nearby drivers'**
  String get bookStepDrivers;

  /// No description provided for @bookStepDriversSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get bookStepDriversSub;

  /// No description provided for @driverMinutes.
  ///
  /// In en, this message translates to:
  /// **'★ {rating} · {min} min away'**
  String driverMinutes(String rating, String min);

  /// No description provided for @driverMinutesNew.
  ///
  /// In en, this message translates to:
  /// **'New · {min} min away'**
  String driverMinutesNew(String min);

  /// No description provided for @noDrivers.
  ///
  /// In en, this message translates to:
  /// **'No driver with this vehicle is online nearby. Try another vehicle, or try again later.'**
  String get noDrivers;

  /// No description provided for @bookPickupPick.
  ///
  /// In en, this message translates to:
  /// **'Choose the village where workers wait'**
  String get bookPickupPick;

  /// No description provided for @bookButton.
  ///
  /// In en, this message translates to:
  /// **'Book · {fare}'**
  String bookButton(String fare);

  /// No description provided for @bookDone.
  ///
  /// In en, this message translates to:
  /// **'Booked. The driver will see it in the app.'**
  String get bookDone;

  /// No description provided for @bookNoJob.
  ///
  /// In en, this message translates to:
  /// **'Post your work first, then book a vehicle for those workers.'**
  String get bookNoJob;

  /// No description provided for @bookVehicleBtn.
  ///
  /// In en, this message translates to:
  /// **'Book vehicle'**
  String get bookVehicleBtn;

  /// No description provided for @bookVehicleBtnSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get bookVehicleBtnSub;

  /// No description provided for @rideWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to accept'**
  String rideWaiting(String name);

  /// No description provided for @rideConfirmed.
  ///
  /// In en, this message translates to:
  /// **'{name} is coming · {vehicle}'**
  String rideConfirmed(String name, String vehicle);

  /// No description provided for @ridePickupAt.
  ///
  /// In en, this message translates to:
  /// **'Pickup {time} · {place}'**
  String ridePickupAt(String time, String place);

  /// No description provided for @rideDeclined.
  ///
  /// In en, this message translates to:
  /// **'{name} said no. Book another driver.'**
  String rideDeclined(String name);

  /// No description provided for @rideCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel vehicle'**
  String get rideCancel;

  /// No description provided for @rideCancelled.
  ///
  /// In en, this message translates to:
  /// **'Vehicle cancelled.'**
  String get rideCancelled;

  /// No description provided for @callDriver.
  ///
  /// In en, this message translates to:
  /// **'Call driver'**
  String get callDriver;

  /// No description provided for @rideForWorkers.
  ///
  /// In en, this message translates to:
  /// **'Vehicle: pickup {time} · {place}'**
  String rideForWorkers(String time, String place);

  /// No description provided for @speakBook.
  ///
  /// In en, this message translates to:
  /// **'Book a vehicle for your workers. First choose auto, pickup or trolley. Then check the village where workers wait. Then choose a driver; each shows the fare and how many minutes away. Press Book.'**
  String get speakBook;

  /// No description provided for @trackTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle on the way'**
  String get trackTitle;

  /// No description provided for @trackTitleSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get trackTitleSub;

  /// No description provided for @trackMinutes.
  ///
  /// In en, this message translates to:
  /// **'In {n} min'**
  String trackMinutes(String n);

  /// No description provided for @trackMinutesSub.
  ///
  /// In en, this message translates to:
  /// **'Arrives in {n} min · {km}'**
  String trackMinutesSub(String n, String km);

  /// No description provided for @trackNotYet.
  ///
  /// In en, this message translates to:
  /// **'The driver has not set off yet'**
  String get trackNotYet;

  /// No description provided for @trackToFarm.
  ///
  /// In en, this message translates to:
  /// **'On the way to the farm · {n} min'**
  String trackToFarm(String n);

  /// No description provided for @trackYouHere.
  ///
  /// In en, this message translates to:
  /// **'You are here'**
  String get trackYouHere;

  /// No description provided for @trackPickupHere.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get trackPickupHere;

  /// No description provided for @trackFarm.
  ///
  /// In en, this message translates to:
  /// **'Farm'**
  String get trackFarm;

  /// No description provided for @trackSeats.
  ///
  /// In en, this message translates to:
  /// **'{n} of {all} seats taken'**
  String trackSeats(String n, String all);

  /// No description provided for @trackPickupNote.
  ///
  /// In en, this message translates to:
  /// **'Pickup {time} · {place}'**
  String trackPickupNote(String time, String place);

  /// No description provided for @trackPickupNoteSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get trackPickupNoteSub;

  /// No description provided for @atPickup.
  ///
  /// In en, this message translates to:
  /// **'I\'m at pickup'**
  String get atPickup;

  /// No description provided for @atPickupSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get atPickupSub;

  /// No description provided for @atPickupSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved. The driver will see you are waiting.'**
  String get atPickupSaved;

  /// No description provided for @atPickupDone.
  ///
  /// In en, this message translates to:
  /// **'The driver can see you are waiting.'**
  String get atPickupDone;

  /// No description provided for @trackNone.
  ///
  /// In en, this message translates to:
  /// **'No vehicle is on the way for this work.'**
  String get trackNone;

  /// No description provided for @trackVehicle.
  ///
  /// In en, this message translates to:
  /// **'Track vehicle'**
  String get trackVehicle;

  /// No description provided for @stopWaiting.
  ///
  /// In en, this message translates to:
  /// **'{n} waiting'**
  String stopWaiting(String n);

  /// No description provided for @speakTrack.
  ///
  /// In en, this message translates to:
  /// **'This screen shows where your vehicle is and in how many minutes it will reach the pickup. Be at the pickup point on time. When you reach it, press I\'m at pickup so the driver knows you are waiting.'**
  String get speakTrack;

  /// No description provided for @mapVehiclesIn.
  ///
  /// In en, this message translates to:
  /// **'{n} vehicles online within {km} km'**
  String mapVehiclesIn(String n, String km);

  /// No description provided for @mapVehiclesHere.
  ///
  /// In en, this message translates to:
  /// **'{n} {type} online · {place}'**
  String mapVehiclesHere(String n, String type, String place);

  /// No description provided for @mapBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get mapBook;

  /// No description provided for @roleDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get roleDriver;

  /// No description provided for @driverHuge.
  ///
  /// In en, this message translates to:
  /// **'Driver screen'**
  String get driverHuge;

  /// No description provided for @driverHugeSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get driverHugeSub;

  /// No description provided for @speakHomeDriver.
  ///
  /// In en, this message translates to:
  /// **'You drive a vehicle. Press the purple button to go online, see bookings, tick your stops and see today\'s earnings.'**
  String get speakHomeDriver;

  /// No description provided for @pushNewJobTitle.
  ///
  /// In en, this message translates to:
  /// **'New work: {work}'**
  String pushNewJobTitle(String work);

  /// No description provided for @pushNewJobBody.
  ///
  /// In en, this message translates to:
  /// **'{rate} a day · {place} · {km} km · {when}'**
  String pushNewJobBody(String rate, String place, String km, String when);

  /// No description provided for @pushPayRaisedTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay raised: {work}'**
  String pushPayRaisedTitle(String work);

  /// No description provided for @pushPayRaisedBody.
  ///
  /// In en, this message translates to:
  /// **'{old} → {rate} a day · {place} · {when}'**
  String pushPayRaisedBody(String old, String rate, String place, String when);

  /// No description provided for @pushJobCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'Work cancelled'**
  String get pushJobCancelledTitle;

  /// No description provided for @pushJobCancelledBody.
  ///
  /// In en, this message translates to:
  /// **'The farmer cancelled {work} on {when}. Find other work in the app.'**
  String pushJobCancelledBody(String work, String when);

  /// No description provided for @pushBidAcceptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your rate was accepted'**
  String get pushBidAcceptedTitle;

  /// No description provided for @pushBidAcceptedBody.
  ///
  /// In en, this message translates to:
  /// **'{work} at {amount} · {when}. You are coming.'**
  String pushBidAcceptedBody(String work, String amount, String when);

  /// No description provided for @pushBidRefusedTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate not accepted'**
  String get pushBidRefusedTitle;

  /// No description provided for @pushBidRefusedBody.
  ///
  /// In en, this message translates to:
  /// **'{work}: you can still come at the farmer\'s rate.'**
  String pushBidRefusedBody(String work);

  /// No description provided for @pushWorkerComingTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} is coming'**
  String pushWorkerComingTitle(String name);

  /// No description provided for @pushWorkerComingBody.
  ///
  /// In en, this message translates to:
  /// **'{work} · {when} · {taken} of {needed} coming'**
  String pushWorkerComingBody(
    String work,
    String when,
    String taken,
    String needed,
  );

  /// No description provided for @pushNewBidTitle.
  ///
  /// In en, this message translates to:
  /// **'New rate asked: {amount}'**
  String pushNewBidTitle(String amount);

  /// No description provided for @pushNewBidBody.
  ///
  /// In en, this message translates to:
  /// **'{name} for {work} · {when}. Open to accept or refuse.'**
  String pushNewBidBody(String name, String work, String when);

  /// No description provided for @pushWorkerCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} is not coming'**
  String pushWorkerCancelledTitle(String name);

  /// No description provided for @pushWorkerCancelledBody.
  ///
  /// In en, this message translates to:
  /// **'{work} · {when}. Other workers can take the place.'**
  String pushWorkerCancelledBody(String work, String when);

  /// No description provided for @pushReconfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Still coming?'**
  String get pushReconfirmTitle;

  /// No description provided for @pushReconfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The farmer changed {work} · {when}. Open and say if you are still coming.'**
  String pushReconfirmBody(String work, String when);

  /// No description provided for @pushRideBookedTitle.
  ///
  /// In en, this message translates to:
  /// **'New booking · {fare}'**
  String pushRideBookedTitle(String fare);

  /// No description provided for @pushRideBookedBody.
  ///
  /// In en, this message translates to:
  /// **'{workers} workers · pickup {place} · {when}'**
  String pushRideBookedBody(String workers, String place, String when);

  /// No description provided for @pushRideAcceptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle confirmed'**
  String get pushRideAcceptedTitle;

  /// No description provided for @pushRideAcceptedBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will pick up at {place} · {when}'**
  String pushRideAcceptedBody(String name, String place, String when);

  /// No description provided for @pushRidePickupTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle for {work}'**
  String pushRidePickupTitle(String work);

  /// No description provided for @pushRidePickupBody.
  ///
  /// In en, this message translates to:
  /// **'Be at {place} · {when}'**
  String pushRidePickupBody(String place, String when);

  /// No description provided for @pushRideDeclinedTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver said no'**
  String get pushRideDeclinedTitle;

  /// No description provided for @pushRideDeclinedBody.
  ///
  /// In en, this message translates to:
  /// **'{name} cannot come. Book another driver.'**
  String pushRideDeclinedBody(String name);

  /// No description provided for @pushRideCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled'**
  String get pushRideCancelledTitle;

  /// No description provided for @pushRideCancelledBody.
  ///
  /// In en, this message translates to:
  /// **'The pickup at {place} · {when} is cancelled.'**
  String pushRideCancelledBody(String place, String when);

  /// No description provided for @pushView.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get pushView;

  /// No description provided for @stMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed / over'**
  String get stMissed;

  /// No description provided for @noOneAccepted.
  ///
  /// In en, this message translates to:
  /// **'No one accepted this work.'**
  String get noOneAccepted;

  /// No description provided for @stCancelledByYou.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by you'**
  String get stCancelledByYou;

  /// No description provided for @droppedOut.
  ///
  /// In en, this message translates to:
  /// **'Dropped out'**
  String get droppedOut;

  /// No description provided for @droppedOutSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get droppedOutSub;

  /// No description provided for @droppedLine.
  ///
  /// In en, this message translates to:
  /// **'{when} · {reason}'**
  String droppedLine(String when, String reason);

  /// No description provided for @noNewWork.
  ///
  /// In en, this message translates to:
  /// **'No new work'**
  String get noNewWork;

  /// No description provided for @noNewWorkSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get noNewWorkSub;

  /// No description provided for @onlyYourTypes.
  ///
  /// In en, this message translates to:
  /// **'Showing only your work types'**
  String get onlyYourTypes;

  /// No description provided for @seeAllWork.
  ///
  /// In en, this message translates to:
  /// **'See all work'**
  String get seeAllWork;

  /// No description provided for @onlyYourTypesNote.
  ///
  /// In en, this message translates to:
  /// **'Other work is open near you.'**
  String get onlyYourTypesNote;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Name and village'**
  String get editProfileTitle;

  /// No description provided for @editProfileTitleSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get editProfileTitleSub;

  /// No description provided for @editProfileRow.
  ///
  /// In en, this message translates to:
  /// **'Change name or village'**
  String get editProfileRow;

  /// No description provided for @villageGoneNote.
  ///
  /// In en, this message translates to:
  /// **'Your village is no longer in the list. Please choose your village again.'**
  String get villageGoneNote;

  /// No description provided for @rateStepTime.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get rateStepTime;

  /// No description provided for @rateStepTimeSub.
  ///
  /// In en, this message translates to:
  /// **''**
  String get rateStepTimeSub;

  /// No description provided for @timeChangeNote.
  ///
  /// In en, this message translates to:
  /// **'Workers already coming will be asked if they are still coming.'**
  String get timeChangeNote;

  /// No description provided for @timeChanged.
  ///
  /// In en, this message translates to:
  /// **'The farmer changed the time to {when}.'**
  String timeChanged(String when);

  /// No description provided for @timeChangedNote.
  ///
  /// In en, this message translates to:
  /// **'Are you still coming? You can cancel without a strike.'**
  String get timeChangedNote;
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
