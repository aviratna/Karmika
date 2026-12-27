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
  String get speakInstead => 'Complaint';

  @override
  String get speakInsteadSub => 'Speak or write';

  @override
  String get callHelp => 'Call help';

  @override
  String get callHelpSub => 'Call for help';

  @override
  String get workTypeTitle => 'Which work?';

  @override
  String get workTypeSub => 'Tap a picture';

  @override
  String get verifyBanner => 'Want a permanent job? Get verified';

  @override
  String get verifyBannerSub => 'To see shop & permanent jobs';

  @override
  String get workTypeSave => 'Save my work types';

  @override
  String get workTypeSaveSub => '';

  @override
  String workTypeChosen(String count) {
    return '$count chosen';
  }

  @override
  String get workTypeSaved =>
      'Saved. Open \"I need work\" to see work near you.';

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
  String jobWorkSub(String workEn, String count, int c) {
    String _temp0 = intl.Intl.pluralLogic(
      c,
      locale: localeName,
      other: '$count workers needed',
      one: '$count worker needed',
    );
    return '$_temp0';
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
  String get acceptedTitle => 'Saved. The farmer will see it in the app.';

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
    int c,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      c,
      locale: localeName,
      other: '$count workers needed',
      one: '$count worker needed',
    );
    return 'New work. $work. $_temp0. $rate rupees per day. $when. $place, $km kilometres away. To accept, press I will come.';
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
  String get sentTitle => 'Saved. Nearby workers will see it in the app.';

  @override
  String get sentSub => 'Tap to see who accepted';

  @override
  String get speakPostNeed =>
      'Ask for workers. First pick the work. Then how many workers, which day, and pay per day. Then press Send.';

  @override
  String get previewTitle => 'Screen preview';

  @override
  String get previewSub => 'Demo data · for testing only';

  @override
  String get cancelWork => 'Cancel work';

  @override
  String get cancelWorkSub => '';

  @override
  String get goBack => 'Go back';

  @override
  String get goBackSub => '';

  @override
  String get callHelpCentre => 'Call help centre';

  @override
  String get recordOptional => 'Speak (optional)';

  @override
  String get recordedAgain => 'Voice recorded ✓ (again)';

  @override
  String get recordingNow => 'Recording… tap to stop';

  @override
  String kmShort(String km) {
    return '$km km';
  }

  @override
  String jobsDone(String n) {
    return '$n jobs';
  }

  @override
  String workerN(String n) {
    return 'Worker $n';
  }

  @override
  String get callAria => 'Call';

  @override
  String get myProfile => 'My profile';

  @override
  String get responsesTitle => 'Who is coming?';

  @override
  String confirmedOf(String done, String need) {
    return '$done of $need confirmed';
  }

  @override
  String get bidEndsIn => 'Bids close in';

  @override
  String durationHM(String h, String m) {
    return '$h h $m min';
  }

  @override
  String tabAccepted(String n) {
    return 'Accepted ($n)';
  }

  @override
  String tabBids(String n) {
    return 'Bids ($n)';
  }

  @override
  String get asked => 'asked';

  @override
  String get noBids => 'No bids waiting';

  @override
  String get noOneYet =>
      'No one has accepted yet. Nearby workers see your work in the app.';

  @override
  String newAccept(String name) {
    return '$name accepted the work';
  }

  @override
  String get newAcceptSub => '';

  @override
  String bidAccepted(String name) {
    return '$name\'s bid accepted';
  }

  @override
  String get acceptBid => 'Accept bid';

  @override
  String get rejectBid => 'Reject bid';

  @override
  String get startWork => 'Start work';

  @override
  String get startWorkSub => 'Show code';

  @override
  String get changeRate => 'Change price / time';

  @override
  String get changeRateSub => '';

  @override
  String speakResponses(String done, String need) {
    return '$done of $need workers have accepted. When workers reach the farm, press Start work and tell them the code.';
  }

  @override
  String get cancelTitle => 'Cancel work';

  @override
  String get cancelSub => 'Cancel or reject this work';

  @override
  String get pickReason => 'Pick a reason';

  @override
  String get pickReasonSub => '';

  @override
  String get rwHome => 'Personal / family work';

  @override
  String get rwHomeSub => '';

  @override
  String get rwIll => 'Not feeling well';

  @override
  String get rwIllSub => '';

  @override
  String get rwOther => 'Got other work';

  @override
  String get rwOtherSub => '';

  @override
  String get rwTransport => 'No transport';

  @override
  String get rwTransportSub => '';

  @override
  String get rfPlan => 'Plan changed';

  @override
  String get rfPlanSub => '';

  @override
  String get rfRain => 'Rain / weather';

  @override
  String get rfRainSub => '';

  @override
  String get rfHave => 'Already have workers';

  @override
  String get rfHaveSub => '';

  @override
  String get rfCrop => 'Crop not ready';

  @override
  String get rfCropSub => '';

  @override
  String ruleWorkerFree(String h) {
    return 'No penalty if you cancel $h+ hours before work starts.';
  }

  @override
  String ruleWorkerFreeSub(String h) {
    return '';
  }

  @override
  String ruleWorkerLate(String h, String n) {
    return 'Work starts in less than $h hours: cancelling now gives $n strike.';
  }

  @override
  String ruleWorkerLateSub(String h, String n) {
    return '';
  }

  @override
  String get ruleFarmer =>
      'If you cancel, the workers who accepted will see it in the app.';

  @override
  String get ruleFarmerSub => '';

  @override
  String get cancelBtn => 'Cancel';

  @override
  String get cancelledToldFarmer =>
      'Cancelled. The farmer sees it on Who is coming.';

  @override
  String get cancelledToldWorkers =>
      'Cancelled. The workers will see it in the app.';

  @override
  String get cancelledSub => '';

  @override
  String strikeAdded(String n) {
    return '$n strike added';
  }

  @override
  String rateLine(String place, String rate) {
    return '$rate/day · $place';
  }

  @override
  String get speakCancel =>
      'Cancel work. Pick a reason, then press the red Cancel button. The other side will see it in the app.';

  @override
  String get noShowWarnTitle => 'Warning!';

  @override
  String get noShowWarnSub => 'You missed work';

  @override
  String noShowBlockedTitle(String days) {
    return 'Account blocked for $days days';
  }

  @override
  String noShowBlockedSub(String days) {
    return '';
  }

  @override
  String noShowWarnBody(String days, String max, String n) {
    return 'You did not come to $n jobs without telling. At $max strikes the app is blocked for $days days.';
  }

  @override
  String noShowWarnBodySub(String days, String max, String n) {
    return '';
  }

  @override
  String noShowBlockedBody(String date, String n) {
    return 'You missed $n jobs without telling. The app opens again on $date.';
  }

  @override
  String noShowBlockedBodySub(String date, String n) {
    return '';
  }

  @override
  String strikesLine(String max, String n) {
    return '$n / $max strikes';
  }

  @override
  String get rules => 'Rules';

  @override
  String get rulesSub => '';

  @override
  String rule1(String h) {
    return 'Cancel $h+ hours before: no strike.';
  }

  @override
  String rule1Sub(String h) {
    return '';
  }

  @override
  String rule2(String days, String max) {
    return 'No-show without telling = 1 strike. $max strikes = $days-day block.';
  }

  @override
  String rule2Sub(String days, String max) {
    return '';
  }

  @override
  String rule3(String d) {
    return '$d days of showing up clears one strike.';
  }

  @override
  String rule3Sub(String d) {
    return '';
  }

  @override
  String get understand => 'I understand';

  @override
  String get understandSub => '';

  @override
  String get mistakeCall => 'Mistake? Call help';

  @override
  String speakNoShowWarn(String h, String n) {
    return 'Warning. You did not come to $n jobs without telling. If you cannot come, cancel $h hours before. Then there is no strike.';
  }

  @override
  String speakNoShowBlocked(String date) {
    return 'Your account is blocked. The app opens again on $date. If this is a mistake, call help.';
  }

  @override
  String get reviewTitle => 'How was the work?';

  @override
  String get reviewSub => 'Rate after work · 10 seconds';

  @override
  String rateWho(String name) {
    return 'Rate $name';
  }

  @override
  String get faceGood => 'Good';

  @override
  String get faceOk => 'Okay';

  @override
  String get faceBad => 'Bad';

  @override
  String get whatGood => 'What was good?';

  @override
  String get whatBad => 'What went wrong?';

  @override
  String get tapAllSub => '';

  @override
  String get pickFace => 'Pick one face above';

  @override
  String get tagFwGood1 => 'Came on time';

  @override
  String get tagFwGood2 => 'Good work';

  @override
  String get tagFwGood3 => 'Hardworking';

  @override
  String get tagFwGood4 => 'Will hire again';

  @override
  String get tagFwBad1 => 'Came late';

  @override
  String get tagFwBad2 => 'Work left half done';

  @override
  String get tagFwBad3 => 'Left early';

  @override
  String get tagFwBad4 => 'Bad behaviour';

  @override
  String get tagWfGood1 => 'Paid on time';

  @override
  String get tagWfGood2 => 'Good behaviour';

  @override
  String get tagWfGood3 => 'Water / shade given';

  @override
  String get tagWfGood4 => 'Same work as promised';

  @override
  String get tagWfBad1 => 'Paid late';

  @override
  String get tagWfBad2 => 'Paid less';

  @override
  String get tagWfBad3 => 'Made to do extra work';

  @override
  String get tagWfBad4 => 'Bad behaviour';

  @override
  String get bigProblem => 'Big problem? File a complaint →';

  @override
  String get thanks => 'Thank you!';

  @override
  String get thanksSub => 'Shown after both sides rate';

  @override
  String get ratingHiddenNote =>
      'Ratings show only after both sides rate — no one can take revenge.';

  @override
  String get ratingHiddenNoteSub => '';

  @override
  String get appHelpLink => 'App suggestion / help';

  @override
  String get speakReview =>
      'How was the work? Press one face: good, okay or bad. Then tap what fits and press Send.';

  @override
  String get helpTitle => 'Help and complaints';

  @override
  String get helpSub => 'Help, complaint or idea';

  @override
  String danger(String num) {
    return 'In danger? Call $num now';
  }

  @override
  String dangerSub(String num) {
    return '';
  }

  @override
  String get whatHappened => 'What happened?';

  @override
  String get whatHappenedSub => '';

  @override
  String get cPay => 'Not paid';

  @override
  String get cPaySub => 'Not paid / paid less';

  @override
  String get cBehave => 'Misbehaviour';

  @override
  String get cBehaveSub => 'Misbehaviour / unsafe';

  @override
  String get cApp => 'App problem';

  @override
  String get cAppSub => '';

  @override
  String get cIdea => 'New idea';

  @override
  String get cIdeaSub => 'Idea to improve';

  @override
  String get speakWords => 'Speak';

  @override
  String get speakWordsSub => 'Tell us in your own words';

  @override
  String get recordedTick => 'Voice recorded ✓';

  @override
  String get recordedTickSub => 'Tap to record again';

  @override
  String get myComplaints => 'My complaints';

  @override
  String get myComplaintsSub => 'Status';

  @override
  String get statusNew => 'Received';

  @override
  String get statusOpen => 'Being checked';

  @override
  String get statusDone => 'Solved';

  @override
  String complaintReceived(String h) {
    return 'Received · we will call you within $h hours';
  }

  @override
  String complaintReceivedSub(String h) {
    return '';
  }

  @override
  String get noComplaints => 'No complaints yet';

  @override
  String daysAgo(String n) {
    return '$n days ago';
  }

  @override
  String speakHelp(String num) {
    return 'Help and complaints. If you are in danger, press the red button to call $num. Otherwise pick what happened, speak, and press Send.';
  }

  @override
  String get startTitle => 'Start work';

  @override
  String get startSub => 'Show this code';

  @override
  String get atFarm => 'You are at the farm ✓';

  @override
  String atFarmSub(String work) {
    return 'GPS: inside your farm area · $work';
  }

  @override
  String get notAtFarm => 'You are not at the farm';

  @override
  String notAtFarmSub(String m) {
    return 'GPS: $m m from your farm pin';
  }

  @override
  String get tellCode => 'Tell this code to each worker';

  @override
  String get tellCodeSub => '';

  @override
  String codeChanges(String min) {
    return 'Code changes every $min min';
  }

  @override
  String codeChangesSub(String min) {
    return '';
  }

  @override
  String get newCode => 'New code';

  @override
  String get seeAttendance => 'See attendance';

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
    return 'Tell this code to each worker: $code. The code changes every $min minutes.';
  }

  @override
  String get checkInTitle => 'Check in';

  @override
  String get checkInSub => 'Check in at the farm';

  @override
  String get nearFarm => 'You are near the farm ✓';

  @override
  String nearFarmDist(String m) {
    return '$m m away · GPS accurate';
  }

  @override
  String get nearFarmSub => 'Within the farm area · works without internet';

  @override
  String get farFromFarm => 'You are far from the farm';

  @override
  String farFromFarmSub(String limit, String m) {
    return 'Come within $limit m of the farm ($m m now)';
  }

  @override
  String get mockGps => 'Fake GPS app found. Turn it off to check in.';

  @override
  String get mockGpsSub => '';

  @override
  String get enterCode => 'Enter the code the farmer tells you';

  @override
  String get enterCodeSub => '';

  @override
  String get wrongCode => 'Wrong code — ask again';

  @override
  String get wrongCodeSub => '';

  @override
  String get checkedIn => 'Checked in!';

  @override
  String get checkedInSub => 'Time and place saved';

  @override
  String get farmerWillEnd =>
      'When work ends, the farmer will press \"Work finished\"';

  @override
  String get savedOffline => 'No internet — saved on phone, will send later';

  @override
  String get deleteKey => 'Delete';

  @override
  String get speakCheckIn =>
      'Check in. Ask the farmer for the code and type it on the number pad.';

  @override
  String get attendTitle => 'Today\'s attendance';

  @override
  String attendSub(String work) {
    return 'Attendance · $work';
  }

  @override
  String get tagCode => 'Code';

  @override
  String get tagVehicle => 'Vehicle';

  @override
  String get tagYou => 'You';

  @override
  String get tagNo => 'No';

  @override
  String howCode(String t) {
    return 'Present $t · GPS ✓';
  }

  @override
  String howVehicle(String t) {
    return 'Came by vehicle $t';
  }

  @override
  String howManual(String t) {
    return 'You marked $t · GPS ✓';
  }

  @override
  String get howAbsent => 'Not here yet';

  @override
  String get legendCode => 'Code = worker entered your code';

  @override
  String get legendVehicle => 'Vehicle = driver ticked pickup';

  @override
  String get legendYou =>
      'You = you marked (no smartphone) · tap a row to change';

  @override
  String get confirmAttend => 'Confirm attendance';

  @override
  String attendLocked(String n) {
    return 'Attendance confirmed · $n present';
  }

  @override
  String absentLine(String min, String names) {
    return '$names: not here → no-show after $min min';
  }

  @override
  String get allHere => 'Everyone is here';

  @override
  String get workFinished => 'Work finished';

  @override
  String speakAttend(String n, String need) {
    return 'Today\'s attendance. $n of $need workers are here. Tap a name to mark a worker without a phone. Then press Confirm attendance.';
  }

  @override
  String get receiptTitle => 'Work finished';

  @override
  String get receiptSub => 'Check and confirm';

  @override
  String get startWord => 'Start';

  @override
  String get endWord => 'End';

  @override
  String get startProof => 'Code ✓ GPS ✓';

  @override
  String get endProof => 'Farmer ✓ GPS ✓';

  @override
  String get totalTime => 'Total time';

  @override
  String get placeWord => 'Place';

  @override
  String get farmWord => 'farm';

  @override
  String get toGet => 'You get';

  @override
  String get isCorrect => 'Is this correct?';

  @override
  String get isCorrectSub => '';

  @override
  String get correct => 'Correct';

  @override
  String get wrong => 'Wrong';

  @override
  String autoAccept(String h) {
    return 'No answer in $h hours = accepted.';
  }

  @override
  String autoAcceptSub(String h) {
    return '';
  }

  @override
  String get whatWrong => 'What is wrong?';

  @override
  String get whatWrongSub => '';

  @override
  String get dTime => 'Time wrong';

  @override
  String get dPay => 'Paid less';

  @override
  String get dWork => 'Extra work';

  @override
  String get sendComplaint => 'Send complaint';

  @override
  String get disputeFiled => 'Complaint filed · team will call both';

  @override
  String get disputeFiledSub =>
      'We compare the saved GPS times and code check-in, then decide fairly.';

  @override
  String get receiptSent => 'Receipt saved. It is in the app.';

  @override
  String get receiptSentSub => '';

  @override
  String smsText(
    String amount,
    String end,
    String no,
    String place,
    String start,
    String work,
  ) {
    return 'Kaam Mitra receipt: $work, $place. $start to $end. Wage $amount. Receipt no. $no';
  }

  @override
  String get giveRating => 'Give rating →';

  @override
  String speakReceipt(String amount, String hours) {
    return 'Work finished. You worked $hours. You get $amount rupees. If this is correct, press Correct. If not, press Wrong.';
  }

  @override
  String get loginTitle => 'Your mobile number';

  @override
  String get loginSub => 'We will send a code by SMS';

  @override
  String get sendCode => 'Send code';

  @override
  String get otpTitle => 'Enter the SMS code';

  @override
  String otpSub(String phone) {
    return 'Code sent to $phone';
  }

  @override
  String get otpWrong => 'Wrong code — try again';

  @override
  String get resend => 'Send again';

  @override
  String resendIn(String s) {
    return 'Send again in $s s';
  }

  @override
  String get changeNumber => 'Change number';

  @override
  String get speakLogin =>
      'Type your mobile number on the number pad, then press Send code.';

  @override
  String get speakOtp =>
      'We sent a code by SMS. Type the code on the number pad.';

  @override
  String get signupTitle => 'About you';

  @override
  String get signupSub => 'Only what is needed to find work';

  @override
  String get yourName => 'Your name';

  @override
  String get yourNameSub => '';

  @override
  String get yourVillage => 'Your village';

  @override
  String get yourVillageSub => '';

  @override
  String get consentMain =>
      'I agree that my number, name and village are used to match work.';

  @override
  String get consentMore =>
      'Location is used only at check-in, check-out and during a ride. You can delete your data any time.';

  @override
  String get consentMoreSub => '';

  @override
  String get continueBtn => 'Continue';

  @override
  String get speakSignup =>
      'Tell us your name and village. Then tick the box to agree and press Continue.';

  @override
  String get profileTitle => 'My profile';

  @override
  String get profileSub => 'Settings';

  @override
  String get languageLabel => 'Language';

  @override
  String get myWorkTypes => 'My work types';

  @override
  String get eshramTitle => 'e-Shram card number (UAN)';

  @override
  String get eshramScreenTitle => 'e-Shram number';

  @override
  String get eshramSub => 'UAN · optional · from your e-Shram card';

  @override
  String get eshramWhy => 'Helps us register you for e-Shram benefits later.';

  @override
  String get eshramNotAadhaar =>
      'This is NOT your Aadhaar number. Do not enter Aadhaar.';

  @override
  String get eshramNotAadhaarSub => '';

  @override
  String get eshramLooksAadhaar =>
      'This looks like an Aadhaar number. Please check your e-Shram card.';

  @override
  String get eshramLooksAadhaarSub => '';

  @override
  String get eshramConfirm => 'Yes, this is from the e-Shram card';

  @override
  String get eshram12 => 'Enter all 12 digits';

  @override
  String get addBtn => 'Add';

  @override
  String get changeBtn => 'Change';

  @override
  String get removeBtn => 'Remove';

  @override
  String get saveBtn => 'Save';

  @override
  String get notAdded => 'Not added';

  @override
  String get deleteAccount => 'Delete my account and data';

  @override
  String get deleteAccountSub => '';

  @override
  String get deleteConfirm => 'Are you sure? This cannot be undone.';

  @override
  String get deleteYes => 'Yes, delete';

  @override
  String get logout => 'Log out';

  @override
  String get speakProfile =>
      'Your profile. You can change language, your work types, add your e-Shram card number, or delete your account.';

  @override
  String get speakEshram =>
      'Type the 12-digit number from your e-Shram card. Do not type your Aadhaar number.';

  @override
  String get tooManyTries =>
      'Too many wrong codes. Ask the farmer to mark you present.';

  @override
  String get demoOtpHint => 'Test version: any code works';

  @override
  String get nameHint => 'Type or ask a helper to type';

  @override
  String get consentNeeded => 'Tick the box to continue';

  @override
  String get eshramSaved => 'e-Shram number saved';

  @override
  String get accountDeleted => 'Your account and data are deleted';

  @override
  String get errNetwork => 'No internet. Try again.';

  @override
  String get errNetworkSub => '';

  @override
  String get errBlocked => 'Your account is blocked for now';

  @override
  String get errBlockedSub => '';

  @override
  String get errJobFull => 'This work already has enough workers';

  @override
  String get errJobFullSub => '';

  @override
  String get errJobClosed => 'This work is closed';

  @override
  String get errJobClosedSub => '';

  @override
  String get errLimits => 'Please check the numbers';

  @override
  String get errLimitsSub => '';

  @override
  String get errTimePassed =>
      'That time has passed. Choose a later time or another day.';

  @override
  String get errTimePassedSub => '';

  @override
  String errTooEarlyStart(String h) {
    return 'Too early. You can start $h hours before the work time.';
  }

  @override
  String errTooEarlyStartSub(String h) {
    return '';
  }

  @override
  String get errNotYours => 'This is not your work';

  @override
  String get errNotYoursSub => '';

  @override
  String get errGeneric => 'Something went wrong. Try again.';

  @override
  String get errGenericSub => '';

  @override
  String get errNeedLocation => 'Turn on location so we can mark your farm';

  @override
  String get errNeedLocationSub => '';

  @override
  String get gpsOff => 'Location (GPS) is off or not allowed';

  @override
  String get gpsOffSub => 'Turn it on, then press Try again';

  @override
  String get tryAgain => 'Try again';

  @override
  String get gpsWeak => 'GPS is weak. Step into the open and try again.';

  @override
  String get gpsWeakSub => '';

  @override
  String checkinTooEarly(String h) {
    return 'Check-in opens $h hours before work';
  }

  @override
  String checkinTooEarlySub(String h) {
    return '';
  }

  @override
  String get checkinTooLate =>
      'Too late to check in. Ask the farmer to mark you.';

  @override
  String get checkinTooLateSub => '';

  @override
  String get noWorkFarmer => 'You have not asked for workers yet';

  @override
  String get noWorkFarmerSub => 'Press below to ask for workers';

  @override
  String get noWorkWorker => 'You have no accepted work right now';

  @override
  String get noWorkWorkerSub => 'Work alerts will come on your phone';

  @override
  String get noJobsNear => 'No new work near you right now';

  @override
  String get noJobsNearSub => 'Look again later';

  @override
  String rateLowered(String rate) {
    return 'The farmer lowered the rate to $rate. Will you still come?';
  }

  @override
  String rateLoweredSub(String rate) {
    return '';
  }

  @override
  String get stillComing => 'Yes, I will still come';

  @override
  String get receiptNotYet => 'The farmer has not finished the work yet';

  @override
  String get receiptNotYetSub => '';

  @override
  String get allRated => 'All ratings given. Thank you!';

  @override
  String get otpSendFailed => 'Could not send the code. Try again.';

  @override
  String get micSpeak => 'Speak to type';

  @override
  String get micStop => 'Stop listening';

  @override
  String get listening => 'Listening… speak now';

  @override
  String get voiceUnavailable => 'Speaking is not available here. Please type.';

  @override
  String get voiceUnavailableSub => '';

  @override
  String get grpFarm => 'Farm work';

  @override
  String get grpFarmSub => '';

  @override
  String get grpDriving => 'Driving';

  @override
  String get grpDrivingSub => '';

  @override
  String get grpBuilding => 'Building and labour';

  @override
  String get grpBuildingSub => '';

  @override
  String get grpHomeShop => 'Home and shop';

  @override
  String get grpHomeShopSub => '';

  @override
  String get grpOther => 'Something else';

  @override
  String get grpOtherSub => 'Type the work in your own words';

  @override
  String get moreWork => 'More work';

  @override
  String get pickWorkTitle => 'Choose the work';

  @override
  String get pickWorkSub => 'Tap one, or search';

  @override
  String get searchWorkHint => 'Search work…';

  @override
  String get noWorkFound => 'No work type found. Choose “Other work” below.';

  @override
  String get otherWhat => 'What work?';

  @override
  String get otherWhatSub => '';

  @override
  String get otherWhatHint => 'e.g. fence repair';

  @override
  String get otherDetails => 'A few details (optional)';

  @override
  String get otherDetailsSub => '';

  @override
  String get otherDetailsHint => 'e.g. bring a hammer';

  @override
  String get otherNeedTitle => 'Type or say what work it is';

  @override
  String get changeWork => 'Change';

  @override
  String get villageSearchHint => 'Type or say your village';

  @override
  String get villageNotFound => 'Village not in the list?';

  @override
  String villageUseTyped(String name) {
    return 'Use “$name” as my village';
  }

  @override
  String get villageChange => 'Change village';

  @override
  String get villageNoMatch =>
      'No village found. Check the spelling or use the name as typed.';

  @override
  String get voiceThinking => 'Understanding what you said…';

  @override
  String get voiceLimit => 'Speaking is used up for today. Please type.';

  @override
  String get voiceLimitSub => '';

  @override
  String get voiceNoSpeech =>
      'Could not hear you. Tap the mic and speak again.';

  @override
  String get voiceNoSpeechSub => '';

  @override
  String get voiceNetwork => 'No internet right now. Please type.';

  @override
  String get voiceNetworkSub => '';

  @override
  String get voiceConsentTitle => 'Speak instead of typing?';

  @override
  String get voiceConsentTitleSub => '';

  @override
  String get voiceConsentBody =>
      'Your voice is sent to Sarvam AI, an Indian company, only to turn it into words. Kaam Mitra does not keep your voice. Always check the words before you continue.';

  @override
  String get voiceConsentBodySub => '';

  @override
  String get voiceConsentYes => 'Yes, speak';

  @override
  String get voiceConsentNo => 'No, I will type';

  @override
  String get savedOnPhone =>
      'No internet. Saved on the phone; it will be sent by itself when the signal comes.';

  @override
  String get savedOnPhoneSub => '';

  @override
  String waitingToSend(String count) {
    return '$count waiting to be sent. Keep the phone on; no need to press again.';
  }

  @override
  String waitingToSendSub(String count) {
    return '';
  }

  @override
  String get checkInSaved => 'Check-in saved on the phone';

  @override
  String get checkInSavedSub => '';

  @override
  String get finishSaved =>
      'Work finished. Receipts go to the workers when the signal comes.';

  @override
  String get finishSavedSub => '';

  @override
  String get errSmsNotReady =>
      'SMS codes are not switched on for this number yet.';

  @override
  String get errSmsNotReadySub => '';

  @override
  String get errTooManyCodes =>
      'Too many codes asked for. Wait a few minutes and try again.';

  @override
  String get errTooManyCodesSub => '';

  @override
  String get homeMyWork => 'My work';

  @override
  String get homeMyWorkSub => '';

  @override
  String get homeMyPosts => 'Work I gave';

  @override
  String get homeMyPostsSub => '';

  @override
  String get myWorkSub => 'Work you accepted, and new work near you';

  @override
  String get myPostsSub => 'Work you asked workers for';

  @override
  String get speakMyWork =>
      'My work. At the top, see new work near you. Below is the work you accepted. Tap a job to check in or cancel.';

  @override
  String get speakMyPosts =>
      'Work I gave. Each job shows how many workers are coming. Tap a job to see who is coming, start work or take attendance.';

  @override
  String get seeNewWork => 'See new work near you';

  @override
  String get seeNewWorkSub => '';

  @override
  String get acceptedHeading => 'Work you accepted';

  @override
  String get acceptedHeadingSub => '';

  @override
  String get noAccepted => 'You have not accepted any work yet.';

  @override
  String get noAcceptedSub => '';

  @override
  String get noPosted => 'You have not asked for workers yet.';

  @override
  String get noPostedSub => '';

  @override
  String get askWorkers => 'Ask for workers';

  @override
  String get stOpen => 'Waiting for workers';

  @override
  String get stFilled => 'All workers found';

  @override
  String get stStarted => 'Work going on';

  @override
  String get stFinished => 'Finished';

  @override
  String get stCancelled => 'Cancelled';

  @override
  String get stCheckedIn => 'You checked in';

  @override
  String get stComing => 'You are going';

  @override
  String get seeReceipt => 'See receipt';

  @override
  String get callFarmer => 'Call farmer';

  @override
  String get nextWork => 'Your next work';

  @override
  String get nextWorkSub => '';

  @override
  String get confirmPay => 'Confirm pay';

  @override
  String comingOf(String done, String need) {
    return '$done of $need coming';
  }

  @override
  String placesLeft(String count, int c) {
    String _temp0 = intl.Intl.pluralLogic(
      c,
      locale: localeName,
      other: '$count places left',
      one: '$count place left',
    );
    return '$_temp0';
  }

  @override
  String get nextJob => 'Next work';

  @override
  String get nextJobSub => '';

  @override
  String jobNumberOf(String n, String total) {
    return 'Work $n of $total';
  }

  @override
  String get showAllWork => 'Show all work';

  @override
  String get showAllWorkSub => '';

  @override
  String get findingLocation => 'Finding your location…';

  @override
  String get findingLocationSub => '';

  @override
  String get findingLocationHelp =>
      'Stand in the open, away from walls. This takes up to 10 seconds.';

  @override
  String get findingLocationHelpSub => '';

  @override
  String get sending => 'Sending…';

  @override
  String get stepStartTime => 'Start time';

  @override
  String get stepStartTimeSub => '';

  @override
  String get complaintHint => 'Write or speak what happened (optional)';

  @override
  String aboutJob(String work, String when) {
    return 'About: $work, $when';
  }

  @override
  String get aboutJobSub => '';

  @override
  String get ratingNew => 'New';

  @override
  String get logoutConfirm => 'Log out?';

  @override
  String get logoutConfirmSub => '';

  @override
  String get logoutConfirmBody => 'You will need the SMS code to log in again.';

  @override
  String get logoutYes => 'Log out';

  @override
  String get roleWorker => 'Worker';

  @override
  String get roleEmployer => 'Employer';

  @override
  String get roleContractor => 'Contractor';

  @override
  String get groupWork => 'Work for my group';

  @override
  String get groupWorkSub => '';

  @override
  String get groupMyWork => 'My group\'s work';

  @override
  String get groupMyWorkSub => '';

  @override
  String get speakHomeContractor =>
      'You bring a group of workers. Press the green button to find work for your group. You say how many people you will bring.';

  @override
  String get howManyBring => 'How many people will you bring?';

  @override
  String get howManyBringSub => '';

  @override
  String get howManyCame => 'How many people came?';

  @override
  String get howManyCameSub => '';

  @override
  String get okWord => 'OK';

  @override
  String groupOf(String n) {
    return 'Group of $n';
  }

  @override
  String peopleCame(String came, String n) {
    return '$came of $n came';
  }

  @override
  String get speakHomeTabs =>
      'At the top, choose: Worker, Employer or Contractor.';

  @override
  String get speakHomeWorker =>
      'Press the green button to find work. Below it, see the work you took. For a complaint, press the microphone button. To call for help, press the black button.';

  @override
  String get speakHomeEmployer =>
      'Press the orange button to ask for workers. Below it, see the work you gave. For a complaint, press the microphone button. To call for help, press the black button.';

  @override
  String get rateTimerTitle => 'Price and time limit';

  @override
  String get rateTimerTitleSub => '';

  @override
  String get rateStepPay => '1. Pay per day';

  @override
  String get rateStepPaySub => '';

  @override
  String rateWas(String rate) {
    return 'Was $rate';
  }

  @override
  String get rateLowerWarn =>
      'If you lower the pay, workers who already accepted will be asked again.';

  @override
  String get rateLowerWarnSub => '';

  @override
  String get rateRaiseNote =>
      'Raising the pay puts your work first in workers\' lists.';

  @override
  String get rateRaiseNoteSub => '';

  @override
  String get rateStepBids => '2. Let workers ask their own rate?';

  @override
  String get rateStepBidsSub => '';

  @override
  String get yesWord => 'Yes';

  @override
  String get yesWordSub => '';

  @override
  String get noWord => 'No';

  @override
  String get noWordSub => '';

  @override
  String get allowBidsNote =>
      'If you choose Yes, workers can ask their own rate. You can accept or refuse each one.';

  @override
  String get rateStepLimit => '3. How long to keep bids open?';

  @override
  String get rateStepLimitSub => '';

  @override
  String limitHours(String n) {
    return '$n hours';
  }

  @override
  String get limitOneHour => '1 hour';

  @override
  String get limitMorning => 'Until tomorrow morning';

  @override
  String get limitNote =>
      'When the time ends, bids still waiting are closed. Workers can still accept your pay.';

  @override
  String get sendChanges => 'Send changes';

  @override
  String get sendChangesSub => '';

  @override
  String get changesSaved => 'Saved. Workers will see it in the app.';

  @override
  String get speakRateTimer =>
      'Change the pay per day with the minus and plus buttons. Choose whether workers may ask their own rate, and for how long. Then press Send changes.';

  @override
  String get askRate => 'Ask a different rate';

  @override
  String get askRateSub => '';

  @override
  String get askRateTitle => 'What pay do you want per day?';

  @override
  String get askRateTitleSub => '';

  @override
  String bidSaved(String rate) {
    return 'You asked $rate. The farmer will see it in the app.';
  }

  @override
  String bidWaiting(String rate) {
    return 'You asked $rate · waiting for the farmer';
  }

  @override
  String bidRefused(String rate, String pay) {
    return 'The farmer did not accept $rate. You can still come for $pay.';
  }

  @override
  String bidsOpenTill(String time) {
    return 'Bids open till $time';
  }

  @override
  String payRaised(String old, String now) {
    return 'Pay raised $old → $now';
  }

  @override
  String get mapTitle => 'Map nearby';

  @override
  String get mapTitleSub => '';

  @override
  String get mapTabWork => 'Work';

  @override
  String get mapTabWorkers => 'Workers';

  @override
  String get mapTabVehicles => 'Vehicles';

  @override
  String get mapAll => 'All';

  @override
  String get mapDistance => 'Distance';

  @override
  String mapKm(String n) {
    return '$n km';
  }

  @override
  String mapJobsIn(String n, String km) {
    return '$n jobs within $km km';
  }

  @override
  String mapWorkersIn(String n, String km, int c) {
    String _temp0 = intl.Intl.pluralLogic(
      c,
      locale: localeName,
      other: '$n workers within',
      one: '$n worker within',
    );
    return '$_temp0 $km km';
  }

  @override
  String get mapYourVillage => 'Your village';

  @override
  String get mapView => 'View';

  @override
  String get mapCallWorkers => 'Ask for workers';

  @override
  String mapWorkersHere(String n, String place, int c) {
    String _temp0 = intl.Intl.pluralLogic(
      c,
      locale: localeName,
      other: '$n workers ·',
      one: '$n worker ·',
    );
    return '$_temp0 $place';
  }

  @override
  String get mapNothing => 'Nothing here. Try a bigger distance.';

  @override
  String get mapNoVillage => 'Add your village in the profile to see the map.';

  @override
  String get mapVehiclesSoon => 'Vehicles come on the map soon.';

  @override
  String get homeMap => 'Map';

  @override
  String get homeMapSub => '';

  @override
  String get speakMap =>
      'The map shows work and workers near your village. Choose Work or Workers at the top, then the kind of work and the distance. Tap a pin to see more.';

  @override
  String get driverTitle => 'Driver';

  @override
  String get driverTitleSub => '';

  @override
  String get driverOnline => 'Online';

  @override
  String get driverOffline => 'Offline';

  @override
  String get driverOfflineNote => 'You are offline. Go online to get bookings.';

  @override
  String get driverOfflineNoteSub => '';

  @override
  String get newBooking => 'New booking';

  @override
  String get newBookingSub => '';

  @override
  String bookingRoute(String n, String from, int c) {
    String _temp0 = intl.Intl.pluralLogic(
      c,
      locale: localeName,
      other: '$n workers ·',
      one: '$n worker ·',
    );
    return '$_temp0 $from → farm';
  }

  @override
  String bookingDetails(String when, String km, String away) {
    return '$when · $km · $away from you';
  }

  @override
  String bookingDetailsShort(String when, String km) {
    return '$when · $km';
  }

  @override
  String get acceptRide => 'Accept';

  @override
  String get rideNo => 'No';

  @override
  String get rideAccepted =>
      'Trip accepted. The farmer will see it in the app.';

  @override
  String get currentTrip => 'Current trip';

  @override
  String get currentTripSub => '';

  @override
  String stopsDone(String done, String all) {
    return '$done / $all stops';
  }

  @override
  String stopWorkers(String n, int c) {
    String _temp0 = intl.Intl.pluralLogic(
      c,
      locale: localeName,
      other: '$n workers',
      one: '$n worker',
    );
    return '$_temp0';
  }

  @override
  String get stopDropAll => 'Drop all';

  @override
  String get stopDropAllSub => '';

  @override
  String get tickNote =>
      'Tick when workers get in. The farmer will see it in the app.';

  @override
  String get tickNoteSub => '';

  @override
  String tripDone(String fare) {
    return 'Trip done. ₹$fare added to today\'s earnings.';
  }

  @override
  String get noTrip => 'No trip right now.';

  @override
  String get todayEarned => 'Today\'s earnings';

  @override
  String get todayTrips => 'Today\'s trips';

  @override
  String get showRoad => 'Show the road (GPS)';

  @override
  String get showRoadSub => '';

  @override
  String get callBooker => 'Call farmer';

  @override
  String get changeVehicle => 'Change my vehicle';

  @override
  String get changeVehicleSub => '';

  @override
  String get vehicleTitle => 'My vehicle';

  @override
  String get vehicleTitleSub => '';

  @override
  String get vehicleStepType => 'Which vehicle?';

  @override
  String get vehicleStepTypeSub => '';

  @override
  String get vehicleAuto => 'Auto';

  @override
  String get vehiclePickup => 'Pickup';

  @override
  String get vehicleTrolley => 'Trolley';

  @override
  String vehicleSeatsUpTo(String n, int c) {
    String _temp0 = intl.Intl.pluralLogic(
      c,
      locale: localeName,
      other: '$n people',
      one: '$n person',
    );
    return 'up to $_temp0';
  }

  @override
  String get vehicleStepSeats => 'How many people can sit?';

  @override
  String get vehicleStepSeatsSub => '';

  @override
  String get vehicleStepNumber => 'Vehicle number';

  @override
  String get vehicleStepNumberSub => '';

  @override
  String get vehicleNumberHint => 'MH 32 AB 1234';

  @override
  String get vehicleNumberWrong => 'Check the number, like MH 32 AB 1234.';

  @override
  String get vehicleStepRate => 'Your rate per km';

  @override
  String get vehicleStepRateSub => '';

  @override
  String vehicleRateExample(String fare, String min) {
    return 'A 10 km trip: $fare (at least $min)';
  }

  @override
  String get vehicleSave => 'Save vehicle';

  @override
  String get vehicleSaveSub => '';

  @override
  String get vehicleSaved => 'Vehicle saved.';

  @override
  String perKm(String rate) {
    return '$rate / km';
  }

  @override
  String get speakDriver =>
      'This is the driver screen. The switch at the top puts you online or offline. A new booking shows with Accept and No. During a trip, tick each stop when the workers get in. Show the road opens Google Maps.';

  @override
  String get speakVehicle =>
      'Tell us about your vehicle: which vehicle, how many people can sit, its number, and your rate per kilometre. Then press Save vehicle.';

  @override
  String get bookTitle => 'Book a vehicle';

  @override
  String get bookTitleSub => '';

  @override
  String get bookStepVehicle => '1. Which vehicle?';

  @override
  String get bookStepVehicleSub => '';

  @override
  String seatsN(String n) {
    return '$n seats';
  }

  @override
  String get bookStepRoute => '2. From — to';

  @override
  String get bookStepRouteSub => '';

  @override
  String get bookPickupNote => 'Pickup · workers wait here';

  @override
  String get bookChange => 'Change';

  @override
  String get bookFarm => 'My farm';

  @override
  String bookFarmKm(String km) {
    return 'My farm · $km';
  }

  @override
  String get bookFarmNote => 'Drop · everyone gets down here';

  @override
  String get bookStepDrivers => '3. Nearby drivers';

  @override
  String get bookStepDriversSub => '';

  @override
  String driverMinutes(String rating, String min) {
    return '★ $rating · $min min away';
  }

  @override
  String driverMinutesNew(String min) {
    return 'New · $min min away';
  }

  @override
  String get noDrivers =>
      'No driver with this vehicle is online nearby. Try another vehicle, or try again later.';

  @override
  String get bookPickupPick => 'Choose the village where workers wait';

  @override
  String bookButton(String fare) {
    return 'Book · $fare';
  }

  @override
  String get bookDone => 'Booked. The driver will see it in the app.';

  @override
  String get bookNoJob =>
      'Post your work first, then book a vehicle for those workers.';

  @override
  String get bookVehicleBtn => 'Book vehicle';

  @override
  String get bookVehicleBtnSub => '';

  @override
  String rideWaiting(String name) {
    return 'Waiting for $name to accept';
  }

  @override
  String rideConfirmed(String name, String vehicle) {
    return '$name is coming · $vehicle';
  }

  @override
  String ridePickupAt(String time, String place) {
    return 'Pickup $time · $place';
  }

  @override
  String rideDeclined(String name) {
    return '$name said no. Book another driver.';
  }

  @override
  String get rideCancel => 'Cancel vehicle';

  @override
  String get rideCancelled => 'Vehicle cancelled.';

  @override
  String get callDriver => 'Call driver';

  @override
  String rideForWorkers(String time, String place) {
    return 'Vehicle: pickup $time · $place';
  }

  @override
  String get speakBook =>
      'Book a vehicle for your workers. First choose auto, pickup or trolley. Then check the village where workers wait. Then choose a driver; each shows the fare and how many minutes away. Press Book.';

  @override
  String get trackTitle => 'Vehicle on the way';

  @override
  String get trackTitleSub => '';

  @override
  String trackMinutes(String n) {
    return 'In $n min';
  }

  @override
  String trackMinutesSub(String n, String km) {
    return 'Arrives in $n min · $km';
  }

  @override
  String get trackNotYet => 'The driver has not set off yet';

  @override
  String trackToFarm(String n) {
    return 'On the way to the farm · $n min';
  }

  @override
  String get trackYouHere => 'You are here';

  @override
  String get trackPickupHere => 'Pickup';

  @override
  String get trackFarm => 'Farm';

  @override
  String trackSeats(String n, String all) {
    return '$n of $all seats taken';
  }

  @override
  String trackPickupNote(String time, String place) {
    return 'Pickup $time · $place';
  }

  @override
  String get trackPickupNoteSub => '';

  @override
  String get atPickup => 'I\'m at pickup';

  @override
  String get atPickupSub => '';

  @override
  String get atPickupSaved => 'Saved. The driver will see you are waiting.';

  @override
  String get atPickupDone => 'The driver can see you are waiting.';

  @override
  String get trackNone => 'No vehicle is on the way for this work.';

  @override
  String get trackVehicle => 'Track vehicle';

  @override
  String stopWaiting(String n) {
    return '$n waiting';
  }

  @override
  String get speakTrack =>
      'This screen shows where your vehicle is and in how many minutes it will reach the pickup. Be at the pickup point on time. When you reach it, press I\'m at pickup so the driver knows you are waiting.';

  @override
  String mapVehiclesIn(String n, String km) {
    return '$n vehicles online within $km km';
  }

  @override
  String mapVehiclesHere(String n, String type, String place) {
    return '$n $type online · $place';
  }

  @override
  String get mapBook => 'Book';

  @override
  String get roleDriver => 'Driver';

  @override
  String get driverHuge => 'Driver screen';

  @override
  String get driverHugeSub => '';

  @override
  String get speakHomeDriver =>
      'You drive a vehicle. Press the purple button to go online, see bookings, tick your stops and see today\'s earnings.';

  @override
  String pushNewJobTitle(String work) {
    return 'New work: $work';
  }

  @override
  String pushNewJobBody(String rate, String place, String km, String when) {
    return '$rate a day · $place · $km km · $when';
  }

  @override
  String pushPayRaisedTitle(String work) {
    return 'Pay raised: $work';
  }

  @override
  String pushPayRaisedBody(String old, String rate, String place, String when) {
    return '$old → $rate a day · $place · $when';
  }

  @override
  String get pushJobCancelledTitle => 'Work cancelled';

  @override
  String pushJobCancelledBody(String work, String when) {
    return 'The farmer cancelled $work on $when. Find other work in the app.';
  }

  @override
  String get pushBidAcceptedTitle => 'Your rate was accepted';

  @override
  String pushBidAcceptedBody(String work, String amount, String when) {
    return '$work at $amount · $when. You are coming.';
  }

  @override
  String get pushBidRefusedTitle => 'Rate not accepted';

  @override
  String pushBidRefusedBody(String work) {
    return '$work: you can still come at the farmer\'s rate.';
  }

  @override
  String pushWorkerComingTitle(String name) {
    return '$name is coming';
  }

  @override
  String pushWorkerComingBody(
    String work,
    String when,
    String taken,
    String needed,
  ) {
    return '$work · $when · $taken of $needed coming';
  }

  @override
  String pushNewBidTitle(String amount) {
    return 'New rate asked: $amount';
  }

  @override
  String pushNewBidBody(String name, String work, String when) {
    return '$name for $work · $when. Open to accept or refuse.';
  }

  @override
  String pushWorkerCancelledTitle(String name) {
    return '$name is not coming';
  }

  @override
  String pushWorkerCancelledBody(String work, String when) {
    return '$work · $when. Other workers can take the place.';
  }

  @override
  String get pushReconfirmTitle => 'Still coming?';

  @override
  String pushReconfirmBody(String work, String when) {
    return 'The farmer changed $work · $when. Open and say if you are still coming.';
  }

  @override
  String pushRideBookedTitle(String fare) {
    return 'New booking · $fare';
  }

  @override
  String pushRideBookedBody(String workers, String place, String when) {
    return '$workers workers · pickup $place · $when';
  }

  @override
  String get pushRideAcceptedTitle => 'Vehicle confirmed';

  @override
  String pushRideAcceptedBody(String name, String place, String when) {
    return '$name will pick up at $place · $when';
  }

  @override
  String pushRidePickupTitle(String work) {
    return 'Vehicle for $work';
  }

  @override
  String pushRidePickupBody(String place, String when) {
    return 'Be at $place · $when';
  }

  @override
  String get pushRideDeclinedTitle => 'Driver said no';

  @override
  String pushRideDeclinedBody(String name) {
    return '$name cannot come. Book another driver.';
  }

  @override
  String get pushRideCancelledTitle => 'Booking cancelled';

  @override
  String pushRideCancelledBody(String place, String when) {
    return 'The pickup at $place · $when is cancelled.';
  }

  @override
  String get pushView => 'Open';

  @override
  String get stMissed => 'Missed / over';

  @override
  String get noOneAccepted => 'No one accepted this work.';

  @override
  String get stCancelledByYou => 'Cancelled by you';

  @override
  String get droppedOut => 'Dropped out';

  @override
  String get droppedOutSub => '';

  @override
  String droppedLine(String when, String reason) {
    return '$when · $reason';
  }

  @override
  String get noNewWork => 'No new work';

  @override
  String get noNewWorkSub => '';

  @override
  String get onlyYourTypes => 'Showing only your work types';

  @override
  String get seeAllWork => 'See all work';

  @override
  String get onlyYourTypesNote => 'Other work is open near you.';

  @override
  String get editProfileTitle => 'Name and village';

  @override
  String get editProfileTitleSub => '';

  @override
  String get editProfileRow => 'Change name or village';

  @override
  String get villageGoneNote =>
      'Your village is no longer in the list. Please choose your village again.';

  @override
  String get rateStepTime => 'Start time';

  @override
  String get rateStepTimeSub => '';

  @override
  String get timeChangeNote =>
      'Workers already coming will be asked if they are still coming.';

  @override
  String timeChanged(String when) {
    return 'The farmer changed the time to $when.';
  }

  @override
  String get timeChangedNote =>
      'Are you still coming? You can cancel without a strike.';
}
