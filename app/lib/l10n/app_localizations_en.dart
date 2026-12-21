// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class LEn extends L {
  LEn([String locale = 'en']) : super(locale);

  @override
  String get localDigits => '';

  @override
  String get appName => 'Kaam Mitra';

  @override
  String get appNameSub => 'काम मित्र';

  @override
  String get listen => 'Listen';

  @override
  String get back => 'Back';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get comingSoonSub => '';

  @override
  String get ok => 'OK';

  @override
  String get langMarathi => 'मराठी';

  @override
  String get langHindi => 'हिंदी';

  @override
  String get langEnglish => 'English';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get chooseLanguageSub => '';

  @override
  String get chooseOnce => 'Choose once — you can change it later';

  @override
  String get chooseOnceSub => '';

  @override
  String get speakLanguage =>
      'Choose your language. Marathi, Hindi or English.';

  @override
  String get homeHello => 'Hello';

  @override
  String get homeHelloSub => 'What do you need today?';

  @override
  String get needWork => 'I need work';

  @override
  String get needWorkSub => '';

  @override
  String get needWorkers => 'I need workers';

  @override
  String get needWorkersSub => '';

  @override
  String get bookVehicle => 'Book vehicle';

  @override
  String get bookVehicleSub => '';

  @override
  String get imDriver => 'I\'m a driver';

  @override
  String get imDriverSub => '';

  @override
  String get speakInstead => 'Speak';

  @override
  String get speakInsteadSub => 'Speak instead';

  @override
  String get callHelp => 'Call help';

  @override
  String get callHelpSub => 'Call for help';

  @override
  String get speakHome =>
      'Hello. If you need work, press the green button. If you need workers, press the orange button. To call for help, press the black button.';

  @override
  String get workTypeTitle => 'Which work?';

  @override
  String get workTypeSub => 'Tap a picture';

  @override
  String get verifyBanner => 'Want a permanent job? Get verified';

  @override
  String get verifyBannerSub => 'To see shop & permanent jobs';

  @override
  String get workTypeSave => 'Send me alerts';

  @override
  String get workTypeSaveSub => '';

  @override
  String workTypeChosen(String count) {
    return '$count chosen';
  }

  @override
  String get workTypeSaved => 'Done! We will send you nearby work';

  @override
  String get workTypeSavedSub => '';

  @override
  String get speakWorkType =>
      'Which work can you do? Tap all the pictures that fit, then press the green button.';

  @override
  String get jobAlertTitle => 'New work!';

  @override
  String get jobAlertSub => 'New work near you';

  @override
  String jobWorkSub(String workEn, String count) {
    return '$count workers needed';
  }

  @override
  String get perDay => '/ day';

  @override
  String get perDaySub => '';

  @override
  String get dayToday => 'Today';

  @override
  String get dayTomorrow => 'Tomorrow';

  @override
  String get dayAfter => 'Day after';

  @override
  String timeMorning(String time) {
    return '$time in the morning';
  }

  @override
  String timeAfternoon(String time) {
    return '$time in the afternoon';
  }

  @override
  String timeEvening(String time) {
    return '$time in the evening';
  }

  @override
  String whenAt(String day, String time) {
    return '$day, $time';
  }

  @override
  String placeKm(String place, String km) {
    return '$place · $km km';
  }

  @override
  String farmerName(String name) {
    return 'Farmer: $name';
  }

  @override
  String get accept => 'I will come';

  @override
  String get call => 'Call';

  @override
  String get callSub => 'Call farmer';

  @override
  String get decline => 'No';

  @override
  String get declineSub => 'Not interested';

  @override
  String get acceptedTitle => 'Farmer has been told!';

  @override
  String get acceptedSub => '';

  @override
  String get checkInLink => 'Check in when you reach the farm →';

  @override
  String speakJobAlert(
    String work,
    String count,
    String rate,
    String when,
    String place,
    String km,
  ) {
    return 'New work. $work. $count workers needed. $rate rupees per day. $when. $place, $km kilometres away. To accept, press I will come.';
  }

  @override
  String get postNeedTitle => 'Need workers';

  @override
  String get postNeedSub => 'Ask for workers in 4 taps';

  @override
  String get stepWork => '1. Work';

  @override
  String get stepWorkSub => '';

  @override
  String get stepHowMany => '2. How many?';

  @override
  String get stepHowManySub => '';

  @override
  String get stepWhen => '3. When?';

  @override
  String get stepWhenSub => '';

  @override
  String get stepPay => '4. Pay per day';

  @override
  String get stepPaySub => '';

  @override
  String get fewer => 'Fewer';

  @override
  String get more => 'More';

  @override
  String get send => 'Send';

  @override
  String get sentTitle => 'Nearby workers told';

  @override
  String get sentSub => 'Tap to see who accepted';

  @override
  String get speakPostNeed =>
      'Ask for workers. First pick the work. Then how many workers, which day, and pay per day. Then press Send.';

  @override
  String get previewTitle => 'Screen preview';

  @override
  String get previewSub => 'Demo data · for testing only';
}
