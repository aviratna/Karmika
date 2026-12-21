// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class LMr extends L {
  LMr([String locale = 'mr']) : super(locale);

  @override
  String get localDigits => '०१२३४५६७८९';

  @override
  String get appName => 'काम मित्र';

  @override
  String get appNameSub => 'Kaam Mitra';

  @override
  String get listen => 'ऐका';

  @override
  String get back => 'मागे';

  @override
  String get comingSoon => 'लवकरच येत आहे';

  @override
  String get comingSoonSub => 'Coming soon';

  @override
  String get ok => 'ठीक आहे';

  @override
  String get langMarathi => 'मराठी';

  @override
  String get langHindi => 'हिंदी';

  @override
  String get langEnglish => 'English';

  @override
  String get chooseLanguage => 'तुमची भाषा निवडा';

  @override
  String get chooseLanguageSub => 'Choose your language';

  @override
  String get chooseOnce => 'फक्त एकदाच निवडा — नंतर बदलू शकता';

  @override
  String get chooseOnceSub => 'Choose once — you can change it later';

  @override
  String get speakLanguage => 'तुमची भाषा निवडा. मराठी, हिंदी किंवा इंग्रजी.';

  @override
  String get homeHello => 'नमस्कार';

  @override
  String get homeHelloSub => 'Hello — what do you need today?';

  @override
  String get needWork => 'मला काम पाहिजे';

  @override
  String get needWorkSub => 'I need work';

  @override
  String get needWorkers => 'मला मजूर पाहिजे';

  @override
  String get needWorkersSub => 'I need workers';

  @override
  String get bookVehicle => 'गाडी पाहिजे';

  @override
  String get bookVehicleSub => 'Book vehicle';

  @override
  String get imDriver => 'मी चालक';

  @override
  String get imDriverSub => 'I\'m a driver';

  @override
  String get speakInstead => 'बोलून सांगा';

  @override
  String get speakInsteadSub => 'Speak instead';

  @override
  String get callHelp => 'मदत कॉल';

  @override
  String get callHelpSub => 'Call for help';

  @override
  String get speakHome =>
      'नमस्कार. काम पाहिजे असेल तर हिरवे बटण दाबा. मजूर पाहिजे असतील तर केशरी बटण दाबा. मदतीसाठी काळे बटण दाबा.';

  @override
  String get workTypeTitle => 'कोणते काम?';

  @override
  String get workTypeSub => 'Which work? Tap a picture';

  @override
  String get verifyBanner => 'कायमचे काम हवे? ओळख पडताळा';

  @override
  String get verifyBannerSub => 'Get verified to see shop & permanent jobs';

  @override
  String get workTypeSave => 'मला सूचना पाठवा';

  @override
  String get workTypeSaveSub => 'Send me alerts';

  @override
  String workTypeChosen(String count) {
    return '$count निवडले';
  }

  @override
  String get workTypeSaved => 'झाले! जवळचे काम आले की कळवू';

  @override
  String get workTypeSavedSub => 'Done! We will send you nearby work';

  @override
  String get speakWorkType =>
      'तुम्ही कोणते काम करू शकता? जुळणारी सर्व चित्रे दाबा, मग हिरवे बटण दाबा.';

  @override
  String get jobAlertTitle => 'नवीन काम आले!';

  @override
  String get jobAlertSub => 'New work near you';

  @override
  String jobWorkSub(String workEn, String count) {
    return '$workEn · $count workers needed';
  }

  @override
  String get perDay => '/ दिवस';

  @override
  String get perDaySub => '(per day)';

  @override
  String get dayToday => 'आज';

  @override
  String get dayTomorrow => 'उद्या';

  @override
  String get dayAfter => 'परवा';

  @override
  String timeMorning(String time) {
    return 'सकाळी $time वाजता';
  }

  @override
  String timeAfternoon(String time) {
    return 'दुपारी $time वाजता';
  }

  @override
  String timeEvening(String time) {
    return 'संध्याकाळी $time वाजता';
  }

  @override
  String whenAt(String day, String time) {
    return '$day, $time';
  }

  @override
  String placeKm(String place, String km) {
    return '$place · $km कि.मी.';
  }

  @override
  String farmerName(String name) {
    return 'शेतकरी: $name';
  }

  @override
  String get accept => 'मी येईन';

  @override
  String get call => 'कॉल करा';

  @override
  String get callSub => 'Call farmer';

  @override
  String get decline => 'नको';

  @override
  String get declineSub => 'Not interested';

  @override
  String get acceptedTitle => 'शेतकऱ्याला कळवले!';

  @override
  String get acceptedSub => 'Farmer has been told you will come';

  @override
  String get checkInLink => 'शेतात पोहोचल्यावर हजेरी लावा →';

  @override
  String speakJobAlert(
    String work,
    String count,
    String rate,
    String when,
    String place,
    String km,
  ) {
    return 'नवीन काम. $work. $count मजूर पाहिजेत. रोज $rate रुपये. $when. $place, $km किलोमीटर. येणार असाल तर मी येईन दाबा.';
  }

  @override
  String get postNeedTitle => 'मजूर पाहिजेत';

  @override
  String get postNeedSub => 'Ask for workers in 4 taps';

  @override
  String get stepWork => '१. काम';

  @override
  String get stepWorkSub => 'Work';

  @override
  String get stepHowMany => '२. किती मजूर?';

  @override
  String get stepHowManySub => 'How many?';

  @override
  String get stepWhen => '३. कधी?';

  @override
  String get stepWhenSub => 'When?';

  @override
  String get stepPay => '४. रोज किती?';

  @override
  String get stepPaySub => 'Pay per day';

  @override
  String get fewer => 'कमी';

  @override
  String get more => 'जास्त';

  @override
  String get send => 'पाठवा';

  @override
  String get sentTitle => 'जवळच्या मजुरांना कळवले';

  @override
  String get sentSub => 'Sent · tap to see who accepted';

  @override
  String get speakPostNeed =>
      'मजूर मागवा. आधी काम निवडा. मग किती मजूर, कोणत्या दिवशी आणि रोज किती पैसे ते निवडा. शेवटी पाठवा दाबा.';

  @override
  String get previewTitle => 'स्क्रीन पूर्वावलोकन';

  @override
  String get previewSub => 'Demo data · for testing only';
}
