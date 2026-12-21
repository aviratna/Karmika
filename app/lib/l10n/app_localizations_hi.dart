// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class LHi extends L {
  LHi([String locale = 'hi']) : super(locale);

  @override
  String get localDigits => '';

  @override
  String get appName => 'काम मित्र';

  @override
  String get appNameSub => 'Kaam Mitra';

  @override
  String get listen => 'सुनें';

  @override
  String get back => 'पीछे';

  @override
  String get comingSoon => 'जल्द आ रहा है';

  @override
  String get comingSoonSub => 'Coming soon';

  @override
  String get ok => 'ठीक है';

  @override
  String get langMarathi => 'मराठी';

  @override
  String get langHindi => 'हिंदी';

  @override
  String get langEnglish => 'English';

  @override
  String get chooseLanguage => 'अपनी भाषा चुनें';

  @override
  String get chooseLanguageSub => 'Choose your language';

  @override
  String get chooseOnce => 'बस एक बार चुनें — बाद में बदल सकते हैं';

  @override
  String get chooseOnceSub => 'Choose once — you can change it later';

  @override
  String get speakLanguage => 'अपनी भाषा चुनें. मराठी, हिंदी या अंग्रेज़ी.';

  @override
  String get homeHello => 'नमस्ते';

  @override
  String get homeHelloSub => 'Hello — what do you need today?';

  @override
  String get needWork => 'मुझे काम चाहिए';

  @override
  String get needWorkSub => 'I need work';

  @override
  String get needWorkers => 'मुझे मज़दूर चाहिए';

  @override
  String get needWorkersSub => 'I need workers';

  @override
  String get bookVehicle => 'गाड़ी चाहिए';

  @override
  String get bookVehicleSub => 'Book vehicle';

  @override
  String get imDriver => 'मैं ड्राइवर';

  @override
  String get imDriverSub => 'I\'m a driver';

  @override
  String get speakInstead => 'बोलकर बताएँ';

  @override
  String get speakInsteadSub => 'Speak instead';

  @override
  String get callHelp => 'मदद कॉल';

  @override
  String get callHelpSub => 'Call for help';

  @override
  String get speakHome =>
      'नमस्ते. काम चाहिए तो हरा बटन दबाएँ. मज़दूर चाहिए तो नारंगी बटन दबाएँ. मदद के लिए काला बटन दबाएँ.';

  @override
  String get workTypeTitle => 'कौन सा काम?';

  @override
  String get workTypeSub => 'Which work? Tap a picture';

  @override
  String get verifyBanner => 'पक्का काम चाहिए? पहचान जाँच कराएँ';

  @override
  String get verifyBannerSub => 'Get verified to see shop & permanent jobs';

  @override
  String get workTypeSave => 'मुझे सूचना भेजें';

  @override
  String get workTypeSaveSub => 'Send me alerts';

  @override
  String workTypeChosen(String count) {
    return '$count चुने';
  }

  @override
  String get workTypeSaved => 'हो गया! पास में काम आते ही बताएँगे';

  @override
  String get workTypeSavedSub => 'Done! We will send you nearby work';

  @override
  String get speakWorkType =>
      'आप कौन सा काम कर सकते हैं? सभी मिलती तस्वीरें दबाएँ, फिर हरा बटन दबाएँ.';

  @override
  String get jobAlertTitle => 'नया काम आया!';

  @override
  String get jobAlertSub => 'New work near you';

  @override
  String jobWorkSub(String workEn, String count) {
    return '$workEn · $count workers needed';
  }

  @override
  String get perDay => '/ दिन';

  @override
  String get perDaySub => '(per day)';

  @override
  String get dayToday => 'आज';

  @override
  String get dayTomorrow => 'कल';

  @override
  String get dayAfter => 'परसों';

  @override
  String timeMorning(String time) {
    return 'सुबह $time बजे';
  }

  @override
  String timeAfternoon(String time) {
    return 'दोपहर $time बजे';
  }

  @override
  String timeEvening(String time) {
    return 'शाम $time बजे';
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
    return 'किसान: $name';
  }

  @override
  String get accept => 'मुझे मंज़ूर है';

  @override
  String get call => 'कॉल करें';

  @override
  String get callSub => 'Call farmer';

  @override
  String get decline => 'नहीं';

  @override
  String get declineSub => 'Not interested';

  @override
  String get acceptedTitle => 'किसान को बता दिया!';

  @override
  String get acceptedSub => 'Farmer has been told you will come';

  @override
  String get checkInLink => 'खेत पहुँचकर हाज़िरी लगाएँ →';

  @override
  String speakJobAlert(
    String work,
    String count,
    String rate,
    String when,
    String place,
    String km,
  ) {
    return 'नया काम. $work. $count मज़दूर चाहिए. रोज़ $rate रुपये. $when. $place, $km किलोमीटर. आना है तो मुझे मंज़ूर है दबाएँ.';
  }

  @override
  String get postNeedTitle => 'मज़दूर चाहिए';

  @override
  String get postNeedSub => 'Ask for workers in 4 taps';

  @override
  String get stepWork => '1. काम';

  @override
  String get stepWorkSub => 'Work';

  @override
  String get stepHowMany => '2. कितने मज़दूर?';

  @override
  String get stepHowManySub => 'How many?';

  @override
  String get stepWhen => '3. कब?';

  @override
  String get stepWhenSub => 'When?';

  @override
  String get stepPay => '4. रोज़ कितना?';

  @override
  String get stepPaySub => 'Pay per day';

  @override
  String get fewer => 'कम';

  @override
  String get more => 'ज़्यादा';

  @override
  String get send => 'भेजें';

  @override
  String get sentTitle => 'पास के मज़दूरों को बता दिया';

  @override
  String get sentSub => 'Sent · tap to see who accepted';

  @override
  String get speakPostNeed =>
      'मज़दूर बुलाएँ. पहले काम चुनें. फिर कितने मज़दूर, कौन सा दिन और रोज़ कितना पैसा. आखिर में भेजें दबाएँ.';

  @override
  String get previewTitle => 'स्क्रीन पूर्वावलोकन';

  @override
  String get previewSub => 'Demo data · for testing only';
}
