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
  String get speakInstead => 'तक्रार सांगा';

  @override
  String get speakInsteadSub => 'Complaint: speak or write';

  @override
  String get callHelp => 'मदत कॉल';

  @override
  String get callHelpSub => 'Call for help';

  @override
  String get workTypeTitle => 'कोणते काम?';

  @override
  String get workTypeSub => 'Which work? Tap a picture';

  @override
  String get verifyBanner => 'कायमचे काम हवे? ओळख पडताळा';

  @override
  String get verifyBannerSub => 'Get verified to see shop & permanent jobs';

  @override
  String get workTypeSave => 'माझी कामे जतन करा';

  @override
  String get workTypeSaveSub => 'Save my work types';

  @override
  String workTypeChosen(String count) {
    return '$count निवडले';
  }

  @override
  String get workTypeSaved =>
      'जतन केले. जवळची कामे पाहण्यासाठी \"मला काम पाहिजे\" उघडा.';

  @override
  String get workTypeSavedSub =>
      'Saved. Open \"I need work\" to see work near you.';

  @override
  String get speakWorkType =>
      'तुम्ही कोणते काम करू शकता? जुळणारी सर्व चित्रे दाबा, मग हिरवे बटण दाबा.';

  @override
  String get jobAlertTitle => 'नवीन काम आले!';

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
  String get acceptedTitle => 'जतन केले. शेतकऱ्याला ॲपमध्ये दिसेल.';

  @override
  String get acceptedSub => 'Saved. The farmer will see it in the app.';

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
    int c,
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
  String get sentTitle => 'जतन केले. जवळच्या मजुरांना ॲपमध्ये दिसेल.';

  @override
  String get sentSub => 'Sent · tap to see who accepted';

  @override
  String get speakPostNeed =>
      'मजूर मागवा. आधी काम निवडा. मग किती मजूर, कोणत्या दिवशी आणि रोज किती पैसे ते निवडा. शेवटी पाठवा दाबा.';

  @override
  String get previewTitle => 'स्क्रीन पूर्वावलोकन';

  @override
  String get previewSub => 'Demo data · for testing only';

  @override
  String get cancelWork => 'काम रद्द करा';

  @override
  String get cancelWorkSub => 'Cancel plan';

  @override
  String get goBack => 'परत जा';

  @override
  String get goBackSub => 'Go back';

  @override
  String get callHelpCentre => 'मदत केंद्राला कॉल करा';

  @override
  String get recordOptional => 'बोलून सांगा (ऐच्छिक)';

  @override
  String get recordedAgain => 'आवाज रेकॉर्ड झाला ✓ (पुन्हा)';

  @override
  String get recordingNow => 'रेकॉर्डिंग चालू… थांबवण्यासाठी दाबा';

  @override
  String kmShort(String km) {
    return '$km कि.मी.';
  }

  @override
  String jobsDone(String n) {
    return '$n कामे';
  }

  @override
  String workerN(String n) {
    return 'मजूर $n';
  }

  @override
  String get callAria => 'कॉल करा';

  @override
  String get myProfile => 'माझी माहिती';

  @override
  String get responsesTitle => 'कोण येणार?';

  @override
  String confirmedOf(String done, String need) {
    return '$need पैकी $done निश्चित';
  }

  @override
  String get bidEndsIn => 'बोली संपेल';

  @override
  String durationHM(String h, String m) {
    return '$h तास $m मि.';
  }

  @override
  String tabAccepted(String n) {
    return 'स्वीकारले ($n)';
  }

  @override
  String tabBids(String n) {
    return 'बोली ($n)';
  }

  @override
  String get asked => 'मागितले';

  @override
  String get noBids => 'आता कोणतीही बोली नाही';

  @override
  String get noOneYet =>
      'अजून कोणी स्वीकारले नाही. जवळच्या मजुरांना तुमचे काम ॲपमध्ये दिसते.';

  @override
  String newAccept(String name) {
    return '$name ने काम स्वीकारले';
  }

  @override
  String get newAcceptSub => 'New worker accepted your work';

  @override
  String bidAccepted(String name) {
    return '$name ची बोली मान्य केली';
  }

  @override
  String get acceptBid => 'बोली मान्य';

  @override
  String get rejectBid => 'बोली नाकारा';

  @override
  String get startWork => 'काम सुरू करा';

  @override
  String get startWorkSub => 'Start · show code';

  @override
  String get changeRate => 'दर / वेळ बदला';

  @override
  String get changeRateSub => 'Change price or time';

  @override
  String speakResponses(String done, String need) {
    return '$need पैकी $done मजुरांनी काम स्वीकारले. मजूर शेतात आले की काम सुरू करा दाबा आणि त्यांना कोड सांगा.';
  }

  @override
  String get cancelTitle => 'काम रद्द करा';

  @override
  String get cancelSub => 'Cancel or reject this work';

  @override
  String get pickReason => 'कारण निवडा';

  @override
  String get pickReasonSub => 'Pick a reason';

  @override
  String get rwHome => 'घरचे काम';

  @override
  String get rwHomeSub => 'Personal / family work';

  @override
  String get rwIll => 'तब्येत ठीक नाही';

  @override
  String get rwIllSub => 'Not feeling well';

  @override
  String get rwOther => 'दुसरे काम मिळाले';

  @override
  String get rwOtherSub => 'Got other work';

  @override
  String get rwTransport => 'जाण्याची सोय नाही';

  @override
  String get rwTransportSub => 'No transport';

  @override
  String get rfPlan => 'योजना बदलली';

  @override
  String get rfPlanSub => 'Plan changed';

  @override
  String get rfRain => 'पाऊस / हवामान';

  @override
  String get rfRainSub => 'Rain / weather';

  @override
  String get rfHave => 'मजूर मिळाले';

  @override
  String get rfHaveSub => 'Already have workers';

  @override
  String get rfCrop => 'पीक तयार नाही';

  @override
  String get rfCropSub => 'Crop not ready';

  @override
  String ruleWorkerFree(String h) {
    return 'कामाच्या $h तास आधी रद्द केल्यास दंड नाही.';
  }

  @override
  String ruleWorkerFreeSub(String h) {
    return 'No penalty if you cancel $h+ hours before work starts.';
  }

  @override
  String ruleWorkerLate(String h, String n) {
    return 'काम सुरू व्हायला $h तासांपेक्षा कमी वेळ आहे — आता रद्द केल्यास $n चूक लागेल.';
  }

  @override
  String ruleWorkerLateSub(String h, String n) {
    return 'Less than $h hours left: cancelling now gives $n strike.';
  }

  @override
  String get ruleFarmer =>
      'रद्द केल्यास, स्वीकारलेल्या मजुरांना ते ॲपमध्ये दिसेल.';

  @override
  String get ruleFarmerSub =>
      'If you cancel, the workers who accepted will see it in the app.';

  @override
  String get cancelBtn => 'रद्द करा';

  @override
  String get cancelledToldFarmer =>
      'रद्द झाले. शेतकऱ्याला \'कोण येत आहे\' मध्ये दिसेल.';

  @override
  String get cancelledToldWorkers => 'रद्द झाले. मजुरांना ॲपमध्ये दिसेल.';

  @override
  String get cancelledSub =>
      'Cancelled. The other side will see it in the app.';

  @override
  String strikeAdded(String n) {
    return '$n चूक नोंदली';
  }

  @override
  String rateLine(String place, String rate) {
    return '$rate/दिवस · $place';
  }

  @override
  String get speakCancel =>
      'काम रद्द करा. एक कारण निवडा, मग लाल रद्द करा बटण दाबा. दुसऱ्या बाजूला ते ॲपमध्ये दिसेल.';

  @override
  String get noShowWarnTitle => 'लक्ष द्या!';

  @override
  String get noShowWarnSub => 'Warning: you missed work';

  @override
  String noShowBlockedTitle(String days) {
    return 'खाते $days दिवस बंद';
  }

  @override
  String noShowBlockedSub(String days) {
    return 'Account blocked for $days days';
  }

  @override
  String noShowWarnBody(String days, String max, String n) {
    return 'तुम्ही $n कामांना न कळवता आला नाहीत. $max चुका झाल्या की $days दिवस ॲप बंद होईल.';
  }

  @override
  String noShowWarnBodySub(String days, String max, String n) {
    return 'You did not come to $n jobs without telling. At $max strikes the app is blocked for $days days.';
  }

  @override
  String noShowBlockedBody(String date, String n) {
    return 'तुम्ही $n वेळा न कळवता आला नाहीत. $date ला ॲप परत सुरू होईल.';
  }

  @override
  String noShowBlockedBodySub(String date, String n) {
    return 'You missed $n jobs without telling. The app opens again on $date.';
  }

  @override
  String strikesLine(String max, String n) {
    return '$n / $max चुका';
  }

  @override
  String get rules => 'नियम';

  @override
  String get rulesSub => 'Rules';

  @override
  String rule1(String h) {
    return 'येऊ शकत नसाल तर $h तास आधी रद्द करा — दंड नाही.';
  }

  @override
  String rule1Sub(String h) {
    return 'Cancel $h+ hours before: no strike.';
  }

  @override
  String rule2(String days, String max) {
    return 'न कळवता न आल्यास १ चूक. $max चुका = $days दिवस बंदी.';
  }

  @override
  String rule2Sub(String days, String max) {
    return 'No-show without telling = 1 strike. $max strikes = $days-day block.';
  }

  @override
  String rule3(String d) {
    return '$d दिवस वेळेवर आल्यास एक चूक माफ.';
  }

  @override
  String rule3Sub(String d) {
    return '$d days of showing up clears one strike.';
  }

  @override
  String get understand => 'समजले';

  @override
  String get understandSub => 'I understand';

  @override
  String get mistakeCall => 'चूक झाली? मदत कॉल करा';

  @override
  String speakNoShowWarn(String h, String n) {
    return 'लक्ष द्या. तुम्ही $n कामांना न कळवता आला नाहीत. येऊ शकत नसाल तर $h तास आधी रद्द करा. मग दंड नाही.';
  }

  @override
  String speakNoShowBlocked(String date) {
    return 'तुमचे खाते बंद आहे. $date ला ॲप परत सुरू होईल. चूक झाली असेल तर मदत कॉल करा.';
  }

  @override
  String get reviewTitle => 'काम कसे झाले?';

  @override
  String get reviewSub => 'Rate after work · 10 seconds';

  @override
  String rateWho(String name) {
    return '$name ला रेटिंग द्या';
  }

  @override
  String get faceGood => 'छान';

  @override
  String get faceOk => 'ठीक';

  @override
  String get faceBad => 'वाईट';

  @override
  String get whatGood => 'काय चांगले होते?';

  @override
  String get whatBad => 'काय चुकले?';

  @override
  String get tapAllSub => 'Tap all that fit';

  @override
  String get pickFace => 'वरचा एक चेहरा निवडा';

  @override
  String get tagFwGood1 => 'वेळेवर हजर';

  @override
  String get tagFwGood2 => 'चांगले काम';

  @override
  String get tagFwGood3 => 'मेहनती';

  @override
  String get tagFwGood4 => 'पुन्हा बोलावेन';

  @override
  String get tagFwBad1 => 'उशिरा हजर';

  @override
  String get tagFwBad2 => 'काम अर्धवट';

  @override
  String get tagFwBad3 => 'लवकर निघून गेले';

  @override
  String get tagFwBad4 => 'वागणूक वाईट';

  @override
  String get tagWfGood1 => 'पैसे वेळेवर';

  @override
  String get tagWfGood2 => 'चांगली वागणूक';

  @override
  String get tagWfGood3 => 'पाणी / सावली होती';

  @override
  String get tagWfGood4 => 'सांगितले तेच काम';

  @override
  String get tagWfBad1 => 'पैसे उशिरा';

  @override
  String get tagWfBad2 => 'पैसे कमी दिले';

  @override
  String get tagWfBad3 => 'जास्त काम लावले';

  @override
  String get tagWfBad4 => 'वागणूक वाईट';

  @override
  String get bigProblem => 'मोठी समस्या? तक्रार नोंदवा →';

  @override
  String get thanks => 'धन्यवाद!';

  @override
  String get thanksSub => 'Shown after both sides rate';

  @override
  String get ratingHiddenNote =>
      'दोघांनी रेटिंग दिल्यावरच दिसेल — कोणी बदला घेऊ शकत नाही.';

  @override
  String get ratingHiddenNoteSub => 'Ratings show only after both sides rate.';

  @override
  String get appHelpLink => 'ॲपबद्दल सूचना / मदत';

  @override
  String get speakReview =>
      'काम कसे झाले? एक चेहरा दाबा: छान, ठीक किंवा वाईट. मग जुळणारे शब्द दाबा आणि पाठवा दाबा.';

  @override
  String get helpTitle => 'मदत आणि तक्रार';

  @override
  String get helpSub => 'Help, complaint or idea';

  @override
  String danger(String num) {
    return 'धोका आहे? लगेच $num ला कॉल करा';
  }

  @override
  String dangerSub(String num) {
    return 'In danger now? Call $num';
  }

  @override
  String get whatHappened => 'काय झाले?';

  @override
  String get whatHappenedSub => 'Pick one';

  @override
  String get cPay => 'पैसे मिळाले नाहीत';

  @override
  String get cPaySub => 'Not paid / paid less';

  @override
  String get cBehave => 'गैरवर्तन';

  @override
  String get cBehaveSub => 'Misbehaviour / unsafe';

  @override
  String get cApp => 'ॲप चालत नाही';

  @override
  String get cAppSub => 'App problem';

  @override
  String get cIdea => 'नवीन सूचना';

  @override
  String get cIdeaSub => 'Idea to improve';

  @override
  String get speakWords => 'बोलून सांगा';

  @override
  String get speakWordsSub => 'Tell us in your own words';

  @override
  String get recordedTick => 'आवाज रेकॉर्ड झाला ✓';

  @override
  String get recordedTickSub => 'Recorded · tap to record again';

  @override
  String get myComplaints => 'माझ्या तक्रारी';

  @override
  String get myComplaintsSub => 'Status';

  @override
  String get statusNew => 'मिळाली';

  @override
  String get statusOpen => 'तपासणी सुरू';

  @override
  String get statusDone => 'सोडवली';

  @override
  String complaintReceived(String h) {
    return 'मिळाले · $h तासांत कॉल येईल';
  }

  @override
  String complaintReceivedSub(String h) {
    return 'Received · we will call you within $h hours';
  }

  @override
  String get noComplaints => 'अजून तक्रार नाही';

  @override
  String daysAgo(String n) {
    return '$n दिवसांपूर्वी';
  }

  @override
  String speakHelp(String num) {
    return 'मदत आणि तक्रार. धोका असेल तर लाल बटण दाबून $num ला कॉल करा. नाहीतर काय झाले ते निवडा, बोलून सांगा आणि पाठवा दाबा.';
  }

  @override
  String get startTitle => 'काम सुरू करा';

  @override
  String get startSub => 'Start work · show this code';

  @override
  String get atFarm => 'तुम्ही शेतात आहात ✓';

  @override
  String atFarmSub(String work) {
    return 'GPS: inside your farm area · $work';
  }

  @override
  String get notAtFarm => 'तुम्ही शेतात नाही';

  @override
  String notAtFarmSub(String m) {
    return 'GPS: $m m from your farm pin';
  }

  @override
  String get tellCode => 'मजुराला हा कोड सांगा';

  @override
  String get tellCodeSub => 'Tell this code to each worker';

  @override
  String codeChanges(String min) {
    return 'कोड $min मिनिटांनी बदलतो';
  }

  @override
  String codeChangesSub(String min) {
    return 'Changes every $min min';
  }

  @override
  String get newCode => 'नवीन कोड';

  @override
  String get seeAttendance => 'हजेरी पहा';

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
    return 'प्रत्येक मजुराला हा कोड सांगा: $code. कोड $min मिनिटांनी बदलतो.';
  }

  @override
  String get checkInTitle => 'हजेरी लावा';

  @override
  String get checkInSub => 'Check in at the farm';

  @override
  String get nearFarm => 'शेताजवळ आहात ✓';

  @override
  String nearFarmDist(String m) {
    return '$m मी. अंतर · GPS अचूक';
  }

  @override
  String get nearFarmSub => 'Within the farm area · works without internet';

  @override
  String get farFromFarm => 'तुम्ही शेतापासून दूर आहात';

  @override
  String farFromFarmSub(String limit, String m) {
    return 'शेताच्या $limit मी. आत या (आता $m मी.)';
  }

  @override
  String get mockGps => 'बनावट GPS ॲप सापडले. हजेरीसाठी ते बंद करा.';

  @override
  String get mockGpsSub => 'Fake GPS app found. Turn it off to check in.';

  @override
  String get enterCode => 'शेतकऱ्याने सांगितलेला कोड टाका';

  @override
  String get enterCodeSub => 'Enter the code the farmer tells you';

  @override
  String get wrongCode => 'कोड चुकला — पुन्हा विचारा';

  @override
  String get wrongCodeSub => 'Wrong code, ask again';

  @override
  String get checkedIn => 'हजेरी लागली!';

  @override
  String get checkedInSub => 'Checked in · time and place saved';

  @override
  String get farmerWillEnd => 'काम संपल्यावर शेतकरी \"काम संपले\" दाबेल';

  @override
  String get savedOffline => 'इंटरनेट नाही — फोनमध्ये जतन केले, नंतर पाठवू';

  @override
  String get deleteKey => 'खोडा';

  @override
  String get speakCheckIn =>
      'हजेरी लावा. शेतकऱ्याला कोड विचारा आणि अंक दाबून टाका.';

  @override
  String get attendTitle => 'आजची हजेरी';

  @override
  String attendSub(String work) {
    return 'Attendance · $work';
  }

  @override
  String get tagCode => 'कोड';

  @override
  String get tagVehicle => 'गाडी';

  @override
  String get tagYou => 'तुम्ही';

  @override
  String get tagNo => 'नाही';

  @override
  String howCode(String t) {
    return 'हजर $t · GPS ✓';
  }

  @override
  String howVehicle(String t) {
    return 'गाडीने आले $t';
  }

  @override
  String howManual(String t) {
    return 'तुम्ही हजर केले $t · GPS ✓';
  }

  @override
  String get howAbsent => 'अजून आले नाहीत · Not here yet';

  @override
  String get legendCode => 'कोड = worker entered your code';

  @override
  String get legendVehicle => 'गाडी = driver ticked pickup';

  @override
  String get legendYou =>
      'तुम्ही = you marked (no smartphone) · tap a row to change';

  @override
  String get confirmAttend => 'हजेरी पक्की करा';

  @override
  String attendLocked(String n) {
    return 'हजेरी पक्की · $n हजर';
  }

  @override
  String absentLine(String min, String names) {
    return '$names आले नाहीत → $min मिनिटांनंतर नो-शो नोंद';
  }

  @override
  String get allHere => 'सगळे हजर · Everyone is here';

  @override
  String get workFinished => 'काम संपले';

  @override
  String speakAttend(String n, String need) {
    return 'आजची हजेरी. $need पैकी $n मजूर हजर आहेत. फोन नसलेल्या मजुराला हजर करण्यासाठी त्याचे नाव दाबा. मग हजेरी पक्की करा दाबा.';
  }

  @override
  String get receiptTitle => 'काम संपले';

  @override
  String get receiptSub => 'Work finished · check and confirm';

  @override
  String get startWord => 'सुरुवात · Start';

  @override
  String get endWord => 'शेवट · End';

  @override
  String get startProof => 'कोड ✓ GPS ✓';

  @override
  String get endProof => 'शेतकरी ✓ GPS ✓';

  @override
  String get totalTime => 'एकूण वेळ';

  @override
  String get placeWord => 'ठिकाण';

  @override
  String get farmWord => 'शेत';

  @override
  String get toGet => 'मिळणार';

  @override
  String get isCorrect => 'हे बरोबर आहे का?';

  @override
  String get isCorrectSub => 'Is this correct?';

  @override
  String get correct => 'बरोबर';

  @override
  String get wrong => 'चूक';

  @override
  String autoAccept(String h) {
    return '$h तासांत उत्तर न दिल्यास बरोबर समजले जाईल.';
  }

  @override
  String autoAcceptSub(String h) {
    return 'No answer in $h hours = accepted.';
  }

  @override
  String get whatWrong => 'काय चुकले?';

  @override
  String get whatWrongSub => 'What is wrong?';

  @override
  String get dTime => 'वेळ चुकीची';

  @override
  String get dPay => 'पैसे कमी';

  @override
  String get dWork => 'काम जास्त';

  @override
  String get sendComplaint => 'तक्रार पाठवा';

  @override
  String get disputeFiled => 'तक्रार नोंदली · टीम दोघांना कॉल करेल';

  @override
  String get disputeFiledSub =>
      'We compare the saved GPS times and code check-in, then decide fairly.';

  @override
  String get receiptSent => 'पावती जतन केली. ती ॲपमध्ये आहे.';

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
    return 'काम मित्र पावती: $work, $place. $start ते $end. मजुरी $amount. पावती क्र. $no';
  }

  @override
  String get giveRating => 'रेटिंग द्या →';

  @override
  String speakReceipt(String amount, String hours) {
    return 'काम संपले. तुम्ही $hours काम केले. तुम्हाला $amount रुपये मिळणार. बरोबर असेल तर बरोबर दाबा. नसेल तर चूक दाबा.';
  }

  @override
  String get loginTitle => 'तुमचा मोबाईल नंबर';

  @override
  String get loginSub => 'We will send a code by SMS';

  @override
  String get sendCode => 'कोड पाठवा';

  @override
  String get otpTitle => 'SMS मधील कोड टाका';

  @override
  String otpSub(String phone) {
    return 'Code sent to $phone';
  }

  @override
  String get otpWrong => 'कोड चुकला — पुन्हा टाका';

  @override
  String get resend => 'पुन्हा पाठवा';

  @override
  String resendIn(String s) {
    return '$s सेकंदांनी पुन्हा पाठवता येईल';
  }

  @override
  String get changeNumber => 'नंबर बदला';

  @override
  String get speakLogin =>
      'अंक दाबून तुमचा मोबाईल नंबर टाका, मग कोड पाठवा दाबा.';

  @override
  String get speakOtp => 'आम्ही SMS ने कोड पाठवला आहे. अंक दाबून तो कोड टाका.';

  @override
  String get signupTitle => 'तुमची माहिती';

  @override
  String get signupSub => 'About you';

  @override
  String get yourName => 'तुमचे नाव';

  @override
  String get yourNameSub => 'Your name';

  @override
  String get yourVillage => 'तुमचे गाव';

  @override
  String get yourVillageSub => 'Your village';

  @override
  String get consentMain =>
      'माझा नंबर, नाव आणि गाव काम जुळवण्यासाठी वापरायला माझी संमती आहे.';

  @override
  String get consentMore =>
      'स्थान फक्त हजेरी लावताना, काम संपताना आणि गाडी चालू असतानाच वापरले जाते. कधीही माहिती काढून टाकू शकता.';

  @override
  String get consentMoreSub =>
      'Location only at check-in, check-out and rides. Delete your data any time.';

  @override
  String get continueBtn => 'पुढे';

  @override
  String get speakSignup =>
      'तुमचे नाव आणि गाव सांगा. मग संमतीचा चौकोन दाबा आणि पुढे दाबा.';

  @override
  String get profileTitle => 'माझी माहिती';

  @override
  String get profileSub => 'Profile and settings';

  @override
  String get languageLabel => 'भाषा';

  @override
  String get myWorkTypes => 'माझी कामे';

  @override
  String get eshramTitle => 'ई-श्रम कार्ड नंबर (UAN)';

  @override
  String get eshramScreenTitle => 'ई-श्रम नंबर';

  @override
  String get eshramSub => 'UAN · optional · from your e-Shram card';

  @override
  String get eshramWhy => 'पुढे ई-श्रम योजनेचा लाभ मिळवायला मदत होईल.';

  @override
  String get eshramNotAadhaar => 'हा आधार नंबर नाही. आधार नंबर टाकू नका.';

  @override
  String get eshramNotAadhaarSub =>
      'This is NOT your Aadhaar number. Do not enter Aadhaar.';

  @override
  String get eshramLooksAadhaar =>
      'हा नंबर आधारसारखा दिसतो. कृपया ई-श्रम कार्ड पाहून तपासा.';

  @override
  String get eshramLooksAadhaarSub =>
      'This looks like an Aadhaar number. Check your e-Shram card.';

  @override
  String get eshramConfirm => 'हो, हा ई-श्रम कार्डवरचा नंबर आहे';

  @override
  String get eshram12 => 'सर्व १२ अंक टाका';

  @override
  String get addBtn => 'जोडा';

  @override
  String get changeBtn => 'बदला';

  @override
  String get removeBtn => 'काढा';

  @override
  String get saveBtn => 'जतन करा';

  @override
  String get notAdded => 'जोडलेले नाही';

  @override
  String get deleteAccount => 'माझे खाते व माहिती काढून टाका';

  @override
  String get deleteAccountSub => 'Delete my account and data';

  @override
  String get deleteConfirm => 'नक्की? हे परत आणता येणार नाही.';

  @override
  String get deleteYes => 'हो, काढून टाका';

  @override
  String get logout => 'बाहेर पडा';

  @override
  String get speakProfile =>
      'तुमची माहिती. येथे भाषा, तुमची कामे बदलू शकता, ई-श्रम कार्ड नंबर जोडू शकता किंवा खाते काढून टाकू शकता.';

  @override
  String get speakEshram =>
      'ई-श्रम कार्डवरचा १२ अंकी नंबर टाका. आधार नंबर टाकू नका.';

  @override
  String get tooManyTries =>
      'खूप वेळा चुकीचा कोड. शेतकऱ्याला तुम्हाला हजर करायला सांगा.';

  @override
  String get demoOtpHint => 'चाचणी आवृत्ती: कोणताही कोड चालेल';

  @override
  String get nameHint => 'लिहा किंवा मदतनीसाला लिहायला सांगा';

  @override
  String get consentNeeded => 'पुढे जाण्यासाठी चौकोन दाबा';

  @override
  String get eshramSaved => 'ई-श्रम नंबर जतन झाला';

  @override
  String get accountDeleted => 'तुमचे खाते व माहिती काढून टाकली';

  @override
  String get errNetwork => 'इंटरनेट नाही. पुन्हा प्रयत्न करा.';

  @override
  String get errNetworkSub => 'No internet. Try again.';

  @override
  String get errBlocked => 'तुमचे खाते सध्या बंद आहे';

  @override
  String get errBlockedSub => 'Your account is blocked for now';

  @override
  String get errJobFull => 'या कामासाठी मजूर पूर्ण झाले';

  @override
  String get errJobFullSub => 'This work already has enough workers';

  @override
  String get errJobClosed => 'हे काम बंद झाले आहे';

  @override
  String get errJobClosedSub => 'This work is closed';

  @override
  String get errLimits => 'आकडे तपासा';

  @override
  String get errLimitsSub => 'Please check the numbers';

  @override
  String get errTimePassed =>
      'ही वेळ निघून गेली. नंतरची वेळ किंवा दुसरा दिवस निवडा.';

  @override
  String get errTimePassedSub =>
      'That time has passed. Choose a later time or another day.';

  @override
  String errTooEarlyStart(String h) {
    return 'अजून लवकर आहे. कामाच्या $h तास आधीपासून सुरू करता येईल.';
  }

  @override
  String errTooEarlyStartSub(String h) {
    return 'Too early. You can start $h hours before the work time.';
  }

  @override
  String get errNotYours => 'हे तुमचे काम नाही';

  @override
  String get errNotYoursSub => 'This is not your work';

  @override
  String get errGeneric => 'काहीतरी चुकले. पुन्हा प्रयत्न करा.';

  @override
  String get errGenericSub => 'Something went wrong. Try again.';

  @override
  String get errNeedLocation => 'शेत ठरवण्यासाठी लोकेशन (GPS) चालू करा';

  @override
  String get errNeedLocationSub => 'Turn on location so we can mark your farm';

  @override
  String get gpsOff => 'लोकेशन (GPS) बंद आहे';

  @override
  String get gpsOffSub => 'Turn it on, then press Try again';

  @override
  String get tryAgain => 'पुन्हा प्रयत्न करा';

  @override
  String get gpsWeak => 'GPS कमकुवत आहे. मोकळ्या जागी जाऊन पुन्हा प्रयत्न करा.';

  @override
  String get gpsWeakSub => 'GPS is weak. Step into the open and try again.';

  @override
  String checkinTooEarly(String h) {
    return 'कामाच्या $h तास आधी हजेरी सुरू होते';
  }

  @override
  String checkinTooEarlySub(String h) {
    return 'Check-in opens $h hours before work';
  }

  @override
  String get checkinTooLate => 'हजेरीची वेळ गेली. शेतकऱ्याला हजर करायला सांगा.';

  @override
  String get checkinTooLateSub =>
      'Too late to check in. Ask the farmer to mark you.';

  @override
  String get noWorkFarmer => 'तुम्ही अजून मजूर मागितले नाहीत';

  @override
  String get noWorkFarmerSub => 'Press below to ask for workers';

  @override
  String get noWorkWorker => 'सध्या तुम्ही स्वीकारलेले काम नाही';

  @override
  String get noWorkWorkerSub => 'Work alerts will come on your phone';

  @override
  String get noJobsNear => 'जवळपास सध्या नवीन काम नाही';

  @override
  String get noJobsNearSub => 'Look again later';

  @override
  String rateLowered(String rate) {
    return 'शेतकऱ्याने दर $rate केला. तरीही येणार का?';
  }

  @override
  String rateLoweredSub(String rate) {
    return 'The farmer lowered the rate to $rate. Will you still come?';
  }

  @override
  String get stillComing => 'हो, तरीही येईन';

  @override
  String get receiptNotYet => 'शेतकऱ्याने अजून काम संपवले नाही';

  @override
  String get receiptNotYetSub => 'The farmer has not finished the work yet';

  @override
  String get allRated => 'सर्व रेटिंग दिले. धन्यवाद!';

  @override
  String get otpSendFailed => 'कोड पाठवता आला नाही. पुन्हा प्रयत्न करा.';

  @override
  String get micSpeak => 'बोलून लिहा';

  @override
  String get micStop => 'ऐकणे थांबवा';

  @override
  String get listening => 'ऐकत आहे… आता बोला';

  @override
  String get voiceUnavailable => 'इथे बोलून लिहिता येत नाही. कृपया टाइप करा.';

  @override
  String get voiceUnavailableSub =>
      'Speaking is not available here. Please type.';

  @override
  String get grpFarm => 'शेतीची कामे';

  @override
  String get grpFarmSub => 'Farm work';

  @override
  String get grpDriving => 'गाडी चालवणे';

  @override
  String get grpDrivingSub => 'Driving';

  @override
  String get grpBuilding => 'बांधकाम व मजुरी';

  @override
  String get grpBuildingSub => 'Building and labour';

  @override
  String get grpHomeShop => 'घर व दुकान';

  @override
  String get grpHomeShopSub => 'Home and shop';

  @override
  String get grpOther => 'इतर काम';

  @override
  String get grpOtherSub => 'Type the work in your own words';

  @override
  String get moreWork => 'आणखी कामे';

  @override
  String get pickWorkTitle => 'कामाचा प्रकार निवडा';

  @override
  String get pickWorkSub => 'Tap one, or search';

  @override
  String get searchWorkHint => 'काम शोधा…';

  @override
  String get noWorkFound => 'असे काम सापडले नाही. खाली “इतर काम” निवडा.';

  @override
  String get otherWhat => 'कोणते काम?';

  @override
  String get otherWhatSub => 'What work?';

  @override
  String get otherWhatHint => 'उदा. कुंपण दुरुस्ती';

  @override
  String get otherDetails => 'थोडी माहिती (हवी तर)';

  @override
  String get otherDetailsSub => 'A few details (optional)';

  @override
  String get otherDetailsHint => 'उदा. सोबत हातोडा आणा';

  @override
  String get otherNeedTitle => 'कोणते काम ते लिहा किंवा बोला';

  @override
  String get changeWork => 'बदला';

  @override
  String get villageSearchHint => 'गावाचे नाव लिहा किंवा बोला';

  @override
  String get villageNotFound => 'गाव यादीत नाही?';

  @override
  String villageUseTyped(String name) {
    return '“$name” हे माझे गाव';
  }

  @override
  String get villageChange => 'गाव बदला';

  @override
  String get villageNoMatch =>
      'गाव सापडले नाही. नाव तपासा किंवा लिहिलेले नाव वापरा.';

  @override
  String get voiceThinking => 'तुम्ही काय बोललात ते समजून घेत आहे…';

  @override
  String get voiceLimit => 'आजचे बोलून लिहिणे संपले. कृपया टाइप करा.';

  @override
  String get voiceLimitSub => 'Speaking is used up for today. Please type.';

  @override
  String get voiceNoSpeech => 'काही ऐकू आले नाही. माईक दाबून पुन्हा बोला.';

  @override
  String get voiceNoSpeechSub =>
      'Could not hear you. Tap the mic and speak again.';

  @override
  String get voiceNetwork => 'आता इंटरनेट नाही. कृपया टाइप करा.';

  @override
  String get voiceNetworkSub => 'No internet right now. Please type.';

  @override
  String get voiceConsentTitle => 'टाइप करण्याऐवजी बोलायचे?';

  @override
  String get voiceConsentTitleSub => 'Speak instead of typing?';

  @override
  String get voiceConsentBody =>
      'तुमचा आवाज फक्त शब्दात बदलण्यासाठी Sarvam AI या भारतीय कंपनीकडे पाठवला जातो. काम मित्र तुमचा आवाज साठवत नाही. पुढे जाण्याआधी शब्द तपासा.';

  @override
  String get voiceConsentBodySub =>
      'Your voice goes to Sarvam AI (India) only to turn it into words. We do not keep it.';

  @override
  String get voiceConsentYes => 'हो, बोलतो';

  @override
  String get voiceConsentNo => 'नको, टाइप करतो';

  @override
  String get savedOnPhone =>
      'इंटरनेट नाही. फोनमध्ये जतन केले; सिग्नल आल्यावर आपोआप पाठवले जाईल.';

  @override
  String get savedOnPhoneSub =>
      'No internet. Saved on the phone; sent by itself when the signal comes.';

  @override
  String waitingToSend(String count) {
    return '$count पाठवायचे बाकी. फोन चालू ठेवा; पुन्हा दाबायची गरज नाही.';
  }

  @override
  String waitingToSendSub(String count) {
    return '$count waiting to be sent. No need to press again.';
  }

  @override
  String get checkInSaved => 'हजेरी फोनमध्ये जतन झाली';

  @override
  String get checkInSavedSub => 'Check-in saved on the phone';

  @override
  String get finishSaved => 'काम संपले. सिग्नल आल्यावर मजुरांना पावती जाईल.';

  @override
  String get finishSavedSub =>
      'Work finished. Receipts go out when the signal comes.';

  @override
  String get errSmsNotReady => 'या नंबरसाठी SMS कोड अजून सुरू झालेले नाहीत.';

  @override
  String get errSmsNotReadySub =>
      'SMS codes are not switched on for this number yet.';

  @override
  String get errTooManyCodes =>
      'खूप वेळा कोड मागितला. थोडा वेळ थांबा आणि पुन्हा प्रयत्न करा.';

  @override
  String get errTooManyCodesSub =>
      'Too many codes asked for. Wait a few minutes.';

  @override
  String get homeMyWork => 'माझी कामे';

  @override
  String get homeMyWorkSub => 'My work';

  @override
  String get homeMyPosts => 'मी दिलेली कामे';

  @override
  String get homeMyPostsSub => 'Work I gave';

  @override
  String get myWorkSub => 'My work';

  @override
  String get myPostsSub => 'Work I gave';

  @override
  String get speakMyWork =>
      'माझी कामे. वर जवळची नवीन कामे पहा. खाली तुम्ही स्वीकारलेली कामे आहेत. हजेरी किंवा रद्द करण्यासाठी कामावर दाबा.';

  @override
  String get speakMyPosts =>
      'मी दिलेली कामे. प्रत्येक कामावर किती मजूर येत आहेत ते दिसते. कोण येत आहे, काम सुरू करणे किंवा हजेरीसाठी कामावर दाबा.';

  @override
  String get seeNewWork => 'जवळची नवीन कामे पहा';

  @override
  String get seeNewWorkSub => 'See new work near you';

  @override
  String get acceptedHeading => 'तुम्ही स्वीकारलेली कामे';

  @override
  String get acceptedHeadingSub => 'Work you accepted';

  @override
  String get noAccepted => 'तुम्ही अजून कोणतेही काम स्वीकारले नाही.';

  @override
  String get noAcceptedSub => 'No work accepted yet.';

  @override
  String get noPosted => 'तुम्ही अजून मजूर मागवले नाहीत.';

  @override
  String get noPostedSub => 'You have not asked for workers yet.';

  @override
  String get askWorkers => 'मजूर मागवा';

  @override
  String get stOpen => 'मजुरांची वाट पाहत आहे';

  @override
  String get stFilled => 'सर्व मजूर मिळाले';

  @override
  String get stStarted => 'काम सुरू आहे';

  @override
  String get stFinished => 'काम संपले';

  @override
  String get stCancelled => 'रद्द झाले';

  @override
  String get stCheckedIn => 'तुमची हजेरी झाली';

  @override
  String get stComing => 'तुम्ही जाणार आहात';

  @override
  String get seeReceipt => 'पावती पहा';

  @override
  String get callFarmer => 'शेतकऱ्याला फोन करा';

  @override
  String get nextWork => 'तुमचे पुढचे काम';

  @override
  String get nextWorkSub => 'Your next work';

  @override
  String get confirmPay => 'मजुरी तपासा';

  @override
  String comingOf(String done, String need) {
    return '$need पैकी $done येत आहेत';
  }

  @override
  String placesLeft(String count, int c) {
    return '$count जागा शिल्लक';
  }

  @override
  String get nextJob => 'पुढचे काम';

  @override
  String get nextJobSub => 'Next work';

  @override
  String jobNumberOf(String n, String total) {
    return 'काम $n / $total';
  }

  @override
  String get showAllWork => 'सर्व कामे दाखवा';

  @override
  String get showAllWorkSub => 'Show all work';

  @override
  String get findingLocation => 'तुमचे ठिकाण शोधत आहे…';

  @override
  String get findingLocationSub => 'Finding your location…';

  @override
  String get findingLocationHelp =>
      'मोकळ्या जागेत उभे रहा. १० सेकंद लागू शकतात.';

  @override
  String get findingLocationHelpSub =>
      'Stand in the open. This takes up to 10 seconds.';

  @override
  String get sending => 'पाठवत आहे…';

  @override
  String get stepStartTime => 'किती वाजता?';

  @override
  String get stepStartTimeSub => 'Start time';

  @override
  String get complaintHint => 'काय झाले ते लिहा किंवा बोला (हवे तर)';

  @override
  String aboutJob(String work, String when) {
    return 'याबद्दल: $work, $when';
  }

  @override
  String get aboutJobSub => 'This is about my work';

  @override
  String get ratingNew => 'नवीन';

  @override
  String get logoutConfirm => 'लॉग आउट करायचे?';

  @override
  String get logoutConfirmSub => 'Log out?';

  @override
  String get logoutConfirmBody => 'पुन्हा लॉग इन करण्यासाठी SMS कोड लागेल.';

  @override
  String get logoutYes => 'लॉग आउट';

  @override
  String get roleWorker => 'कामगार';

  @override
  String get roleEmployer => 'मालक';

  @override
  String get roleContractor => 'मुकादम';

  @override
  String get groupWork => 'गटासाठी काम';

  @override
  String get groupWorkSub => 'Work for my group';

  @override
  String get groupMyWork => 'गटाचे काम';

  @override
  String get groupMyWorkSub => 'My group\'s work';

  @override
  String get speakHomeContractor =>
      'तुम्ही कामगारांचा गट घेऊन येता. गटासाठी काम पाहण्यासाठी हिरवे बटण दाबा. किती लोक आणणार ते सांगा.';

  @override
  String get howManyBring => 'किती लोक आणणार?';

  @override
  String get howManyBringSub => 'How many people will you bring?';

  @override
  String get howManyCame => 'किती लोक आले?';

  @override
  String get howManyCameSub => 'How many people came?';

  @override
  String get okWord => 'ठीक आहे';

  @override
  String groupOf(String n) {
    return '$n लोकांचा गट';
  }

  @override
  String peopleCame(String came, String n) {
    return '$n पैकी $came आले';
  }

  @override
  String get speakHomeTabs => 'वर निवडा: कामगार, मालक किंवा मुकादम.';

  @override
  String get speakHomeWorker =>
      'काम शोधण्यासाठी हिरवे बटण दाबा. त्याखाली तुम्ही घेतलेली कामे दिसतात. तक्रारीसाठी माईकचे बटण दाबा. मदतीसाठी काळे बटण दाबा.';

  @override
  String get speakHomeEmployer =>
      'मजूर पाहिजे असतील तर केशरी बटण दाबा. त्याखाली तुम्ही दिलेली कामे दिसतात. तक्रारीसाठी माईकचे बटण दाबा. मदतीसाठी काळे बटण दाबा.';

  @override
  String get rateTimerTitle => 'दर आणि वेळ';

  @override
  String get rateTimerTitleSub => 'Price, bidding and time limit';

  @override
  String get rateStepPay => '१. रोजचा दर';

  @override
  String get rateStepPaySub => 'Pay per day';

  @override
  String rateWas(String rate) {
    return 'आधी $rate होता';
  }

  @override
  String get rateLowerWarn =>
      'दर कमी केल्यास, आधी स्वीकारलेल्या मजुरांना पुन्हा विचारले जाईल.';

  @override
  String get rateLowerWarnSub =>
      'Workers who already accepted will be asked again.';

  @override
  String get rateRaiseNote =>
      'दर वाढवल्यास तुमचे काम मजुरांना सर्वात आधी दिसेल.';

  @override
  String get rateRaiseNoteSub => 'Raising the pay puts your work first.';

  @override
  String get rateStepBids => '२. मजुरांना बोली लावू द्या?';

  @override
  String get rateStepBidsSub => 'Allow bids?';

  @override
  String get yesWord => 'हो';

  @override
  String get yesWordSub => 'Yes';

  @override
  String get noWord => 'नाही';

  @override
  String get noWordSub => 'No';

  @override
  String get allowBidsNote =>
      'हो निवडल्यास मजूर स्वतःचा दर सांगू शकतात. तुम्ही मान्य किंवा नाकारू शकता.';

  @override
  String get rateStepLimit => '३. किती वेळ उघडे ठेवायचे?';

  @override
  String get rateStepLimitSub => 'Time limit';

  @override
  String limitHours(String n) {
    return '$n तास';
  }

  @override
  String get limitOneHour => '१ तास';

  @override
  String get limitMorning => 'उद्या सकाळपर्यंत';

  @override
  String get limitNote =>
      'वेळ संपल्यावर बाकी बोली बंद होतील. मजूर तुमच्या दरावर येऊ शकतात.';

  @override
  String get sendChanges => 'बदल पाठवा';

  @override
  String get sendChangesSub => 'Send changes';

  @override
  String get changesSaved => 'बदल जतन झाले. मजुरांना ॲपमध्ये दिसेल.';

  @override
  String get speakRateTimer =>
      'वजा आणि अधिक बटणाने रोजचा दर बदला. मजुरांना स्वतःचा दर सांगू द्यायचा का, आणि किती वेळ, ते निवडा. मग बदल पाठवा दाबा.';

  @override
  String get askRate => 'वेगळा दर सांगा';

  @override
  String get askRateSub => 'Ask a different rate';

  @override
  String get askRateTitle => 'तुम्हाला रोज किती दर हवा?';

  @override
  String get askRateTitleSub => 'What pay do you want per day?';

  @override
  String bidSaved(String rate) {
    return 'तुम्ही $rate सांगितले. मालकाला ॲपमध्ये दिसेल.';
  }

  @override
  String bidWaiting(String rate) {
    return 'तुम्ही $rate सांगितले · मालकाचे उत्तर बाकी';
  }

  @override
  String bidRefused(String rate, String pay) {
    return 'मालकाने $rate मान्य केले नाही. तुम्ही $pay वर येऊ शकता.';
  }

  @override
  String bidsOpenTill(String time) {
    return 'बोली $time पर्यंत';
  }

  @override
  String payRaised(String old, String now) {
    return 'दर वाढवला $old → $now';
  }

  @override
  String get mapTitle => 'जवळपास नकाशा';

  @override
  String get mapTitleSub => 'Nearby work and workers';

  @override
  String get mapTabWork => 'कामे';

  @override
  String get mapTabWorkers => 'मजूर';

  @override
  String get mapTabVehicles => 'गाड्या';

  @override
  String get mapAll => 'सर्व';

  @override
  String get mapDistance => 'अंतर';

  @override
  String mapKm(String n) {
    return '$n कि.मी.';
  }

  @override
  String mapJobsIn(String n, String km) {
    return '$km कि.मी. मध्ये $n कामे';
  }

  @override
  String mapWorkersIn(String n, String km, int c) {
    return '$km कि.मी. मध्ये $n मजूर';
  }

  @override
  String get mapYourVillage => 'तुमचे गाव';

  @override
  String get mapView => 'पहा';

  @override
  String get mapCallWorkers => 'बोलवा';

  @override
  String mapWorkersHere(String n, String place, int c) {
    return '$n मजूर · $place';
  }

  @override
  String get mapNothing => 'इथे काही नाही. अंतर वाढवून पहा.';

  @override
  String get mapNoVillage => 'नकाशा पाहण्यासाठी प्रोफाइलमध्ये तुमचे गाव टाका.';

  @override
  String get mapVehiclesSoon => 'गाड्या लवकरच नकाशावर दिसतील.';

  @override
  String get homeMap => 'नकाशा';

  @override
  String get homeMapSub => 'Map';

  @override
  String get speakMap =>
      'नकाशावर तुमच्या गावाजवळची कामे आणि मजूर दिसतात. वर कामे किंवा मजूर निवडा, मग कामाचा प्रकार आणि अंतर. अधिक पाहण्यासाठी खुणेवर दाबा.';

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
      'तुम्ही ऑफलाइन आहात. बुकिंग मिळवण्यासाठी ऑनलाइन व्हा.';

  @override
  String get driverOfflineNoteSub =>
      'You are offline. Go online to get bookings.';

  @override
  String get newBooking => 'नवीन बुकिंग';

  @override
  String get newBookingSub => 'New booking';

  @override
  String bookingRoute(String n, String from, int c) {
    return '$n मजूर · $from → शेत';
  }

  @override
  String bookingDetails(String when, String km, String away) {
    return '$when · $km · तुमच्यापासून $away';
  }

  @override
  String bookingDetailsShort(String when, String km) {
    return '$when · $km';
  }

  @override
  String get acceptRide => 'स्वीकारा';

  @override
  String get rideNo => 'नको';

  @override
  String get rideAccepted => 'फेरी स्वीकारली. शेतकऱ्याला ॲपमध्ये दिसेल.';

  @override
  String get currentTrip => 'आताची फेरी';

  @override
  String get currentTripSub => 'Current trip';

  @override
  String stopsDone(String done, String all) {
    return '$done / $all थांबे';
  }

  @override
  String stopWorkers(String n, int c) {
    return '$n मजूर';
  }

  @override
  String get stopDropAll => 'सर्वांना उतरवा';

  @override
  String get stopDropAllSub => 'Drop all';

  @override
  String get tickNote => 'मजूर बसल्यावर टिक करा. शेतकऱ्याला ॲपमध्ये दिसेल.';

  @override
  String get tickNoteSub => 'Tick when workers get in.';

  @override
  String tripDone(String fare) {
    return 'फेरी पूर्ण. आजच्या कमाईत ₹$fare जोडले.';
  }

  @override
  String get noTrip => 'आता कोणतीही फेरी नाही.';

  @override
  String get todayEarned => 'आजची कमाई';

  @override
  String get todayTrips => 'आजच्या फेऱ्या';

  @override
  String get showRoad => 'रस्ता दाखवा (GPS)';

  @override
  String get showRoadSub => 'Show the road';

  @override
  String get callBooker => 'शेतकऱ्याला कॉल';

  @override
  String get changeVehicle => 'माझी गाडी बदला';

  @override
  String get changeVehicleSub => 'Change my vehicle';

  @override
  String get vehicleTitle => 'माझी गाडी';

  @override
  String get vehicleTitleSub => 'My vehicle';

  @override
  String get vehicleStepType => 'कोणती गाडी?';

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
    return '$n लोकांपर्यंत';
  }

  @override
  String get vehicleStepSeats => 'किती लोक बसतात?';

  @override
  String get vehicleStepSeatsSub => 'How many people can sit?';

  @override
  String get vehicleStepNumber => 'गाडी नंबर';

  @override
  String get vehicleStepNumberSub => 'Vehicle number';

  @override
  String get vehicleNumberHint => 'MH 32 AB 1234';

  @override
  String get vehicleNumberWrong => 'नंबर तपासा, जसे MH 32 AB 1234.';

  @override
  String get vehicleStepRate => 'तुमचा दर प्रति कि.मी.';

  @override
  String get vehicleStepRateSub => 'Your rate per km';

  @override
  String vehicleRateExample(String fare, String min) {
    return '१० कि.मी. फेरी: $fare (किमान $min)';
  }

  @override
  String get vehicleSave => 'गाडी जतन करा';

  @override
  String get vehicleSaveSub => 'Save vehicle';

  @override
  String get vehicleSaved => 'गाडी जतन झाली.';

  @override
  String perKm(String rate) {
    return '$rate / कि.मी.';
  }

  @override
  String get speakDriver =>
      'ही चालकाची स्क्रीन आहे. वरच्या बटणाने ऑनलाइन किंवा ऑफलाइन व्हा. नवीन बुकिंग स्वीकारा किंवा नको म्हणा. फेरीत मजूर बसले की प्रत्येक थांब्यावर टिक करा. रस्ता दाखवा दाबल्यावर गूगल मॅप उघडतो.';

  @override
  String get speakVehicle =>
      'तुमच्या गाडीची माहिती द्या: कोणती गाडी, किती लोक बसतात, गाडी नंबर आणि प्रति किलोमीटर दर. मग गाडी जतन करा दाबा.';

  @override
  String get bookTitle => 'गाडी बुक करा';

  @override
  String get bookTitleSub => 'Book a vehicle for workers';

  @override
  String get bookStepVehicle => '१. कोणती गाडी?';

  @override
  String get bookStepVehicleSub => 'Which vehicle?';

  @override
  String seatsN(String n) {
    return '$n जागा';
  }

  @override
  String get bookStepRoute => '२. कोठून — कोठे?';

  @override
  String get bookStepRouteSub => 'From — to';

  @override
  String get bookPickupNote => 'पिकअप · मजूर इथे थांबतात';

  @override
  String get bookChange => 'बदला';

  @override
  String get bookFarm => 'माझे शेत';

  @override
  String bookFarmKm(String km) {
    return 'माझे शेत · $km';
  }

  @override
  String get bookFarmNote => 'ड्रॉप · सर्व इथे उतरतात';

  @override
  String get bookStepDrivers => '३. जवळचे चालक';

  @override
  String get bookStepDriversSub => 'Nearby drivers';

  @override
  String driverMinutes(String rating, String min) {
    return '★ $rating · $min मिनिटे दूर';
  }

  @override
  String driverMinutesNew(String min) {
    return 'नवीन · $min मिनिटे दूर';
  }

  @override
  String get noDrivers =>
      'जवळ या गाडीचा कोणी चालक ऑनलाइन नाही. दुसरी गाडी निवडा किंवा थोड्या वेळाने पहा.';

  @override
  String get bookPickupPick => 'मजूर कोणत्या गावात थांबतील ते निवडा';

  @override
  String bookButton(String fare) {
    return 'बुक करा · $fare';
  }

  @override
  String get bookDone => 'बुक झाले. चालकाला ॲपमध्ये दिसेल.';

  @override
  String get bookNoJob => 'आधी काम टाका, मग त्या मजुरांसाठी गाडी बुक करा.';

  @override
  String get bookVehicleBtn => 'गाडी बुक करा';

  @override
  String get bookVehicleBtnSub => 'Book vehicle';

  @override
  String rideWaiting(String name) {
    return '$name स्वीकारण्याची वाट';
  }

  @override
  String rideConfirmed(String name, String vehicle) {
    return '$name येत आहे · $vehicle';
  }

  @override
  String ridePickupAt(String time, String place) {
    return 'पिकअप $time · $place';
  }

  @override
  String rideDeclined(String name) {
    return '$name यांनी नकार दिला. दुसरा चालक बुक करा.';
  }

  @override
  String get rideCancel => 'गाडी रद्द करा';

  @override
  String get rideCancelled => 'गाडी रद्द झाली.';

  @override
  String get callDriver => 'चालकाला कॉल';

  @override
  String rideForWorkers(String time, String place) {
    return 'गाडी: पिकअप $time · $place';
  }

  @override
  String get speakBook =>
      'तुमच्या मजुरांसाठी गाडी बुक करा. आधी ऑटो, पिकअप किंवा ट्रॉली निवडा. मग मजूर थांबतील ते गाव तपासा. मग चालक निवडा; प्रत्येकाचे भाडे आणि किती मिनिटे दूर ते दिसते. बुक करा दाबा.';

  @override
  String get trackTitle => 'गाडी येत आहे';

  @override
  String get trackTitleSub => 'Your ride to work · live GPS';

  @override
  String trackMinutes(String n) {
    return '$n मिनिटांत';
  }

  @override
  String trackMinutesSub(String n, String km) {
    return 'Arrives in $n min · $km';
  }

  @override
  String get trackNotYet => 'चालक अजून निघाला नाही';

  @override
  String trackToFarm(String n) {
    return 'शेताकडे जात आहे · $n मिनिटे';
  }

  @override
  String get trackYouHere => 'तुम्ही इथे';

  @override
  String get trackPickupHere => 'पिकअप';

  @override
  String get trackFarm => 'शेत';

  @override
  String trackSeats(String n, String all) {
    return '$all पैकी $n जागा भरल्या';
  }

  @override
  String trackPickupNote(String time, String place) {
    return 'पिकअप $time · $place';
  }

  @override
  String get trackPickupNoteSub => 'Be at the pickup point on time';

  @override
  String get atPickup => 'मी पिकअपला आहे';

  @override
  String get atPickupSub => 'I\'m at pickup';

  @override
  String get atPickupSaved => 'जतन झाले. चालकाला तुम्ही थांबल्याचे दिसेल.';

  @override
  String get atPickupDone => 'चालकाला तुम्ही थांबल्याचे दिसते.';

  @override
  String get trackNone => 'या कामासाठी कोणतीही गाडी येत नाही.';

  @override
  String get trackVehicle => 'गाडी कुठे आहे';

  @override
  String stopWaiting(String n) {
    return '$n थांबले';
  }

  @override
  String get speakTrack =>
      'या स्क्रीनवर तुमची गाडी कुठे आहे आणि पिकअपला किती मिनिटांत येईल ते दिसते. वेळेवर पिकअपला पोहोचा. पोहोचल्यावर मी पिकअपला आहे दाबा, म्हणजे चालकाला कळेल.';

  @override
  String mapVehiclesIn(String n, String km) {
    return '$km कि.मी. मध्ये $n गाड्या ऑनलाइन';
  }

  @override
  String mapVehiclesHere(String n, String type, String place) {
    return '$n $type ऑनलाइन · $place';
  }

  @override
  String get mapBook => 'बुक करा';

  @override
  String get roleDriver => 'चालक';

  @override
  String get driverHuge => 'चालक स्क्रीन';

  @override
  String get driverHugeSub => 'Bookings, trips, earnings';

  @override
  String get speakHomeDriver =>
      'तुम्ही गाडी चालवता. ऑनलाइन होण्यासाठी, बुकिंग पाहण्यासाठी, थांबे टिक करण्यासाठी आणि आजची कमाई पाहण्यासाठी जांभळे बटण दाबा.';

  @override
  String pushNewJobTitle(String work) {
    return 'नवीन काम: $work';
  }

  @override
  String pushNewJobBody(String rate, String place, String km, String when) {
    return 'रोज $rate · $place · $km कि.मी. · $when';
  }

  @override
  String pushPayRaisedTitle(String work) {
    return 'दर वाढवला: $work';
  }

  @override
  String pushPayRaisedBody(String old, String rate, String place, String when) {
    return '$old → रोज $rate · $place · $when';
  }

  @override
  String get pushJobCancelledTitle => 'काम रद्द झाले';

  @override
  String pushJobCancelledBody(String work, String when) {
    return 'शेतकऱ्याने $when चे $work रद्द केले. ॲपमध्ये दुसरे काम शोधा.';
  }

  @override
  String get pushBidAcceptedTitle => 'तुमचा दर मान्य झाला';

  @override
  String pushBidAcceptedBody(String work, String amount, String when) {
    return '$work $amount ला · $when. तुम्ही येत आहात.';
  }

  @override
  String get pushBidRefusedTitle => 'दर मान्य झाला नाही';

  @override
  String pushBidRefusedBody(String work) {
    return '$work: तुम्ही शेतकऱ्याच्या दराने येऊ शकता.';
  }

  @override
  String pushWorkerComingTitle(String name) {
    return '$name येत आहे';
  }

  @override
  String pushWorkerComingBody(
    String work,
    String when,
    String taken,
    String needed,
  ) {
    return '$work · $when · $needed पैकी $taken येत आहेत';
  }

  @override
  String pushNewBidTitle(String amount) {
    return 'नवीन दर मागितला: $amount';
  }

  @override
  String pushNewBidBody(String name, String work, String when) {
    return '$name · $work · $when. मान्य किंवा नाकारण्यासाठी उघडा.';
  }

  @override
  String pushWorkerCancelledTitle(String name) {
    return '$name येणार नाही';
  }

  @override
  String pushWorkerCancelledBody(String work, String when) {
    return '$work · $when. ही जागा दुसरे कामगार घेऊ शकतात.';
  }

  @override
  String get pushReconfirmTitle => 'अजून येत आहात का?';

  @override
  String pushReconfirmBody(String work, String when) {
    return 'शेतकऱ्याने $work · $when बदलले. उघडा आणि येत आहात का ते सांगा.';
  }

  @override
  String pushRideBookedTitle(String fare) {
    return 'नवीन बुकिंग · $fare';
  }

  @override
  String pushRideBookedBody(String workers, String place, String when) {
    return '$workers कामगार · पिकअप $place · $when';
  }

  @override
  String get pushRideAcceptedTitle => 'गाडी नक्की झाली';

  @override
  String pushRideAcceptedBody(String name, String place, String when) {
    return '$name $place येथून घेईल · $when';
  }

  @override
  String pushRidePickupTitle(String work) {
    return '$work साठी गाडी';
  }

  @override
  String pushRidePickupBody(String place, String when) {
    return '$place येथे थांबा · $when';
  }

  @override
  String get pushRideDeclinedTitle => 'चालकाने नाही म्हटले';

  @override
  String pushRideDeclinedBody(String name) {
    return '$name येऊ शकत नाही. दुसरा चालक बुक करा.';
  }

  @override
  String get pushRideCancelledTitle => 'बुकिंग रद्द झाले';

  @override
  String pushRideCancelledBody(String place, String when) {
    return '$place · $when चा पिकअप रद्द झाला.';
  }

  @override
  String get pushView => 'उघडा';

  @override
  String get stMissed => 'चुकले / संपले';

  @override
  String get noOneAccepted => 'हे काम कोणी स्वीकारले नाही.';

  @override
  String get stCancelledByYou => 'तुम्ही रद्द केले';

  @override
  String get droppedOut => 'सोडून गेले';

  @override
  String get droppedOutSub => 'Dropped out';

  @override
  String droppedLine(String when, String reason) {
    return '$when · $reason';
  }

  @override
  String get noNewWork => 'नवीन काम नाही';

  @override
  String get noNewWorkSub => 'No new work';

  @override
  String get onlyYourTypes => 'फक्त तुमच्या कामाचे प्रकार दाखवत आहे';

  @override
  String get seeAllWork => 'सर्व काम पहा';

  @override
  String get onlyYourTypesNote => 'जवळ दुसरे काम उपलब्ध आहे.';

  @override
  String get editProfileTitle => 'नाव आणि गाव';

  @override
  String get editProfileTitleSub => 'Name and village';

  @override
  String get editProfileRow => 'नाव किंवा गाव बदला';

  @override
  String get villageGoneNote =>
      'तुमचे गाव आता यादीत नाही. कृपया तुमचे गाव पुन्हा निवडा.';

  @override
  String get rateStepTime => 'सुरू होण्याची वेळ';

  @override
  String get rateStepTimeSub => 'Start time';

  @override
  String get timeChangeNote =>
      'आधीच येणाऱ्या कामगारांना अजून येत आहात का ते विचारले जाईल.';

  @override
  String timeChanged(String when) {
    return 'शेतकऱ्याने वेळ बदलून $when केली.';
  }

  @override
  String get timeChangedNote =>
      'तुम्ही अजून येत आहात का? तुम्ही स्ट्राइकशिवाय रद्द करू शकता.';
}
