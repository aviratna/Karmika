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
  String get speakInstead => 'शिकायत बताएँ';

  @override
  String get speakInsteadSub => 'Complaint: speak or write';

  @override
  String get callHelp => 'मदद कॉल';

  @override
  String get callHelpSub => 'Call for help';

  @override
  String get workTypeTitle => 'कौन सा काम?';

  @override
  String get workTypeSub => 'Which work? Tap a picture';

  @override
  String get verifyBanner => 'पक्का काम चाहिए? पहचान जाँच कराएँ';

  @override
  String get verifyBannerSub => 'Get verified to see shop & permanent jobs';

  @override
  String get workTypeSave => 'मेरे काम सेव करें';

  @override
  String get workTypeSaveSub => 'Save my work types';

  @override
  String workTypeChosen(String count) {
    return '$count चुने';
  }

  @override
  String get workTypeSaved =>
      'सेव हो गया. पास का काम देखने के लिए \"मुझे काम चाहिए\" खोलें.';

  @override
  String get workTypeSavedSub =>
      'Saved. Open \"I need work\" to see work near you.';

  @override
  String get speakWorkType =>
      'आप कौन सा काम कर सकते हैं? सभी मिलती तस्वीरें दबाएँ, फिर हरा बटन दबाएँ.';

  @override
  String get jobAlertTitle => 'नया काम आया!';

  @override
  String get jobAlertSub => 'New work near you';

  @override
  String jobWorkSub(String workEn, String count, int c) {
    String _temp0 = intl.Intl.pluralLogic(
      c,
      locale: localeName,
      other: '$count workers needed',
      one: '$count worker needed',
    );
    return '$workEn · $_temp0';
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
  String get acceptedTitle => 'सेव हो गया. किसान को ऐप में दिखेगा.';

  @override
  String get acceptedSub => 'Saved. The farmer will see it in the app.';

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
    int c,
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
  String get sentTitle => 'सेव हो गया. पास के मज़दूरों को ऐप में दिखेगा.';

  @override
  String get sentSub => 'Sent · tap to see who accepted';

  @override
  String get speakPostNeed =>
      'मज़दूर बुलाएँ. पहले काम चुनें. फिर कितने मज़दूर, कौन सा दिन और रोज़ कितना पैसा. आखिर में भेजें दबाएँ.';

  @override
  String get previewTitle => 'स्क्रीन पूर्वावलोकन';

  @override
  String get previewSub => 'Demo data · for testing only';

  @override
  String get cancelWork => 'काम रद्द करें';

  @override
  String get cancelWorkSub => 'Cancel plan';

  @override
  String get goBack => 'वापस जाएँ';

  @override
  String get goBackSub => 'Go back';

  @override
  String get callHelpCentre => 'मदद केंद्र को कॉल करें';

  @override
  String get recordOptional => 'बोलकर बताएँ (वैकल्पिक)';

  @override
  String get recordedAgain => 'आवाज़ रिकॉर्ड हुई ✓ (फिर से)';

  @override
  String get recordingNow => 'रिकॉर्डिंग चालू… रोकने के लिए दबाएँ';

  @override
  String kmShort(String km) {
    return '$km कि.मी.';
  }

  @override
  String jobsDone(String n) {
    return '$n काम';
  }

  @override
  String workerN(String n) {
    return 'मज़दूर $n';
  }

  @override
  String get callAria => 'कॉल करें';

  @override
  String get myProfile => 'मेरी जानकारी';

  @override
  String get responsesTitle => 'कौन आ रहा है?';

  @override
  String confirmedOf(String done, String need) {
    return '$need में से $done पक्के';
  }

  @override
  String get bidEndsIn => 'बोली बंद होगी';

  @override
  String durationHM(String h, String m) {
    return '$h घंटे $m मि.';
  }

  @override
  String tabAccepted(String n) {
    return 'स्वीकार ($n)';
  }

  @override
  String tabBids(String n) {
    return 'बोली ($n)';
  }

  @override
  String get asked => 'माँगा';

  @override
  String get noBids => 'अभी कोई बोली नहीं';

  @override
  String get noOneYet =>
      'अभी किसी ने स्वीकार नहीं किया. पास के मज़दूरों को आपका काम ऐप में दिखता है.';

  @override
  String newAccept(String name) {
    return '$name ने काम स्वीकार किया';
  }

  @override
  String get newAcceptSub => 'New worker accepted your work';

  @override
  String bidAccepted(String name) {
    return '$name की बोली मंज़ूर';
  }

  @override
  String get acceptBid => 'बोली मंज़ूर';

  @override
  String get rejectBid => 'बोली नामंज़ूर';

  @override
  String get startWork => 'काम शुरू करें';

  @override
  String get startWorkSub => 'Start · show code';

  @override
  String get changeRate => 'दर / समय बदलें';

  @override
  String get changeRateSub => 'Change price or time';

  @override
  String speakResponses(String done, String need) {
    return '$need में से $done मज़दूरों ने काम स्वीकार किया. मज़दूर खेत पहुँचें तो काम शुरू करें दबाएँ और उन्हें कोड बताएँ.';
  }

  @override
  String get cancelTitle => 'काम रद्द करें';

  @override
  String get cancelSub => 'Cancel or reject this work';

  @override
  String get pickReason => 'कारण चुनें';

  @override
  String get pickReasonSub => 'Pick a reason';

  @override
  String get rwHome => 'घर का काम';

  @override
  String get rwHomeSub => 'Personal / family work';

  @override
  String get rwIll => 'तबीयत ठीक नहीं';

  @override
  String get rwIllSub => 'Not feeling well';

  @override
  String get rwOther => 'दूसरा काम मिला';

  @override
  String get rwOtherSub => 'Got other work';

  @override
  String get rwTransport => 'जाने का साधन नहीं';

  @override
  String get rwTransportSub => 'No transport';

  @override
  String get rfPlan => 'योजना बदली';

  @override
  String get rfPlanSub => 'Plan changed';

  @override
  String get rfRain => 'बारिश / मौसम';

  @override
  String get rfRainSub => 'Rain / weather';

  @override
  String get rfHave => 'मज़दूर मिल गए';

  @override
  String get rfHaveSub => 'Already have workers';

  @override
  String get rfCrop => 'फसल तैयार नहीं';

  @override
  String get rfCropSub => 'Crop not ready';

  @override
  String ruleWorkerFree(String h) {
    return 'काम से $h घंटे पहले रद्द करने पर कोई दंड नहीं.';
  }

  @override
  String ruleWorkerFreeSub(String h) {
    return 'No penalty if you cancel $h+ hours before work starts.';
  }

  @override
  String ruleWorkerLate(String h, String n) {
    return 'काम शुरू होने में $h घंटे से कम हैं — अभी रद्द करने पर $n गलती लगेगी.';
  }

  @override
  String ruleWorkerLateSub(String h, String n) {
    return 'Less than $h hours left: cancelling now gives $n strike.';
  }

  @override
  String get ruleFarmer =>
      'रद्द करने पर, स्वीकार करने वाले मज़दूरों को ऐप में दिखेगा.';

  @override
  String get ruleFarmerSub =>
      'If you cancel, the workers who accepted will see it in the app.';

  @override
  String get cancelBtn => 'रद्द करें';

  @override
  String get cancelledToldFarmer =>
      'रद्द हुआ. किसान को \'कौन आ रहा है\' में दिखेगा.';

  @override
  String get cancelledToldWorkers => 'रद्द हुआ. मज़दूरों को ऐप में दिखेगा.';

  @override
  String get cancelledSub =>
      'Cancelled. The other side will see it in the app.';

  @override
  String strikeAdded(String n) {
    return '$n गलती दर्ज';
  }

  @override
  String rateLine(String place, String rate) {
    return '$rate/दिन · $place';
  }

  @override
  String get speakCancel =>
      'काम रद्द करें. एक कारण चुनें, फिर लाल रद्द करें बटन दबाएँ. दूसरी तरफ़ को ऐप में दिखेगा.';

  @override
  String get noShowWarnTitle => 'ध्यान दें!';

  @override
  String get noShowWarnSub => 'Warning: you missed work';

  @override
  String noShowBlockedTitle(String days) {
    return 'खाता $days दिन बंद';
  }

  @override
  String noShowBlockedSub(String days) {
    return 'Account blocked for $days days';
  }

  @override
  String noShowWarnBody(String days, String max, String n) {
    return 'आप $n कामों पर बिना बताए नहीं आए. $max गलतियाँ होने पर $days दिन ऐप बंद रहेगा.';
  }

  @override
  String noShowWarnBodySub(String days, String max, String n) {
    return 'You did not come to $n jobs without telling. At $max strikes the app is blocked for $days days.';
  }

  @override
  String noShowBlockedBody(String date, String n) {
    return 'आप $n बार बिना बताए नहीं आए. $date को ऐप फिर से शुरू होगा.';
  }

  @override
  String noShowBlockedBodySub(String date, String n) {
    return 'You missed $n jobs without telling. The app opens again on $date.';
  }

  @override
  String strikesLine(String max, String n) {
    return '$n / $max गलतियाँ';
  }

  @override
  String get rules => 'नियम';

  @override
  String get rulesSub => 'Rules';

  @override
  String rule1(String h) {
    return 'नहीं आ सकते तो $h घंटे पहले रद्द करें — कोई दंड नहीं.';
  }

  @override
  String rule1Sub(String h) {
    return 'Cancel $h+ hours before: no strike.';
  }

  @override
  String rule2(String days, String max) {
    return 'बिना बताए न आने पर 1 गलती. $max गलतियाँ = $days दिन बंद.';
  }

  @override
  String rule2Sub(String days, String max) {
    return 'No-show without telling = 1 strike. $max strikes = $days-day block.';
  }

  @override
  String rule3(String d) {
    return '$d दिन समय पर आने से एक गलती माफ़.';
  }

  @override
  String rule3Sub(String d) {
    return '$d days of showing up clears one strike.';
  }

  @override
  String get understand => 'समझ में आया';

  @override
  String get understandSub => 'I understand';

  @override
  String get mistakeCall => 'गलती हुई? मदद कॉल करें';

  @override
  String speakNoShowWarn(String h, String n) {
    return 'ध्यान दें. आप $n कामों पर बिना बताए नहीं आए. नहीं आ सकते तो $h घंटे पहले रद्द करें. तब कोई दंड नहीं.';
  }

  @override
  String speakNoShowBlocked(String date) {
    return 'आपका खाता बंद है. $date को ऐप फिर शुरू होगा. गलती हुई हो तो मदद कॉल करें.';
  }

  @override
  String get reviewTitle => 'काम कैसा रहा?';

  @override
  String get reviewSub => 'Rate after work · 10 seconds';

  @override
  String rateWho(String name) {
    return '$name को रेटिंग दें';
  }

  @override
  String get faceGood => 'अच्छा';

  @override
  String get faceOk => 'ठीक';

  @override
  String get faceBad => 'खराब';

  @override
  String get whatGood => 'क्या अच्छा था?';

  @override
  String get whatBad => 'क्या गलत हुआ?';

  @override
  String get tapAllSub => 'Tap all that fit';

  @override
  String get pickFace => 'ऊपर एक चेहरा चुनें';

  @override
  String get tagFwGood1 => 'समय पर हाज़िर';

  @override
  String get tagFwGood2 => 'अच्छा काम';

  @override
  String get tagFwGood3 => 'मेहनती';

  @override
  String get tagFwGood4 => 'फिर बुलाएँगे';

  @override
  String get tagFwBad1 => 'देर से हाज़िर';

  @override
  String get tagFwBad2 => 'काम अधूरा';

  @override
  String get tagFwBad3 => 'जल्दी चले गए';

  @override
  String get tagFwBad4 => 'बर्ताव खराब';

  @override
  String get tagWfGood1 => 'पैसे समय पर';

  @override
  String get tagWfGood2 => 'अच्छा बर्ताव';

  @override
  String get tagWfGood3 => 'पानी / छाया थी';

  @override
  String get tagWfGood4 => 'जो बताया वही काम';

  @override
  String get tagWfBad1 => 'पैसे देर से';

  @override
  String get tagWfBad2 => 'पैसे कम दिए';

  @override
  String get tagWfBad3 => 'ज़्यादा काम करवाया';

  @override
  String get tagWfBad4 => 'बर्ताव खराब';

  @override
  String get bigProblem => 'बड़ी समस्या? शिकायत दर्ज करें →';

  @override
  String get thanks => 'धन्यवाद!';

  @override
  String get thanksSub => 'Shown after both sides rate';

  @override
  String get ratingHiddenNote =>
      'दोनों के रेटिंग देने के बाद ही दिखेगी — कोई बदला नहीं ले सकता.';

  @override
  String get ratingHiddenNoteSub => 'Ratings show only after both sides rate.';

  @override
  String get appHelpLink => 'ऐप के बारे में सुझाव / मदद';

  @override
  String get speakReview =>
      'काम कैसा रहा? एक चेहरा दबाएँ: अच्छा, ठीक या खराब. फिर जो सही लगे वह दबाएँ और भेजें दबाएँ.';

  @override
  String get helpTitle => 'मदद और शिकायत';

  @override
  String get helpSub => 'Help, complaint or idea';

  @override
  String danger(String num) {
    return 'खतरा है? तुरंत $num पर कॉल करें';
  }

  @override
  String dangerSub(String num) {
    return 'In danger now? Call $num';
  }

  @override
  String get whatHappened => 'क्या हुआ?';

  @override
  String get whatHappenedSub => 'Pick one';

  @override
  String get cPay => 'पैसे नहीं मिले';

  @override
  String get cPaySub => 'Not paid / paid less';

  @override
  String get cBehave => 'बुरा बर्ताव';

  @override
  String get cBehaveSub => 'Misbehaviour / unsafe';

  @override
  String get cApp => 'ऐप नहीं चल रहा';

  @override
  String get cAppSub => 'App problem';

  @override
  String get cIdea => 'नया सुझाव';

  @override
  String get cIdeaSub => 'Idea to improve';

  @override
  String get speakWords => 'बोलकर बताएँ';

  @override
  String get speakWordsSub => 'Tell us in your own words';

  @override
  String get recordedTick => 'आवाज़ रिकॉर्ड हुई ✓';

  @override
  String get recordedTickSub => 'Recorded · tap to record again';

  @override
  String get myComplaints => 'मेरी शिकायतें';

  @override
  String get myComplaintsSub => 'Status';

  @override
  String get statusNew => 'मिली';

  @override
  String get statusOpen => 'जाँच जारी';

  @override
  String get statusDone => 'हल हुई';

  @override
  String complaintReceived(String h) {
    return 'मिल गई · $h घंटे में कॉल आएगा';
  }

  @override
  String complaintReceivedSub(String h) {
    return 'Received · we will call you within $h hours';
  }

  @override
  String get noComplaints => 'अभी कोई शिकायत नहीं';

  @override
  String daysAgo(String n) {
    return '$n दिन पहले';
  }

  @override
  String speakHelp(String num) {
    return 'मदद और शिकायत. खतरा हो तो लाल बटन दबाकर $num पर कॉल करें. नहीं तो क्या हुआ चुनें, बोलकर बताएँ और भेजें दबाएँ.';
  }

  @override
  String get startTitle => 'काम शुरू करें';

  @override
  String get startSub => 'Start work · show this code';

  @override
  String get atFarm => 'आप खेत पर हैं ✓';

  @override
  String atFarmSub(String work) {
    return 'GPS: inside your farm area · $work';
  }

  @override
  String get notAtFarm => 'आप खेत पर नहीं हैं';

  @override
  String notAtFarmSub(String m) {
    return 'GPS: $m m from your farm pin';
  }

  @override
  String get tellCode => 'मज़दूर को यह कोड बताएँ';

  @override
  String get tellCodeSub => 'Tell this code to each worker';

  @override
  String codeChanges(String min) {
    return 'कोड हर $min मिनट में बदलता है';
  }

  @override
  String codeChangesSub(String min) {
    return 'Changes every $min min';
  }

  @override
  String get newCode => 'नया कोड';

  @override
  String get seeAttendance => 'हाज़िरी देखें';

  @override
  String seeAttendanceSub(String n, int c) {
    String _temp0 = intl.Intl.pluralLogic(
      c,
      locale: localeName,
      other: '$n workers checked in',
      one: '$n worker checked in',
    );
    return '$_temp0 · see list';
  }

  @override
  String speakStartCode(String code, String min) {
    return 'हर मज़दूर को यह कोड बताएँ: $code. कोड हर $min मिनट में बदलता है.';
  }

  @override
  String get checkInTitle => 'हाज़िरी लगाएँ';

  @override
  String get checkInSub => 'Check in at the farm';

  @override
  String get nearFarm => 'खेत के पास हैं ✓';

  @override
  String nearFarmDist(String m) {
    return '$m मी. दूर · GPS सही';
  }

  @override
  String get nearFarmSub => 'Within the farm area · works without internet';

  @override
  String get farFromFarm => 'आप खेत से दूर हैं';

  @override
  String farFromFarmSub(String limit, String m) {
    return 'खेत के $limit मी. के अंदर आएँ (अभी $m मी.)';
  }

  @override
  String get mockGps => 'नकली GPS ऐप मिला. हाज़िरी के लिए उसे बंद करें.';

  @override
  String get mockGpsSub => 'Fake GPS app found. Turn it off to check in.';

  @override
  String get enterCode => 'किसान का बताया कोड डालें';

  @override
  String get enterCodeSub => 'Enter the code the farmer tells you';

  @override
  String get wrongCode => 'कोड गलत — फिर से पूछें';

  @override
  String get wrongCodeSub => 'Wrong code, ask again';

  @override
  String get checkedIn => 'हाज़िरी लग गई!';

  @override
  String get checkedInSub => 'Checked in · time and place saved';

  @override
  String get farmerWillEnd => 'काम खत्म होने पर किसान \"काम खत्म\" दबाएगा';

  @override
  String get savedOffline => 'इंटरनेट नहीं — फ़ोन में सहेजा, बाद में भेजेंगे';

  @override
  String get deleteKey => 'मिटाएँ';

  @override
  String get speakCheckIn =>
      'हाज़िरी लगाएँ. किसान से कोड पूछें और अंक दबाकर डालें.';

  @override
  String get attendTitle => 'आज की हाज़िरी';

  @override
  String attendSub(String work) {
    return 'Attendance · $work';
  }

  @override
  String get tagCode => 'कोड';

  @override
  String get tagVehicle => 'गाड़ी';

  @override
  String get tagYou => 'आप';

  @override
  String get tagNo => 'नहीं';

  @override
  String howCode(String t) {
    return 'हाज़िर $t · GPS ✓';
  }

  @override
  String howVehicle(String t) {
    return 'गाड़ी से आए $t';
  }

  @override
  String howManual(String t) {
    return 'आपने हाज़िर किया $t · GPS ✓';
  }

  @override
  String get howAbsent => 'अभी नहीं आए · Not here yet';

  @override
  String get legendCode => 'कोड = worker entered your code';

  @override
  String get legendVehicle => 'गाड़ी = driver ticked pickup';

  @override
  String get legendYou =>
      'आप = you marked (no smartphone) · tap a row to change';

  @override
  String get confirmAttend => 'हाज़िरी पक्की करें';

  @override
  String attendLocked(String n) {
    return 'हाज़िरी पक्की · $n हाज़िर';
  }

  @override
  String absentLine(String min, String names) {
    return '$names नहीं आए → $min मिनट बाद नो-शो दर्ज';
  }

  @override
  String get allHere => 'सब हाज़िर · Everyone is here';

  @override
  String get workFinished => 'काम खत्म';

  @override
  String speakAttend(String n, String need) {
    return 'आज की हाज़िरी. $need में से $n मज़दूर हाज़िर हैं. बिना फ़ोन वाले मज़दूर को हाज़िर करने के लिए नाम दबाएँ. फिर हाज़िरी पक्की करें दबाएँ.';
  }

  @override
  String get receiptTitle => 'काम खत्म';

  @override
  String get receiptSub => 'Work finished · check and confirm';

  @override
  String get startWord => 'शुरुआत · Start';

  @override
  String get endWord => 'अंत · End';

  @override
  String get startProof => 'कोड ✓ GPS ✓';

  @override
  String get endProof => 'किसान ✓ GPS ✓';

  @override
  String get totalTime => 'कुल समय';

  @override
  String get placeWord => 'जगह';

  @override
  String get farmWord => 'खेत';

  @override
  String get toGet => 'मिलेगा';

  @override
  String get isCorrect => 'क्या यह सही है?';

  @override
  String get isCorrectSub => 'Is this correct?';

  @override
  String get correct => 'सही';

  @override
  String get wrong => 'गलत';

  @override
  String autoAccept(String h) {
    return '$h घंटे में जवाब न देने पर सही माना जाएगा.';
  }

  @override
  String autoAcceptSub(String h) {
    return 'No answer in $h hours = accepted.';
  }

  @override
  String get whatWrong => 'क्या गलत है?';

  @override
  String get whatWrongSub => 'What is wrong?';

  @override
  String get dTime => 'समय गलत';

  @override
  String get dPay => 'पैसे कम';

  @override
  String get dWork => 'काम ज़्यादा';

  @override
  String get sendComplaint => 'शिकायत भेजें';

  @override
  String get disputeFiled => 'शिकायत दर्ज · टीम दोनों को कॉल करेगी';

  @override
  String get disputeFiledSub =>
      'We compare the saved GPS times and code check-in, then decide fairly.';

  @override
  String get receiptSent => 'रसीद सेव हो गई. वह ऐप में है.';

  @override
  String get receiptSentSub => 'Receipt saved. It is in the app.';

  @override
  String smsText(
    String amount,
    String end,
    String no,
    String place,
    String start,
    String work,
  ) {
    return 'काम मित्र रसीद: $work, $place. $start से $end. मज़दूरी $amount. रसीद क्र. $no';
  }

  @override
  String get giveRating => 'रेटिंग दें →';

  @override
  String speakReceipt(String amount, String hours) {
    return 'काम खत्म. आपने $hours काम किया. आपको $amount रुपये मिलेंगे. सही हो तो सही दबाएँ. नहीं तो गलत दबाएँ.';
  }

  @override
  String get loginTitle => 'आपका मोबाइल नंबर';

  @override
  String get loginSub => 'We will send a code by SMS';

  @override
  String get sendCode => 'कोड भेजें';

  @override
  String get otpTitle => 'SMS वाला कोड डालें';

  @override
  String otpSub(String phone) {
    return 'Code sent to $phone';
  }

  @override
  String get otpWrong => 'कोड गलत — फिर से डालें';

  @override
  String get resend => 'फिर भेजें';

  @override
  String resendIn(String s) {
    return '$s सेकंड बाद फिर भेज सकते हैं';
  }

  @override
  String get changeNumber => 'नंबर बदलें';

  @override
  String get speakLogin =>
      'अंक दबाकर अपना मोबाइल नंबर डालें, फिर कोड भेजें दबाएँ.';

  @override
  String get speakOtp => 'हमने SMS से कोड भेजा है. अंक दबाकर वह कोड डालें.';

  @override
  String get signupTitle => 'आपकी जानकारी';

  @override
  String get signupSub => 'About you';

  @override
  String get yourName => 'आपका नाम';

  @override
  String get yourNameSub => 'Your name';

  @override
  String get yourVillage => 'आपका गाँव';

  @override
  String get yourVillageSub => 'Your village';

  @override
  String get consentMain =>
      'मेरा नंबर, नाम और गाँव काम मिलाने के लिए इस्तेमाल करने की मेरी सहमति है.';

  @override
  String get consentMore =>
      'स्थान सिर्फ़ हाज़िरी, काम खत्म होने और गाड़ी चलते समय ही लिया जाता है. कभी भी जानकारी हटा सकते हैं.';

  @override
  String get consentMoreSub =>
      'Location only at check-in, check-out and rides. Delete your data any time.';

  @override
  String get continueBtn => 'आगे';

  @override
  String get speakSignup =>
      'अपना नाम और गाँव बताएँ. फिर सहमति का बॉक्स दबाएँ और आगे दबाएँ.';

  @override
  String get profileTitle => 'मेरी जानकारी';

  @override
  String get profileSub => 'Profile and settings';

  @override
  String get languageLabel => 'भाषा';

  @override
  String get myWorkTypes => 'मेरे काम';

  @override
  String get eshramTitle => 'ई-श्रम कार्ड नंबर (UAN)';

  @override
  String get eshramScreenTitle => 'ई-श्रम नंबर';

  @override
  String get eshramSub => 'UAN · optional · from your e-Shram card';

  @override
  String get eshramWhy => 'आगे ई-श्रम योजना का लाभ लेने में मदद होगी.';

  @override
  String get eshramNotAadhaar => 'यह आधार नंबर नहीं है. आधार नंबर न डालें.';

  @override
  String get eshramNotAadhaarSub =>
      'This is NOT your Aadhaar number. Do not enter Aadhaar.';

  @override
  String get eshramLooksAadhaar =>
      'यह नंबर आधार जैसा दिखता है. कृपया ई-श्रम कार्ड देखकर जाँचें.';

  @override
  String get eshramLooksAadhaarSub =>
      'This looks like an Aadhaar number. Check your e-Shram card.';

  @override
  String get eshramConfirm => 'हाँ, यह ई-श्रम कार्ड का नंबर है';

  @override
  String get eshram12 => 'सभी 12 अंक डालें';

  @override
  String get addBtn => 'जोड़ें';

  @override
  String get changeBtn => 'बदलें';

  @override
  String get removeBtn => 'हटाएँ';

  @override
  String get saveBtn => 'सहेजें';

  @override
  String get notAdded => 'नहीं जोड़ा';

  @override
  String get deleteAccount => 'मेरा खाता और जानकारी हटाएँ';

  @override
  String get deleteAccountSub => 'Delete my account and data';

  @override
  String get deleteConfirm => 'पक्का? यह वापस नहीं होगा.';

  @override
  String get deleteYes => 'हाँ, हटाएँ';

  @override
  String get logout => 'लॉग आउट';

  @override
  String get speakProfile =>
      'आपकी जानकारी. यहाँ भाषा, अपने काम बदल सकते हैं, ई-श्रम कार्ड नंबर जोड़ सकते हैं या खाता हटा सकते हैं.';

  @override
  String get speakEshram =>
      'ई-श्रम कार्ड का 12 अंकों का नंबर डालें. आधार नंबर न डालें.';

  @override
  String get tooManyTries =>
      'कई बार गलत कोड. किसान से आपको हाज़िर करने को कहें.';

  @override
  String get demoOtpHint => 'टेस्ट वर्शन: कोई भी कोड चलेगा';

  @override
  String get nameHint => 'लिखें या किसी मददगार से लिखवाएँ';

  @override
  String get consentNeeded => 'आगे बढ़ने के लिए बॉक्स दबाएँ';

  @override
  String get eshramSaved => 'ई-श्रम नंबर सहेजा गया';

  @override
  String get accountDeleted => 'आपका खाता और जानकारी हटा दी गई';

  @override
  String get errNetwork => 'इंटरनेट नहीं है. फिर से कोशिश करें.';

  @override
  String get errNetworkSub => 'No internet. Try again.';

  @override
  String get errBlocked => 'आपका खाता अभी बंद है';

  @override
  String get errBlockedSub => 'Your account is blocked for now';

  @override
  String get errJobFull => 'इस काम के लिए मज़दूर पूरे हो गए';

  @override
  String get errJobFullSub => 'This work already has enough workers';

  @override
  String get errJobClosed => 'यह काम बंद हो गया है';

  @override
  String get errJobClosedSub => 'This work is closed';

  @override
  String get errLimits => 'अंक जाँचें';

  @override
  String get errLimitsSub => 'Please check the numbers';

  @override
  String get errTimePassed => 'यह समय निकल गया. बाद का समय या दूसरा दिन चुनें.';

  @override
  String get errTimePassedSub =>
      'That time has passed. Choose a later time or another day.';

  @override
  String errTooEarlyStart(String h) {
    return 'अभी जल्दी है. काम के $h घंटे पहले से शुरू कर सकते हैं.';
  }

  @override
  String errTooEarlyStartSub(String h) {
    return 'Too early. You can start $h hours before the work time.';
  }

  @override
  String get errNotYours => 'यह आपका काम नहीं है';

  @override
  String get errNotYoursSub => 'This is not your work';

  @override
  String get errGeneric => 'कुछ गलत हुआ. फिर से कोशिश करें.';

  @override
  String get errGenericSub => 'Something went wrong. Try again.';

  @override
  String get errNeedLocation => 'खेत तय करने के लिए लोकेशन (GPS) चालू करें';

  @override
  String get errNeedLocationSub => 'Turn on location so we can mark your farm';

  @override
  String get gpsOff => 'लोकेशन (GPS) बंद है';

  @override
  String get gpsOffSub => 'Turn it on, then press Try again';

  @override
  String get tryAgain => 'फिर से कोशिश करें';

  @override
  String get gpsWeak => 'GPS कमज़ोर है. खुली जगह जाकर फिर कोशिश करें.';

  @override
  String get gpsWeakSub => 'GPS is weak. Step into the open and try again.';

  @override
  String checkinTooEarly(String h) {
    return 'काम के $h घंटे पहले हाज़िरी शुरू होती है';
  }

  @override
  String checkinTooEarlySub(String h) {
    return 'Check-in opens $h hours before work';
  }

  @override
  String get checkinTooLate =>
      'हाज़िरी का समय निकल गया. किसान से हाज़िर करने को कहें.';

  @override
  String get checkinTooLateSub =>
      'Too late to check in. Ask the farmer to mark you.';

  @override
  String get noWorkFarmer => 'आपने अभी मज़दूर नहीं माँगे';

  @override
  String get noWorkFarmerSub => 'Press below to ask for workers';

  @override
  String get noWorkWorker => 'अभी आपका कोई स्वीकार किया काम नहीं है';

  @override
  String get noWorkWorkerSub => 'Work alerts will come on your phone';

  @override
  String get noJobsNear => 'आस-पास अभी नया काम नहीं है';

  @override
  String get noJobsNearSub => 'Look again later';

  @override
  String rateLowered(String rate) {
    return 'किसान ने रेट $rate कर दिया. क्या फिर भी आएँगे?';
  }

  @override
  String rateLoweredSub(String rate) {
    return 'The farmer lowered the rate to $rate. Will you still come?';
  }

  @override
  String get stillComing => 'हाँ, मंज़ूर है';

  @override
  String get receiptNotYet => 'किसान ने अभी काम खत्म नहीं किया';

  @override
  String get receiptNotYetSub => 'The farmer has not finished the work yet';

  @override
  String get allRated => 'सारी रेटिंग दे दी. धन्यवाद!';

  @override
  String get otpSendFailed => 'कोड नहीं भेज सके. फिर से कोशिश करें.';

  @override
  String get micSpeak => 'बोलकर लिखें';

  @override
  String get micStop => 'सुनना बंद करें';

  @override
  String get listening => 'सुन रहा है… अब बोलिए';

  @override
  String get voiceUnavailable => 'यहाँ बोलकर नहीं लिख सकते. कृपया टाइप करें.';

  @override
  String get voiceUnavailableSub =>
      'Speaking is not available here. Please type.';

  @override
  String get grpFarm => 'खेती के काम';

  @override
  String get grpFarmSub => 'Farm work';

  @override
  String get grpDriving => 'गाड़ी चलाना';

  @override
  String get grpDrivingSub => 'Driving';

  @override
  String get grpBuilding => 'निर्माण और मज़दूरी';

  @override
  String get grpBuildingSub => 'Building and labour';

  @override
  String get grpHomeShop => 'घर और दुकान';

  @override
  String get grpHomeShopSub => 'Home and shop';

  @override
  String get grpOther => 'कुछ और';

  @override
  String get grpOtherSub => 'Type the work in your own words';

  @override
  String get moreWork => 'और काम';

  @override
  String get pickWorkTitle => 'काम का प्रकार चुनें';

  @override
  String get pickWorkSub => 'Tap one, or search';

  @override
  String get searchWorkHint => 'काम खोजें…';

  @override
  String get noWorkFound => 'ऐसा काम नहीं मिला. नीचे “अन्य काम” चुनें.';

  @override
  String get otherWhat => 'कौन सा काम?';

  @override
  String get otherWhatSub => 'What work?';

  @override
  String get otherWhatHint => 'जैसे बाड़ की मरम्मत';

  @override
  String get otherDetails => 'थोड़ी जानकारी (चाहें तो)';

  @override
  String get otherDetailsSub => 'A few details (optional)';

  @override
  String get otherDetailsHint => 'जैसे साथ में हथौड़ा लाएँ';

  @override
  String get otherNeedTitle => 'कौन सा काम है, लिखें या बोलें';

  @override
  String get changeWork => 'बदलें';

  @override
  String get villageSearchHint => 'गाँव का नाम लिखें या बोलें';

  @override
  String get villageNotFound => 'गाँव सूची में नहीं है?';

  @override
  String villageUseTyped(String name) {
    return '“$name” मेरा गाँव है';
  }

  @override
  String get villageChange => 'गाँव बदलें';

  @override
  String get villageNoMatch =>
      'गाँव नहीं मिला. नाम जाँचें या लिखा हुआ नाम इस्तेमाल करें.';

  @override
  String get voiceThinking => 'आपने क्या कहा, समझ रहे हैं…';

  @override
  String get voiceLimit => 'आज का बोलकर लिखना ख़त्म. कृपया टाइप करें.';

  @override
  String get voiceLimitSub => 'Speaking is used up for today. Please type.';

  @override
  String get voiceNoSpeech => 'कुछ सुनाई नहीं दिया. माइक दबाकर फिर बोलें.';

  @override
  String get voiceNoSpeechSub =>
      'Could not hear you. Tap the mic and speak again.';

  @override
  String get voiceNetwork => 'अभी इंटरनेट नहीं है. कृपया टाइप करें.';

  @override
  String get voiceNetworkSub => 'No internet right now. Please type.';

  @override
  String get voiceConsentTitle => 'टाइप करने की जगह बोलें?';

  @override
  String get voiceConsentTitleSub => 'Speak instead of typing?';

  @override
  String get voiceConsentBody =>
      'आपकी आवाज़ सिर्फ़ शब्दों में बदलने के लिए Sarvam AI नाम की भारतीय कंपनी को भेजी जाती है. काम मित्र आपकी आवाज़ नहीं रखता. आगे बढ़ने से पहले शब्द जाँच लें.';

  @override
  String get voiceConsentBodySub =>
      'Your voice goes to Sarvam AI (India) only to turn it into words. We do not keep it.';

  @override
  String get voiceConsentYes => 'हाँ, बोलूँगा';

  @override
  String get voiceConsentNo => 'नहीं, टाइप करूँगा';

  @override
  String get savedOnPhone =>
      'इंटरनेट नहीं है. फ़ोन में सेव किया; सिग्नल आने पर अपने-आप भेजा जाएगा.';

  @override
  String get savedOnPhoneSub =>
      'No internet. Saved on the phone; sent by itself when the signal comes.';

  @override
  String waitingToSend(String count) {
    return '$count भेजना बाकी. फ़ोन चालू रखें; फिर से दबाने की ज़रूरत नहीं.';
  }

  @override
  String waitingToSendSub(String count) {
    return '$count waiting to be sent. No need to press again.';
  }

  @override
  String get checkInSaved => 'हाज़िरी फ़ोन में सेव हुई';

  @override
  String get checkInSavedSub => 'Check-in saved on the phone';

  @override
  String get finishSaved => 'काम ख़त्म. सिग्नल आने पर मज़दूरों को रसीद जाएगी.';

  @override
  String get finishSavedSub =>
      'Work finished. Receipts go out when the signal comes.';

  @override
  String get errSmsNotReady => 'इस नंबर के लिए SMS कोड अभी चालू नहीं हुए हैं.';

  @override
  String get errSmsNotReadySub =>
      'SMS codes are not switched on for this number yet.';

  @override
  String get errTooManyCodes =>
      'बहुत बार कोड माँगा. कुछ मिनट रुककर फिर कोशिश करें.';

  @override
  String get errTooManyCodesSub =>
      'Too many codes asked for. Wait a few minutes.';

  @override
  String get homeMyWork => 'मेरे काम';

  @override
  String get homeMyWorkSub => 'My work';

  @override
  String get homeMyPosts => 'मेरे दिए काम';

  @override
  String get homeMyPostsSub => 'Work I gave';

  @override
  String get myWorkSub => 'My work';

  @override
  String get myPostsSub => 'Work I gave';

  @override
  String get speakMyWork =>
      'मेरे काम. ऊपर पास के नए काम देखें. नीचे आपके स्वीकार किए काम हैं. हाज़िरी या रद्द करने के लिए काम पर दबाएँ.';

  @override
  String get speakMyPosts =>
      'मेरे दिए काम. हर काम पर कितने मज़दूर आ रहे हैं, दिखता है. कौन आ रहा है, काम शुरू करने या हाज़िरी के लिए काम पर दबाएँ.';

  @override
  String get seeNewWork => 'पास के नए काम देखें';

  @override
  String get seeNewWorkSub => 'See new work near you';

  @override
  String get acceptedHeading => 'आपके स्वीकार किए काम';

  @override
  String get acceptedHeadingSub => 'Work you accepted';

  @override
  String get noAccepted => 'आपने अभी कोई काम स्वीकार नहीं किया.';

  @override
  String get noAcceptedSub => 'No work accepted yet.';

  @override
  String get noPosted => 'आपने अभी मज़दूर नहीं बुलाए.';

  @override
  String get noPostedSub => 'You have not asked for workers yet.';

  @override
  String get askWorkers => 'मज़दूर बुलाएँ';

  @override
  String get stOpen => 'मज़दूरों का इंतज़ार';

  @override
  String get stFilled => 'सभी मज़दूर मिल गए';

  @override
  String get stStarted => 'काम चल रहा है';

  @override
  String get stFinished => 'काम ख़त्म';

  @override
  String get stCancelled => 'रद्द हुआ';

  @override
  String get stCheckedIn => 'आपकी हाज़िरी हो गई';

  @override
  String get stComing => 'आप जाने वाले हैं';

  @override
  String get seeReceipt => 'रसीद देखें';

  @override
  String get callFarmer => 'किसान को फ़ोन करें';

  @override
  String get nextWork => 'आपका अगला काम';

  @override
  String get nextWorkSub => 'Your next work';

  @override
  String get confirmPay => 'मज़दूरी जाँचें';

  @override
  String comingOf(String done, String need) {
    return '$need में से $done आ रहे हैं';
  }

  @override
  String placesLeft(String count, int c) {
    return '$count जगह बाकी';
  }

  @override
  String get nextJob => 'अगला काम';

  @override
  String get nextJobSub => 'Next work';

  @override
  String jobNumberOf(String n, String total) {
    return 'काम $n / $total';
  }

  @override
  String get showAllWork => 'सभी काम दिखाएँ';

  @override
  String get showAllWorkSub => 'Show all work';

  @override
  String get findingLocation => 'आपकी जगह ढूँढ रहे हैं…';

  @override
  String get findingLocationSub => 'Finding your location…';

  @override
  String get findingLocationHelp =>
      'खुली जगह में खड़े रहें. १० सेकंड लग सकते हैं.';

  @override
  String get findingLocationHelpSub =>
      'Stand in the open. This takes up to 10 seconds.';

  @override
  String get sending => 'भेज रहे हैं…';

  @override
  String get stepStartTime => 'कितने बजे?';

  @override
  String get stepStartTimeSub => 'Start time';

  @override
  String get complaintHint => 'क्या हुआ लिखें या बोलें (चाहें तो)';

  @override
  String aboutJob(String work, String when) {
    return 'इसके बारे में: $work, $when';
  }

  @override
  String get aboutJobSub => 'This is about my work';

  @override
  String get ratingNew => 'नया';

  @override
  String get logoutConfirm => 'लॉग आउट करें?';

  @override
  String get logoutConfirmSub => 'Log out?';

  @override
  String get logoutConfirmBody => 'फिर से लॉग इन करने के लिए SMS कोड लगेगा.';

  @override
  String get logoutYes => 'लॉग आउट';

  @override
  String get roleWorker => 'मज़दूर';

  @override
  String get roleEmployer => 'मालिक';

  @override
  String get roleContractor => 'ठेकेदार';

  @override
  String get groupWork => 'ग्रुप के लिए काम';

  @override
  String get groupWorkSub => 'Work for my group';

  @override
  String get groupMyWork => 'ग्रुप का काम';

  @override
  String get groupMyWorkSub => 'My group\'s work';

  @override
  String get speakHomeContractor =>
      'आप मज़दूरों का ग्रुप लेकर आते हैं. ग्रुप के लिए काम देखने के लिए हरा बटन दबाएँ. कितने लोग लाएँगे वह बताएँ.';

  @override
  String get howManyBring => 'कितने लोग लाएँगे?';

  @override
  String get howManyBringSub => 'How many people will you bring?';

  @override
  String get howManyCame => 'कितने लोग आए?';

  @override
  String get howManyCameSub => 'How many people came?';

  @override
  String get okWord => 'ठीक है';

  @override
  String groupOf(String n) {
    return '$n लोगों का ग्रुप';
  }

  @override
  String peopleCame(String came, String n) {
    return '$n में से $came आए';
  }

  @override
  String get speakHomeTabs => 'ऊपर चुनें: मज़दूर, मालिक या ठेकेदार.';

  @override
  String get speakHomeWorker =>
      'काम ढूँढने के लिए हरा बटन दबाएँ. उसके नीचे आपके लिए हुए काम दिखते हैं. शिकायत के लिए माइक वाला बटन दबाएँ. मदद के लिए काला बटन दबाएँ.';

  @override
  String get speakHomeEmployer =>
      'मज़दूर चाहिए तो नारंगी बटन दबाएँ. उसके नीचे आपके दिए हुए काम दिखते हैं. शिकायत के लिए माइक वाला बटन दबाएँ. मदद के लिए काला बटन दबाएँ.';

  @override
  String get rateTimerTitle => 'रेट और समय';

  @override
  String get rateTimerTitleSub => 'Price, bidding and time limit';

  @override
  String get rateStepPay => '१. रोज़ का रेट';

  @override
  String get rateStepPaySub => 'Pay per day';

  @override
  String rateWas(String rate) {
    return 'पहले $rate था';
  }

  @override
  String get rateLowerWarn =>
      'रेट कम करने पर, पहले हाँ कह चुके मज़दूरों से फिर पूछा जाएगा.';

  @override
  String get rateLowerWarnSub =>
      'Workers who already accepted will be asked again.';

  @override
  String get rateRaiseNote =>
      'रेट बढ़ाने पर आपका काम मज़दूरों को सबसे पहले दिखेगा.';

  @override
  String get rateRaiseNoteSub => 'Raising the pay puts your work first.';

  @override
  String get rateStepBids => '२. मज़दूरों को बोली लगाने दें?';

  @override
  String get rateStepBidsSub => 'Allow bids?';

  @override
  String get yesWord => 'हाँ';

  @override
  String get yesWordSub => 'Yes';

  @override
  String get noWord => 'नहीं';

  @override
  String get noWordSub => 'No';

  @override
  String get allowBidsNote =>
      'हाँ चुनने पर मज़दूर अपना रेट बता सकते हैं. आप मान या मना कर सकते हैं.';

  @override
  String get rateStepLimit => '३. कितनी देर खुला रखें?';

  @override
  String get rateStepLimitSub => 'Time limit';

  @override
  String limitHours(String n) {
    return '$n घंटे';
  }

  @override
  String get limitOneHour => '१ घंटा';

  @override
  String get limitMorning => 'कल सुबह तक';

  @override
  String get limitNote =>
      'समय ख़त्म होने पर बाकी बोलियाँ बंद होंगी. मज़दूर आपके रेट पर आ सकते हैं.';

  @override
  String get sendChanges => 'बदलाव भेजें';

  @override
  String get sendChangesSub => 'Send changes';

  @override
  String get changesSaved => 'बदलाव सेव हुए. मज़दूरों को ऐप में दिखेगा.';

  @override
  String get speakRateTimer =>
      'माइनस और प्लस बटन से रोज़ का रेट बदलें. मज़दूर अपना रेट बता सकें या नहीं, और कितनी देर, चुनें. फिर बदलाव भेजें दबाएँ.';

  @override
  String get askRate => 'अलग रेट बताएँ';

  @override
  String get askRateSub => 'Ask a different rate';

  @override
  String get askRateTitle => 'आपको रोज़ कितना रेट चाहिए?';

  @override
  String get askRateTitleSub => 'What pay do you want per day?';

  @override
  String bidSaved(String rate) {
    return 'आपने $rate बताया. मालिक को ऐप में दिखेगा.';
  }

  @override
  String bidWaiting(String rate) {
    return 'आपने $rate बताया · मालिक का जवाब बाकी';
  }

  @override
  String bidRefused(String rate, String pay) {
    return 'मालिक ने $rate नहीं माना. आप $pay पर आ सकते हैं.';
  }

  @override
  String bidsOpenTill(String time) {
    return 'बोली $time तक';
  }

  @override
  String payRaised(String old, String now) {
    return 'रेट बढ़ाया $old → $now';
  }

  @override
  String get mapTitle => 'आसपास का नक्शा';

  @override
  String get mapTitleSub => 'Nearby work and workers';

  @override
  String get mapTabWork => 'काम';

  @override
  String get mapTabWorkers => 'मज़दूर';

  @override
  String get mapTabVehicles => 'गाड़ियाँ';

  @override
  String get mapAll => 'सभी';

  @override
  String get mapDistance => 'दूरी';

  @override
  String mapKm(String n) {
    return '$n कि.मी.';
  }

  @override
  String mapJobsIn(String n, String km) {
    return '$km कि.मी. में $n काम';
  }

  @override
  String mapWorkersIn(String n, String km, int c) {
    return '$km कि.मी. में $n मज़दूर';
  }

  @override
  String get mapYourVillage => 'आपका गाँव';

  @override
  String get mapView => 'देखें';

  @override
  String get mapCallWorkers => 'बुलाएँ';

  @override
  String mapWorkersHere(String n, String place, int c) {
    return '$n मज़दूर · $place';
  }

  @override
  String get mapNothing => 'यहाँ कुछ नहीं. दूरी बढ़ाकर देखें.';

  @override
  String get mapNoVillage =>
      'नक्शा देखने के लिए प्रोफ़ाइल में अपना गाँव डालें.';

  @override
  String get mapVehiclesSoon => 'गाड़ियाँ जल्द ही नक्शे पर दिखेंगी.';

  @override
  String get homeMap => 'नक्शा';

  @override
  String get homeMapSub => 'Map';

  @override
  String get speakMap =>
      'नक्शे पर आपके गाँव के पास के काम और मज़दूर दिखते हैं. ऊपर काम या मज़दूर चुनें, फिर काम का प्रकार और दूरी. ज़्यादा देखने के लिए निशान पर दबाएँ.';

  @override
  String get driverTitle => 'चालक';

  @override
  String get driverTitleSub => 'Driver · today\'s trips';

  @override
  String get driverOnline => 'ऑनलाइन';

  @override
  String get driverOffline => 'ऑफलाइन';

  @override
  String get driverOfflineNote =>
      'आप ऑफलाइन हैं. बुकिंग पाने के लिए ऑनलाइन हों.';

  @override
  String get driverOfflineNoteSub =>
      'You are offline. Go online to get bookings.';

  @override
  String get newBooking => 'नई बुकिंग';

  @override
  String get newBookingSub => 'New booking';

  @override
  String bookingRoute(String n, String from, int c) {
    return '$n मज़दूर · $from → खेत';
  }

  @override
  String bookingDetails(String when, String km, String away) {
    return '$when · $km · आपसे $away';
  }

  @override
  String bookingDetailsShort(String when, String km) {
    return '$when · $km';
  }

  @override
  String get acceptRide => 'स्वीकारें';

  @override
  String get rideNo => 'नहीं';

  @override
  String get rideAccepted => 'फेरी स्वीकार की. किसान को ऐप में दिखेगा.';

  @override
  String get currentTrip => 'अभी की फेरी';

  @override
  String get currentTripSub => 'Current trip';

  @override
  String stopsDone(String done, String all) {
    return '$done / $all पड़ाव';
  }

  @override
  String stopWorkers(String n, int c) {
    return '$n मज़दूर';
  }

  @override
  String get stopDropAll => 'सबको उतारें';

  @override
  String get stopDropAllSub => 'Drop all';

  @override
  String get tickNote => 'मज़दूर बैठने पर टिक करें. किसान को ऐप में दिखेगा.';

  @override
  String get tickNoteSub => 'Tick when workers get in.';

  @override
  String tripDone(String fare) {
    return 'फेरी पूरी. आज की कमाई में ₹$fare जुड़े.';
  }

  @override
  String get noTrip => 'अभी कोई फेरी नहीं.';

  @override
  String get todayEarned => 'आज की कमाई';

  @override
  String get todayTrips => 'आज की फेरियाँ';

  @override
  String get showRoad => 'रास्ता दिखाएँ (GPS)';

  @override
  String get showRoadSub => 'Show the road';

  @override
  String get callBooker => 'किसान को कॉल';

  @override
  String get changeVehicle => 'मेरी गाड़ी बदलें';

  @override
  String get changeVehicleSub => 'Change my vehicle';

  @override
  String get vehicleTitle => 'मेरी गाड़ी';

  @override
  String get vehicleTitleSub => 'My vehicle';

  @override
  String get vehicleStepType => 'कौन सी गाड़ी?';

  @override
  String get vehicleStepTypeSub => 'Which vehicle?';

  @override
  String get vehicleAuto => 'ऑटो';

  @override
  String get vehiclePickup => 'पिकअप';

  @override
  String get vehicleTrolley => 'ट्रॉली';

  @override
  String vehicleSeatsUpTo(String n, int c) {
    return '$n लोगों तक';
  }

  @override
  String get vehicleStepSeats => 'कितने लोग बैठते हैं?';

  @override
  String get vehicleStepSeatsSub => 'How many people can sit?';

  @override
  String get vehicleStepNumber => 'गाड़ी नंबर';

  @override
  String get vehicleStepNumberSub => 'Vehicle number';

  @override
  String get vehicleNumberHint => 'MH 32 AB 1234';

  @override
  String get vehicleNumberWrong => 'नंबर जाँचें, जैसे MH 32 AB 1234.';

  @override
  String get vehicleStepRate => 'आपका रेट प्रति कि.मी.';

  @override
  String get vehicleStepRateSub => 'Your rate per km';

  @override
  String vehicleRateExample(String fare, String min) {
    return '१० कि.मी. फेरी: $fare (कम से कम $min)';
  }

  @override
  String get vehicleSave => 'गाड़ी सेव करें';

  @override
  String get vehicleSaveSub => 'Save vehicle';

  @override
  String get vehicleSaved => 'गाड़ी सेव हुई.';

  @override
  String perKm(String rate) {
    return '$rate / कि.मी.';
  }

  @override
  String get speakDriver =>
      'यह चालक की स्क्रीन है. ऊपर के बटन से ऑनलाइन या ऑफलाइन हों. नई बुकिंग स्वीकारें या नहीं कहें. फेरी में मज़दूर बैठें तो हर पड़ाव पर टिक करें. रास्ता दिखाएँ दबाने पर गूगल मैप खुलता है.';

  @override
  String get speakVehicle =>
      'अपनी गाड़ी की जानकारी दें: कौन सी गाड़ी, कितने लोग बैठते हैं, गाड़ी नंबर और प्रति किलोमीटर रेट. फिर गाड़ी सेव करें दबाएँ.';

  @override
  String get bookTitle => 'गाड़ी बुक करें';

  @override
  String get bookTitleSub => 'Book a vehicle for workers';

  @override
  String get bookStepVehicle => '१. कौन सी गाड़ी?';

  @override
  String get bookStepVehicleSub => 'Which vehicle?';

  @override
  String seatsN(String n) {
    return '$n सीट';
  }

  @override
  String get bookStepRoute => '२. कहाँ से — कहाँ?';

  @override
  String get bookStepRouteSub => 'From — to';

  @override
  String get bookPickupNote => 'पिकअप · मज़दूर यहाँ रुकते हैं';

  @override
  String get bookChange => 'बदलें';

  @override
  String get bookFarm => 'मेरा खेत';

  @override
  String bookFarmKm(String km) {
    return 'मेरा खेत · $km';
  }

  @override
  String get bookFarmNote => 'ड्रॉप · सब यहाँ उतरते हैं';

  @override
  String get bookStepDrivers => '३. पास के चालक';

  @override
  String get bookStepDriversSub => 'Nearby drivers';

  @override
  String driverMinutes(String rating, String min) {
    return '★ $rating · $min मिनट दूर';
  }

  @override
  String driverMinutesNew(String min) {
    return 'नया · $min मिनट दूर';
  }

  @override
  String get noDrivers =>
      'पास में इस गाड़ी का कोई चालक ऑनलाइन नहीं. दूसरी गाड़ी चुनें या थोड़ी देर बाद देखें.';

  @override
  String get bookPickupPick => 'मज़दूर किस गाँव में रुकेंगे वह चुनें';

  @override
  String bookButton(String fare) {
    return 'बुक करें · $fare';
  }

  @override
  String get bookDone => 'बुक हुआ. चालक को ऐप में दिखेगा.';

  @override
  String get bookNoJob =>
      'पहले काम डालें, फिर उन मज़दूरों के लिए गाड़ी बुक करें.';

  @override
  String get bookVehicleBtn => 'गाड़ी बुक करें';

  @override
  String get bookVehicleBtnSub => 'Book vehicle';

  @override
  String rideWaiting(String name) {
    return '$name के स्वीकार करने का इंतज़ार';
  }

  @override
  String rideConfirmed(String name, String vehicle) {
    return '$name आ रहे हैं · $vehicle';
  }

  @override
  String ridePickupAt(String time, String place) {
    return 'पिकअप $time · $place';
  }

  @override
  String rideDeclined(String name) {
    return '$name ने मना किया. दूसरा चालक बुक करें.';
  }

  @override
  String get rideCancel => 'गाड़ी रद्द करें';

  @override
  String get rideCancelled => 'गाड़ी रद्द हुई.';

  @override
  String get callDriver => 'चालक को कॉल';

  @override
  String rideForWorkers(String time, String place) {
    return 'गाड़ी: पिकअप $time · $place';
  }

  @override
  String get speakBook =>
      'अपने मज़दूरों के लिए गाड़ी बुक करें. पहले ऑटो, पिकअप या ट्रॉली चुनें. फिर मज़दूर जहाँ रुकेंगे वह गाँव देखें. फिर चालक चुनें; हर एक का किराया और कितने मिनट दूर है दिखता है. बुक करें दबाएँ.';

  @override
  String get trackTitle => 'गाड़ी आ रही है';

  @override
  String get trackTitleSub => 'Your ride to work · live GPS';

  @override
  String trackMinutes(String n) {
    return '$n मिनट में';
  }

  @override
  String trackMinutesSub(String n, String km) {
    return 'Arrives in $n min · $km';
  }

  @override
  String get trackNotYet => 'चालक अभी निकला नहीं';

  @override
  String trackToFarm(String n) {
    return 'खेत की ओर जा रहे हैं · $n मिनट';
  }

  @override
  String get trackYouHere => 'आप यहाँ';

  @override
  String get trackPickupHere => 'पिकअप';

  @override
  String get trackFarm => 'खेत';

  @override
  String trackSeats(String n, String all) {
    return '$all में से $n सीटें भरीं';
  }

  @override
  String trackPickupNote(String time, String place) {
    return 'पिकअप $time · $place';
  }

  @override
  String get trackPickupNoteSub => 'Be at the pickup point on time';

  @override
  String get atPickup => 'मैं पिकअप पर हूँ';

  @override
  String get atPickupSub => 'I\'m at pickup';

  @override
  String get atPickupSaved => 'सेव हुआ. चालक को दिखेगा कि आप रुके हैं.';

  @override
  String get atPickupDone => 'चालक को दिखता है कि आप रुके हैं.';

  @override
  String get trackNone => 'इस काम के लिए कोई गाड़ी नहीं आ रही.';

  @override
  String get trackVehicle => 'गाड़ी कहाँ है';

  @override
  String stopWaiting(String n) {
    return '$n रुके हैं';
  }

  @override
  String get speakTrack =>
      'इस स्क्रीन पर आपकी गाड़ी कहाँ है और पिकअप पर कितने मिनट में आएगी वह दिखता है. समय पर पिकअप पर पहुँचें. पहुँचने पर मैं पिकअप पर हूँ दबाएँ, ताकि चालक को पता चले.';

  @override
  String mapVehiclesIn(String n, String km) {
    return '$km कि.मी. में $n गाड़ियाँ ऑनलाइन';
  }

  @override
  String mapVehiclesHere(String n, String type, String place) {
    return '$n $type ऑनलाइन · $place';
  }

  @override
  String get mapBook => 'बुक करें';

  @override
  String get roleDriver => 'चालक';

  @override
  String get driverHuge => 'चालक स्क्रीन';

  @override
  String get driverHugeSub => 'Bookings, trips, earnings';

  @override
  String get speakHomeDriver =>
      'आप गाड़ी चलाते हैं. ऑनलाइन होने, बुकिंग देखने, पड़ाव टिक करने और आज की कमाई देखने के लिए बैंगनी बटन दबाएँ.';

  @override
  String pushNewJobTitle(String work) {
    return 'नया काम: $work';
  }

  @override
  String pushNewJobBody(String rate, String place, String km, String when) {
    return 'रोज़ $rate · $place · $km कि.मी. · $when';
  }

  @override
  String pushPayRaisedTitle(String work) {
    return 'रेट बढ़ाया: $work';
  }

  @override
  String pushPayRaisedBody(String old, String rate, String place, String when) {
    return '$old → रोज़ $rate · $place · $when';
  }

  @override
  String get pushJobCancelledTitle => 'काम रद्द हुआ';

  @override
  String pushJobCancelledBody(String work, String when) {
    return 'किसान ने $when का $work रद्द किया. ऐप में दूसरा काम ढूँढें.';
  }

  @override
  String get pushBidAcceptedTitle => 'आपका रेट मान लिया गया';

  @override
  String pushBidAcceptedBody(String work, String amount, String when) {
    return '$work $amount पर · $when. आप आ रहे हैं.';
  }

  @override
  String get pushBidRefusedTitle => 'रेट नहीं माना गया';

  @override
  String pushBidRefusedBody(String work) {
    return '$work: आप किसान के रेट पर आ सकते हैं.';
  }

  @override
  String pushWorkerComingTitle(String name) {
    return '$name आ रहे हैं';
  }

  @override
  String pushWorkerComingBody(
    String work,
    String when,
    String taken,
    String needed,
  ) {
    return '$work · $when · $needed में से $taken आ रहे हैं';
  }

  @override
  String pushNewBidTitle(String amount) {
    return 'नया रेट माँगा: $amount';
  }

  @override
  String pushNewBidBody(String name, String work, String when) {
    return '$name · $work · $when. मानने या मना करने के लिए खोलें.';
  }

  @override
  String pushWorkerCancelledTitle(String name) {
    return '$name नहीं आएँगे';
  }

  @override
  String pushWorkerCancelledBody(String work, String when) {
    return '$work · $when. यह जगह दूसरे मज़दूर ले सकते हैं.';
  }

  @override
  String get pushReconfirmTitle => 'अभी भी आ रहे हैं?';

  @override
  String pushReconfirmBody(String work, String when) {
    return 'किसान ने $work · $when बदला. खोलें और बताएँ कि आप आ रहे हैं.';
  }

  @override
  String pushRideBookedTitle(String fare) {
    return 'नई बुकिंग · $fare';
  }

  @override
  String pushRideBookedBody(String workers, String place, String when) {
    return '$workers मज़दूर · पिकअप $place · $when';
  }

  @override
  String get pushRideAcceptedTitle => 'गाड़ी पक्की हुई';

  @override
  String pushRideAcceptedBody(String name, String place, String when) {
    return '$name $place से लेंगे · $when';
  }

  @override
  String pushRidePickupTitle(String work) {
    return '$work के लिए गाड़ी';
  }

  @override
  String pushRidePickupBody(String place, String when) {
    return '$place पर रहें · $when';
  }

  @override
  String get pushRideDeclinedTitle => 'चालक ने मना किया';

  @override
  String pushRideDeclinedBody(String name) {
    return '$name नहीं आ सकते. दूसरा चालक बुक करें.';
  }

  @override
  String get pushRideCancelledTitle => 'बुकिंग रद्द हुई';

  @override
  String pushRideCancelledBody(String place, String when) {
    return '$place · $when का पिकअप रद्द हुआ.';
  }

  @override
  String get pushView => 'खोलें';

  @override
  String get stMissed => 'छूट गया / खत्म';

  @override
  String get noOneAccepted => 'यह काम किसी ने स्वीकार नहीं किया.';

  @override
  String get stCancelledByYou => 'आपने रद्द किया';

  @override
  String get droppedOut => 'छोड़ गए';

  @override
  String get droppedOutSub => 'Dropped out';

  @override
  String droppedLine(String when, String reason) {
    return '$when · $reason';
  }

  @override
  String get noNewWork => 'नया काम नहीं';

  @override
  String get noNewWorkSub => 'No new work';

  @override
  String get onlyYourTypes => 'सिर्फ आपके काम के प्रकार दिखा रहे हैं';

  @override
  String get seeAllWork => 'सारा काम देखें';

  @override
  String get onlyYourTypesNote => 'पास में दूसरा काम खुला है.';

  @override
  String get editProfileTitle => 'नाम और गाँव';

  @override
  String get editProfileTitleSub => 'Name and village';

  @override
  String get editProfileRow => 'नाम या गाँव बदलें';

  @override
  String get villageGoneNote =>
      'आपका गाँव अब सूची में नहीं है. कृपया अपना गाँव फिर से चुनें.';

  @override
  String get rateStepTime => 'शुरू होने का समय';

  @override
  String get rateStepTimeSub => 'Start time';

  @override
  String get timeChangeNote =>
      'पहले से आ रहे मज़दूरों से पूछा जाएगा कि वे अभी भी आ रहे हैं या नहीं.';

  @override
  String timeChanged(String when) {
    return 'किसान ने समय बदलकर $when कर दिया.';
  }

  @override
  String get timeChangedNote =>
      'क्या आप अभी भी आ रहे हैं? आप बिना स्ट्राइक रद्द कर सकते हैं.';
}
