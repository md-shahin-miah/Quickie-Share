// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get calculating => 'হিসাব করা হচ্ছে…';

  @override
  String get almostDone => 'প্রায় শেষ';

  @override
  String aboutSecondsLeft(int seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    return 'আর প্রায় $secondsString সেকেন্ড';
  }

  @override
  String aboutMinutesLeft(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'আর প্রায় $minutesString মিনিট';
  }

  @override
  String aboutHoursMinutesLeft(int hours, int minutes) {
    final intl.NumberFormat hoursNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String hoursString = hoursNumberFormat.format(hours);
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'আর প্রায় $hoursString ঘণ্টা $minutesString মিনিট';
  }

  @override
  String durationSeconds(int seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$secondsString সেকেন্ড',
      one: '১ সেকেন্ড',
    );
    return '$_temp0';
  }

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    return '$minutesString মিনিট $secondsString সেকেন্ড';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    final intl.NumberFormat hoursNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String hoursString = hoursNumberFormat.format(hours);
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$hoursString ঘণ্টা $minutesString মিনিট';
  }

  @override
  String get justNow => 'এইমাত্র';

  @override
  String minutesAgo(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$minutesString মিনিট আগে';
  }

  @override
  String get yesterday => 'গতকাল';

  @override
  String get today => 'আজ';

  @override
  String nPhotos(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countStringটি ছবি',
      one: '১টি ছবি',
    );
    return '$_temp0';
  }

  @override
  String nVideos(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countStringটি ভিডিও',
      one: '১টি ভিডিও',
    );
    return '$_temp0';
  }

  @override
  String nSongs(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countStringটি গান',
      one: '১টি গান',
    );
    return '$_temp0';
  }

  @override
  String nFiles(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countStringটি ফাইল',
      one: '১টি ফাইল',
    );
    return '$_temp0';
  }

  @override
  String nOtherFiles(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'অন্য $countStringটি ফাইল',
      one: 'অন্য ১টি ফাইল',
    );
    return '$_temp0';
  }

  @override
  String nPeople(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString জন',
      one: '১ জন',
    );
    return '$_temp0';
  }

  @override
  String get listSeparator => ', ';

  @override
  String get language => 'ভাষা';

  @override
  String get connectionHelp => 'সংযোগে সাহায্য';

  @override
  String get letsGetYouConnected => 'চলুন সংযোগ করে নিই';

  @override
  String get wifi => 'Wi-Fi';

  @override
  String get on => 'চালু';

  @override
  String get turnOn => 'চালু করুন';

  @override
  String get bluetooth => 'Bluetooth';

  @override
  String get helpsPhonesFindEachOther =>
      'ফোনগুলোকে একে অপরকে খুঁজে পেতে সাহায্য করে';

  @override
  String get nearbyDevicesAccess => 'কাছের ডিভাইসের অনুমতি';

  @override
  String get notNeeded => 'দরকার নেই';

  @override
  String get allowed => 'অনুমতি আছে';

  @override
  String get allow => 'অনুমতি দিন';

  @override
  String get location => 'লোকেশন';

  @override
  String get quickTips => 'ছোট টিপস';

  @override
  String get tipFriendTapsReceive => 'আপনার বন্ধু Quickie খুলে ‘গ্রহণ’ চাপুন।';

  @override
  String get tipKeepClose => 'দুটি ফোন প্রায় ১০ মিটারের মধ্যে রাখুন।';

  @override
  String get searchAgain => 'আবার খুঁজুন';

  @override
  String get fix => 'ঠিক করুন';

  @override
  String get checkingYourPhone => 'আপনার ফোন পরীক্ষা করা হচ্ছে…';

  @override
  String get checkedAllGood => 'আপনার ফোন পরীক্ষা করেছি। সব ঠিক আছে।';

  @override
  String checkedProblems(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'আপনার ফোন পরীক্ষা করেছি। $countStringটি জিনিস ঠিক করতে হবে।',
      one: 'আপনার ফোন পরীক্ষা করেছি। একটি জিনিস ঠিক করতে হবে।',
    );
    return '$_temp0';
  }

  @override
  String get connectWithQrInstead => 'এর বদলে QR কোড দিয়ে সংযোগ করুন';

  @override
  String get tipNotSameWifi =>
      'একই Wi-Fi-তে নেই? Bluetooth চালু রাখুন, অথবা তাদের ‘গ্রহণ’ স্ক্রিনের কোডটি স্ক্যান করুন।';

  @override
  String get kindDocuments => 'ডকুমেন্ট';

  @override
  String get kindEbooks => 'ই-বুক';

  @override
  String get kindArchives => 'আর্কাইভ';

  @override
  String get kindApks => 'APK ফাইল';

  @override
  String get kindApksHint => 'আপনার ডাউনলোড করা ইনস্টল ফাইল';

  @override
  String get kindAll => 'সব ফাইল';

  @override
  String get kindAllHint => 'আপনার ফোনের স্টোরেজের যেকোনো কিছু';

  @override
  String get closeSearch => 'খোঁজা বন্ধ করুন';

  @override
  String get search => 'খুঁজুন';

  @override
  String get searchByName => 'নাম দিয়ে খুঁজুন';

  @override
  String get done => 'সম্পন্ন';

  @override
  String get send => 'পাঠান';

  @override
  String get noPhotosOnPhone => 'এই ফোনে কোনো ছবি নেই';

  @override
  String get noVideosOnPhone => 'এই ফোনে কোনো ভিডিও নেই';

  @override
  String get deselectAll => 'সব বাদ দিন';

  @override
  String get selectAll => 'সব বেছে নিন';

  @override
  String get noMusicOnPhone => 'এই ফোনে কোনো গান নেই';

  @override
  String get song => 'গান';

  @override
  String get wholeFolder => 'পুরো ফোল্ডার';

  @override
  String get keepsStructure => 'এর গঠন, নাম ও তারিখ ঠিক থাকে';

  @override
  String get pickedFiles => 'বেছে নেওয়া ফাইল';

  @override
  String get noAppsToSend => 'পাঠানোর মতো কোনো অ্যাপ নেই';

  @override
  String get allowAccess => 'অনুমতি দিন';

  @override
  String get noContactsOnPhone => 'এই ফোনে কোনো কন্টাক্ট নেই';

  @override
  String get noName => 'নাম নেই';

  @override
  String get adding => 'যোগ করা হচ্ছে…';

  @override
  String get aMessage => 'একটি বার্তা';

  @override
  String get nothingToPaste => 'পেস্ট করার কিছু নেই';

  @override
  String get messageHint =>
      'একটি বার্তা, লিংক বা Wi-Fi পাসওয়ার্ড লিখুন বা পেস্ট করুন';

  @override
  String get paste => 'পেস্ট';

  @override
  String get clear => 'মুছুন';

  @override
  String get tabPhotos => 'ছবি';

  @override
  String get tabVideos => 'ভিডিও';

  @override
  String get tabApps => 'অ্যাপ';

  @override
  String get tabMusic => 'গান';

  @override
  String get tabContacts => 'কন্টাক্ট';

  @override
  String get tabFiles => 'ফাইল';

  @override
  String get tabText => 'লেখা';

  @override
  String sendToName(String name) {
    return '$name-কে পাঠান';
  }

  @override
  String get selectFiles => 'ফাইল বেছে নিন';

  @override
  String nothingMatches(String query) {
    return '\"$query\"-এর সাথে কিছু মেলেনি';
  }

  @override
  String addedFiles(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countStringটি ফাইল যোগ হয়েছে',
      one: '১টি ফাইল যোগ হয়েছে',
    );
    return '$_temp0';
  }

  @override
  String addedFilesWithFolders(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ফোল্ডারসহ $countStringটি ফাইল যোগ হয়েছে',
      one: 'ফোল্ডারসহ ১টি ফাইল যোগ হয়েছে',
    );
    return '$_temp0';
  }

  @override
  String get appsAreSentAsApk =>
      'অ্যাপ ইনস্টল ফাইল (APK) হিসেবে পাঠানো হয়। Play থেকে নেওয়া কিছু অ্যাপ কয়েকটি অংশে থাকে; Quickie সবগুলো একটি ফোল্ডারে পাঠায়।';

  @override
  String get allowAccessToContacts => 'কন্টাক্টের অনুমতি দিন';

  @override
  String get contactsAccessExplain =>
      'Quickie আপনার কন্টাক্ট শুধু এখানে দেখানোর জন্য পড়ে। যেগুলোতে টিক দেবেন সেগুলো একটি কন্টাক্ট ফাইল হিসেবে সরাসরি অন্য ফোনে যায়।';

  @override
  String get sentAsOneContactFile => 'একটি কন্টাক্ট ফাইল হিসেবে যাবে';

  @override
  String nTickedSentAsOneContactFile(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countStringটিতে টিক, একটি কন্টাক্ট ফাইল হিসেবে যাবে';
  }

  @override
  String get allowAccessToPhotos => 'ছবির অনুমতি দিন';

  @override
  String get photosAccessExplain =>
      'Quickie শুধু সেই ছবি ও ভিডিও পড়ে যেগুলো আপনি পাঠাতে বেছে নেন।';

  @override
  String get nothingSelected => 'কিছু বেছে নেওয়া হয়নি';

  @override
  String nSelected(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countStringটি বাছাই';
  }

  @override
  String sizeAndAMessage(String size) {
    return '$size ও একটি বার্তা';
  }

  @override
  String sizeInTotal(String size) {
    return 'মোট $size';
  }

  @override
  String get messageEncryptedExplain =>
      'আপনার বেছে নেওয়া ফাইলের সাথে এন্ড-টু-এন্ড এনক্রিপ্ট করে পাঠানো হয়। অন্য ফোনটি এক চাপে এটি কপি করতে বা লিংক খুলতে পারবে।';

  @override
  String get directLinkNotAvailable => 'এই ফোনে সরাসরি সংযোগ সম্ভব নয়';

  @override
  String get pickAtLeastOneFile => 'অন্তত একটি ফাইল বেছে নিন';

  @override
  String get nobodyJoinedYet => 'এখনো কেউ যোগ দেয়নি';

  @override
  String couldNotJoinGroup(String error) {
    return 'গ্রুপে যোগ দেওয়া গেল না: $error';
  }

  @override
  String get groupShare => 'গ্রুপ শেয়ার';

  @override
  String get leaveGroup => 'গ্রুপ ছাড়ুন';

  @override
  String get back => 'ফিরে যান';

  @override
  String get joiningTheGroup => 'গ্রুপে যোগ দেওয়া হচ্ছে…';

  @override
  String get connectingSecurely => 'নিরাপদে সংযোগ করা হচ্ছে।';

  @override
  String youAreInGroup(String name) {
    return 'আপনি $name-এর গ্রুপে আছেন';
  }

  @override
  String keepQuickieOpenGroup(String name) {
    return 'Quickie খোলা রাখুন। $name ‘পাঠান’ চাপলেই ফাইল চলে আসবে।';
  }

  @override
  String get receiving => 'গ্রহণ করা হচ্ছে…';

  @override
  String get couldNotJoin => 'যোগ দেওয়া গেল না';

  @override
  String get somethingWentWrong => 'কিছু একটা ভুল হয়েছে।';

  @override
  String get groupWasClosed => 'গ্রুপটি বন্ধ হয়ে গেছে';

  @override
  String hostStoppedGroup(String name) {
    return '$name পাঠানোর আগেই গ্রুপটি বন্ধ করেছেন।';
  }

  @override
  String get theHost => 'হোস্ট';

  @override
  String get upTo8People => 'সর্বোচ্চ ৮ জন';

  @override
  String get joining => 'যোগ দিচ্ছে…';

  @override
  String get invite => 'আমন্ত্রণ';

  @override
  String get failed => 'ব্যর্থ';

  @override
  String get declined => 'প্রত্যাখ্যাত';

  @override
  String get cancelled => 'বাতিল';

  @override
  String get sending => 'পাঠানো হচ্ছে…';

  @override
  String get chooseFiles => 'ফাইল বেছে নিন';

  @override
  String get waitingForPeopleToJoin => 'অন্যদের যোগ দেওয়ার অপেক্ষায়';

  @override
  String get inviteToYourGroup => 'আপনার গ্রুপে আমন্ত্রণ জানান';

  @override
  String get inviteToGroupExplain =>
      'তাদের ফোনে: Quickie খুলে ‘গ্রহণ’ চাপুন, তারপর \"গ্রুপে যোগ দিচ্ছেন? এর কোড স্ক্যান করুন\"। একই Wi-Fi-তে থাকলে কোডটি টাইপও করা যায়।';

  @override
  String get differentWifiStartDirectLink =>
      'আলাদা Wi-Fi? সরাসরি সংযোগ চালু করুন';

  @override
  String get friendsTapReceiveAndScan =>
      'বন্ধুরা ‘গ্রহণ’ চেপে স্ক্যান করুন, অথবা কোডটি লিখুন';

  @override
  String directLinkName(String name) {
    return 'সরাসরি সংযোগ: $name';
  }

  @override
  String joinedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'যোগ দিয়েছেন ($countString)';
  }

  @override
  String get everyoneGetsFilesAtOnce =>
      'সবাই একই সময়ে ফাইল পান। কাউকে লাইনে অপেক্ষা করতে হয় না।';

  @override
  String get sendingToEveryone => 'সবাইকে পাঠানো হচ্ছে';

  @override
  String sendToNPeople(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString জনকে পাঠান',
      one: '১ জনকে পাঠান',
    );
    return '$_temp0';
  }

  @override
  String get history => 'ইতিহাস';

  @override
  String get clearAll => 'সব মুছুন';

  @override
  String get all => 'সব';

  @override
  String get sent => 'পাঠানো';

  @override
  String get received => 'গৃহীত';

  @override
  String get nothingHereYet => 'এখানে এখনো কিছু নেই';

  @override
  String get clearHistoryQ => 'ইতিহাস মুছবেন?';

  @override
  String get clearHistoryExplain =>
      'এটি শুধু এই ফোনের তালিকা মুছে দেয়। আপনার ফাইল মুছবে না।';

  @override
  String get keep => 'রাখুন';

  @override
  String get sendAgain => 'আবার পাঠান';

  @override
  String get earlier => 'আগে';

  @override
  String sentToName(String name) {
    return '$name-কে পাঠানো হয়েছে';
  }

  @override
  String receivedFromName(String name) {
    return '$name-এর কাছ থেকে পাওয়া';
  }

  @override
  String get historyEmptyExplain =>
      'আপনার পাঠানো ও পাওয়া ট্রান্সফার এখানে দেখাবে, শুধু এই ফোনেই।';

  @override
  String get filesNoLongerOnPhone => 'এই ফাইলগুলো আর এই ফোনে নেই।';

  @override
  String nFailed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countStringটি ব্যর্থ';
  }

  @override
  String get home => 'হোম';

  @override
  String get settings => 'সেটিংস';

  @override
  String get receive => 'গ্রহণ';

  @override
  String get friends => 'বন্ধুরা';

  @override
  String get tapToSendInOneStep => 'এক চাপে পাঠাতে ট্যাপ করুন';

  @override
  String get recentTransfers => 'সাম্প্রতিক ট্রান্সফার';

  @override
  String get seeAll => 'সব দেখুন';

  @override
  String get scanTheirCode => 'তাদের কোড স্ক্যান করুন';

  @override
  String get showMyCode => 'আমার কোড দেখান';

  @override
  String get phoneClone => 'ফোন ক্লোন';

  @override
  String get shareToPc => 'পিসিতে শেয়ার';

  @override
  String get toIphone => 'iPhone-এ';

  @override
  String get add => 'যোগ';

  @override
  String deviceReadyToShare(String device) {
    return '$device · শেয়ার করতে প্রস্তুত';
  }

  @override
  String get yourTransfersShowHere => 'আপনার ট্রান্সফার এখানে দেখাবে।';

  @override
  String get addAFriend => 'বন্ধু যোগ করুন';

  @override
  String get addFriendExplain =>
      'একবার পাঠান বা গ্রহণ করুন, তারপর \"বন্ধু হিসেবে রাখুন\" চালু রাখুন। পরের বার এক চাপে পাঠাতে পারবেন, আর তারা ‘গ্রহণ’ না খুলেই আপনাকে খুঁজে পাবে।';

  @override
  String get friendsYouSaveAppearHere =>
      'যে বন্ধুদের রাখবেন তারা এখানে দেখাবে, এক চাপে পাঠান।';

  @override
  String get getStarted => 'শুরু করুন';

  @override
  String get freeForeverNoSignup => 'চিরকাল বিনামূল্যে · সাইন-আপ লাগে না';

  @override
  String get shareFilesInAFlash => 'মুহূর্তে ফাইল শেয়ার';

  @override
  String get welcomeTagline =>
      'কাছের ফোনে ছবি, ভিডিও ও বড় ফাইল পাঠান। ইন্টারনেট বা মোবাইল ডেটা লাগে না।';

  @override
  String get superFast => 'খুব দ্রুত';

  @override
  String get noInternet => 'ইন্টারনেট ছাড়াই';

  @override
  String get noAds => 'কোনো বিজ্ঞাপন নেই';

  @override
  String get editYourProfile => 'প্রোফাইল সম্পাদনা';

  @override
  String get setUpYourProfile => 'প্রোফাইল সেট করুন';

  @override
  String get friendsSeeThis => 'শেয়ার করার সময় বন্ধুরা এটি দেখবে।';

  @override
  String get pickAColour => 'একটি রং বেছে নিন';

  @override
  String get yourName => 'আপনার নাম';

  @override
  String get save => 'সংরক্ষণ';

  @override
  String get continueLabel => 'চালিয়ে যান';

  @override
  String get shownAs => 'দেখাবে: ';

  @override
  String get nearbyDevices => 'কাছের ডিভাইস';

  @override
  String get nearbyDevicesExplain => 'আশপাশের ফোন খুঁজে সংযোগ করতে';

  @override
  String get photosAndFiles => 'ছবি ও ফাইল';

  @override
  String get photosAndFilesExplain => 'যাতে কী পাঠাবেন বেছে নিতে পারেন';

  @override
  String get allowAndContinue => 'অনুমতি দিয়ে এগিয়ে যান';

  @override
  String get maybeLater => 'পরে করব';

  @override
  String get allowAccessToShare => 'শেয়ার করতে অনুমতি দিন';

  @override
  String get permissionsExplain =>
      'কাছের ফোন খুঁজে আপনার ফাইল পাঠাতে Quickie-র দুটি অনুমতি দরকার।';

  @override
  String get privacyPromise =>
      'Quickie কখনো আপনার লোকেশন ট্র্যাক করে না বা আপনার ডেটা সংগ্রহ করে না। ফাইল শুধু আপনার বেছে নেওয়া ফোনেই যায়।';

  @override
  String stepOf(int step, int total) {
    final intl.NumberFormat stepNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String stepString = stepNumberFormat.format(step);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$totalString-এর মধ্যে $stepString';
  }

  @override
  String get oldPhone => 'পুরোনো ফোন';

  @override
  String get connected => 'সংযুক্ত';

  @override
  String get chooseNewPhone => 'নতুন ফোন বেছে নিন';

  @override
  String get newPhone => 'নতুন ফোন';

  @override
  String get tapToPick => 'বেছে নিতে চাপুন';

  @override
  String get chooseWhatToCopy => 'কী কপি করবেন বেছে নিন';

  @override
  String get tapToAllowAccess => 'অনুমতি দিতে চাপুন';

  @override
  String get messages => 'মেসেজ';

  @override
  String get comingSoon => 'শীঘ্রই আসছে';

  @override
  String get tapToPickFiles => 'ফাইল বেছে নিতে চাপুন';

  @override
  String get choosePhone => 'ফোন বেছে নিন';

  @override
  String get startClone => 'ক্লোন শুরু করুন';

  @override
  String get sameWifiFastest => 'একই Wi-Fi, সবচেয়ে দ্রুত';

  @override
  String get directLink => 'সরাসরি সংযোগ';

  @override
  String nItems(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countStringটি আইটেম',
      one: '১টি আইটেম',
    );
    return '$_temp0';
  }

  @override
  String nAppsFromPlay(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countStringটি অ্যাপ · Play Store থেকে',
      one: '১টি অ্যাপ · Play Store থেকে',
    );
    return '$_temp0';
  }

  @override
  String get appsReinstalledFromPlay =>
      'অ্যাপগুলো Play Store থেকে নতুন করে ইনস্টল হয়।';

  @override
  String get gettingFilesReady => 'ফাইল প্রস্তুত করা হচ্ছে…';

  @override
  String sizeToCopy(String size) {
    return '$size কপি হবে';
  }

  @override
  String aboutMinutesNothingUploaded(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'প্রায় $minutesString মিনিট · কিছুই আপলোড হয় না';
  }

  @override
  String get connectYourNewPhone => 'নতুন ফোন সংযোগ করুন';

  @override
  String get connectNewPhoneExplain =>
      'নতুন ফোনে Quickie ইনস্টল করে খুলুন এবং ‘গ্রহণ’ চাপুন।';

  @override
  String get scanNewPhonesCode => 'নতুন ফোনের কোড স্ক্যান করুন';

  @override
  String get reinstallYourApps => 'আপনার অ্যাপ আবার ইনস্টল করুন';

  @override
  String get installed => 'ইনস্টল করা';

  @override
  String get get => 'নিন';

  @override
  String couldNotReadAppList(String error) {
    return 'অ্যাপের তালিকা পড়া গেল না: $error';
  }

  @override
  String get everyAppAlreadyHere => 'পুরোনো ফোনের সব অ্যাপ এখানে আগেই আছে।';

  @override
  String appsMissingExplain(int count, int total) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$totalStringটির মধ্যে $countStringটি অ্যাপ এখনো এই ফোনে নেই। প্রতিটি Play Store-এ খুলবে, তাই আপনি সর্বশেষ ও নিরাপদ সংস্করণ পাবেন।';
  }

  @override
  String get chooseNewPhoneFirst => 'আগে নতুন ফোনটি বেছে নিন';

  @override
  String get nothingToCopy => 'কপি করার কিছু নেই';

  @override
  String get mobileDataSaved => 'মোবাইল ডেটা বাঁচানো';

  @override
  String get filesShared => 'শেয়ার করা ফাইল';

  @override
  String get saveLocation => 'সংরক্ষণের জায়গা';

  @override
  String get quickieFolder => 'Quickie ফোল্ডার';

  @override
  String get ok => 'ঠিক আছে';

  @override
  String get darkMode => 'ডার্ক মোড';

  @override
  String get privacyAndSecurity => 'গোপনীয়তা ও নিরাপত্তা';

  @override
  String get privacyPolicy => 'গোপনীয়তা নীতি';

  @override
  String get aboutQuickie => 'Quickie সম্পর্কে';

  @override
  String get edit => 'সম্পাদনা';

  @override
  String saveLocationExplain(String path) {
    return 'গৃহীত ফাইল এখানে সংরক্ষিত হয়:\n\n$path\n\nছবি, ভিডিও, গান ও অন্যান্য ফাইল আলাদা ফোল্ডারে থাকে, আর যে ফোল্ডার পান তার গঠন ঠিক থাকে।';
  }

  @override
  String openInBrowser(String url) {
    return 'ব্রাউজারে $url খুলুন';
  }

  @override
  String get ourCommitments => 'আমাদের প্রতিশ্রুতি';

  @override
  String get commitNoAds => 'ট্রান্সফার স্ক্রিনে কখনো কোনো বিজ্ঞাপন থাকবে না।';

  @override
  String get commitNoAccount => 'ফাইল পাঠাতে আমরা কখনো অ্যাকাউন্ট চাইব না।';

  @override
  String get commitNoTracking =>
      'আমরা কখনো আপনার লোকেশন ট্র্যাক করব না। Android 12 ও তার আগের সংস্করণ শুধু সরাসরি সংযোগ খোলার জন্য এটি চায়, আর Quickie কখনো তা পড়ে না।';

  @override
  String get commitNoUpload =>
      'আপনার বেছে না নেওয়া কোনো সার্ভারে আমরা কখনো আপনার ফাইল আপলোড করব না।';

  @override
  String get commitNoSelling =>
      'আমরা কখনো আপনার ডেটা বিক্রি বা শেয়ার করব না, আর বিক্রি করার মতো কোনো ডেটা নেইও।';

  @override
  String get commitChangelog =>
      'এর কোনোটি বদলালে, তা চালুর আগে চেঞ্জলগে জানানো হবে।';

  @override
  String get privacyP2pTitle => 'ফাইল যায় ফোন থেকে ফোনে';

  @override
  String get privacyP2pBody =>
      'কোনো আপলোড, রিলে বা ক্যাশ নেই। ফাইল কখনো কোনো সার্ভারে যায় না।';

  @override
  String get privacyE2eTitle => 'এন্ড-টু-এন্ড এনক্রিপ্টেড';

  @override
  String get privacyE2eBody =>
      'প্রতিটি ট্রান্সফারে নতুন X25519 কী ও ChaCha20-Poly1305 ব্যবহার হয়। দুই স্ক্রিনেই একই ৪ সংখ্যার কোড দেখায়, যাতে মাঝে কেউ নেই তা মিলিয়ে নিতে পারেন।';

  @override
  String get privacyCheckedTitle => 'পৌঁছানোর পর যাচাই';

  @override
  String get privacyCheckedBody =>
      'প্রতিটি ফাইল SHA-256 দিয়ে যাচাই হয়। না মিললে আবার আনা হয়, ভাঙা ফাইল কখনো দেওয়া হয় না।';

  @override
  String get privacyNoAccountTitle => 'অ্যাকাউন্ট নেই, ট্র্যাকিং নেই';

  @override
  String get privacyNoAccountBody =>
      'কোনো ইমেইল, ফোন নম্বর বা আপনার ফাইলের ওপর অ্যানালিটিক্স নেই। আপনার ডিভাইসের পরিচয় এই ফোনেই তৈরি একটি কী।';

  @override
  String get privacyHistoryTitle => 'আপনার ইতিহাস এখানেই থাকে';

  @override
  String get privacyHistoryBody =>
      'ট্রান্সফারের ইতিহাস ও বন্ধুদের তালিকা শুধু এই ফোনে থাকে। যেকোনো সময় মুছে ফেলুন।';

  @override
  String get versionLine =>
      'সংস্করণ ১.০ · বিজ্ঞাপন নেই। অ্যাকাউন্ট নেই। ইন্টারনেট লাগে না।';

  @override
  String get transferEngineNote =>
      'ট্রান্সফার ইঞ্জিন (প্রোটোকল, এনক্রিপশন, আবার শুরু) এই অ্যাপের সোর্স রিপোজিটরিতে একটি আলাদা ওপেন-সোর্স মডিউল।';

  @override
  String get noFriendsYet =>
      'এখনো কোনো বন্ধু নেই। ট্রান্সফারের পর \"বন্ধু হিসেবে রাখুন\" চালু রাখলে তারা এখানে দেখাবে।';

  @override
  String get friendsExplain =>
      'আপনি ‘গ্রহণ’ না খুললেও বন্ধুরা এই ফোনটি দেখতে পায়। তাদের ফাইল তবুও আগে জিজ্ঞেস করে, যদি না আপনি সবসময় গ্রহণ বেছে নেন।';

  @override
  String get phone => 'ফোন';

  @override
  String get alwaysAccept => 'সবসময় গ্রহণ';

  @override
  String get remove => 'সরান';

  @override
  String get transfer => 'ট্রান্সফার';

  @override
  String get sendingTitle => 'পাঠানো হচ্ছে';

  @override
  String get receivingTitle => 'গ্রহণ করা হচ্ছে';

  @override
  String get pause => 'থামান';

  @override
  String get resume => 'আবার চালু';

  @override
  String get tryAgain => 'আবার চেষ্টা করুন';

  @override
  String get retryNow => 'এখনই আবার চেষ্টা';

  @override
  String get addMore => 'আরও যোগ করুন';

  @override
  String get close => 'বন্ধ করুন';

  @override
  String get cancel => 'বাতিল';

  @override
  String get cancelTransferQ => 'ট্রান্সফার বাতিল করবেন?';

  @override
  String get keepGoing => 'চালিয়ে যান';

  @override
  String get cancelTransfer => 'ট্রান্সফার বাতিল';

  @override
  String get you => 'আপনি';

  @override
  String get reconnecting => 'আবার সংযোগ হচ্ছে';

  @override
  String get waiting => 'অপেক্ষায়';

  @override
  String get connecting => 'সংযোগ হচ্ছে';

  @override
  String get connectingEllipsis => 'সংযোগ হচ্ছে…';

  @override
  String get reconnectingEllipsis => 'আবার সংযোগ হচ্ছে…';

  @override
  String get stopped => 'থেমে গেছে';

  @override
  String get connectionLostSafe => 'সংযোগ বিচ্ছিন্ন। আপনার ফাইল নিরাপদ আছে।';

  @override
  String get notSent => 'পাঠানো হয়নি';

  @override
  String get transferWasCancelled => 'ট্রান্সফার বাতিল করা হয়েছে।';

  @override
  String get checking => 'যাচাই হচ্ছে';

  @override
  String filesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'ফাইল ($countString)';
  }

  @override
  String nDone(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countStringটি সম্পন্ন';
  }

  @override
  String nReceived(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countStringটি পাওয়া গেছে';
  }

  @override
  String notVisibleSendFromHome(String name) {
    return '$name-কে এখন দেখা যাচ্ছে না। হোম থেকে আবার পাঠান।';
  }

  @override
  String cancelSendExplain(String name) {
    return '$name যে ফাইলগুলো ইতিমধ্যে পেয়েছেন সেগুলো তার ফোনেই থাকবে।';
  }

  @override
  String get cancelReceiveExplain =>
      'ইতিমধ্যে পাওয়া ফাইলগুলো আপনার Quickie ফোল্ডারে থাকবে।';

  @override
  String pausedBy(String name) {
    return '$name থামিয়েছেন';
  }

  @override
  String get paused => 'থামানো';

  @override
  String waitingForAccept(String name) {
    return '$name-এর গ্রহণের অপেক্ষায়';
  }

  @override
  String get askThemToTapAccept => 'তাদের ‘গ্রহণ করুন’ চাপতে বলুন।';

  @override
  String checkTheirCode(String code) {
    return 'তাদের ফোনে $code কোডটি দেখাচ্ছে কি না মিলিয়ে নিন।';
  }

  @override
  String reconnectingExplain(String size) {
    return 'Quickie আবার সংযোগ করছে এবং $size থেকে চালিয়ে যাবে। নতুন করে শুরু করতে হবে না।';
  }

  @override
  String filesArrivedOf(int count, int total) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$totalStringটির মধ্যে $countStringটি ফাইল এসেছে';
  }

  @override
  String get transferStopped => 'ট্রান্সফার থেমে গেছে';

  @override
  String peerDeclined(String name) {
    return '$name প্রত্যাখ্যান করেছেন।';
  }

  @override
  String sizeOf(String transferred, String size) {
    return '$size-এর মধ্যে $transferred';
  }

  @override
  String pausedPercent(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'থামানো $percentString%';
  }

  @override
  String get size => 'আকার';

  @override
  String get speed => 'গতি';

  @override
  String get savedInDownloadQuickie =>
      'Download/Quickie-তে সংরক্ষিত। খুলতে ফাইলে চাপুন।';

  @override
  String get nextTimeConnectInstantly => 'পরের বার সঙ্গে সঙ্গে সংযোগ হবে।';

  @override
  String get sendMoreFiles => 'আরও ফাইল পাঠান';

  @override
  String get backToHome => 'হোমে ফিরে যান';

  @override
  String get importContacts => 'কন্টাক্ট ইমপোর্ট করুন';

  @override
  String get reinstallApps => 'অ্যাপ আবার ইনস্টল করুন';

  @override
  String get messageSent => 'বার্তা পাঠানো হয়েছে!';

  @override
  String get messageReceived => 'বার্তা পাওয়া গেছে!';

  @override
  String get transferComplete => 'ট্রান্সফার সম্পন্ন!';

  @override
  String toName(String name) {
    return '$name-কে';
  }

  @override
  String fromName(String name) {
    return '$name-এর কাছ থেকে';
  }

  @override
  String filesSentToIn(int count, String name, String time) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$time-এ $name-কে $countStringটি ফাইল পাঠানো হয়েছে',
      one: '$time-এ $name-কে ১টি ফাইল পাঠানো হয়েছে',
    );
    return '$_temp0';
  }

  @override
  String filesReceivedFromIn(int count, String name, String time) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$time-এ $name-এর কাছ থেকে $countStringটি ফাইল পাওয়া গেছে',
      one: '$time-এ $name-এর কাছ থেকে ১টি ফাইল পাওয়া গেছে',
    );
    return '$_temp0';
  }

  @override
  String savedAsFriend(String name) {
    return '$name বন্ধু হিসেবে রাখা আছে';
  }

  @override
  String saveAsFriend(String name) {
    return '$name-কে বন্ধু হিসেবে রাখুন';
  }

  @override
  String get sendTo => 'পাঠান';

  @override
  String get groupShareLower => 'গ্রুপ শেয়ার';

  @override
  String get scanQr => 'QR স্ক্যান';

  @override
  String get messageWord => 'বার্তা';

  @override
  String get searchingNearbyPhones => 'কাছের ফোন খোঁজা হচ্ছে…';

  @override
  String get tapAPhoneToSend => 'পাঠাতে একটি ফোনে চাপুন';

  @override
  String nearbyPhonesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'কাছের ফোন ($countString)';
  }

  @override
  String get askFriendOpenReceive =>
      'আপনার বন্ধুকে Quickie খুলে ‘গ্রহণ’ চাপতে বলুন। একই Wi-Fi-র ফোন এক-দুই সেকেন্ডে দেখা যায়; অন্যগুলো Bluetooth দিয়ে দেখা যায়।';

  @override
  String get cantFindFriend => 'বন্ধুকে খুঁজে পাচ্ছেন না? ';

  @override
  String get getHelp => 'সাহায্য নিন';

  @override
  String get friendBadge => 'বন্ধু';

  @override
  String get orLetThemScan => 'অথবা তাদের আপনার কোড স্ক্যান করতে দিন';

  @override
  String get worksWithoutSameWifi => 'একই Wi-Fi ছাড়াও কাজ করে';

  @override
  String get joiningGroupScan => 'গ্রুপে যোগ দিচ্ছেন? এর কোড স্ক্যান করুন';

  @override
  String get receiveFromIphoneOrPc => 'iPhone বা পিসি থেকে গ্রহণ';

  @override
  String get waitingForSender => 'প্রেরকের অপেক্ষায়…';

  @override
  String askFriendTapSendAndPick(String name) {
    return 'আপনার বন্ধুকে ‘পাঠান’ চেপে $name বেছে নিতে বলুন';
  }

  @override
  String get notVisibleTapReceiveAgain =>
      'দেখা যাচ্ছে না। ফিরে গিয়ে আবার ‘গ্রহণ’ চাপুন।';

  @override
  String visibleFor(String time) {
    return 'কাছের ফোনে দেখা যাবে আরও $time';
  }

  @override
  String couldNotStartReceiving(String error) {
    return 'গ্রহণ শুরু করা গেল না: $error';
  }

  @override
  String get scanAQuickieCode => 'একটি Quickie কোড স্ক্যান করুন';

  @override
  String get orTypeTheirCode => 'অথবা তাদের কোড লিখুন';

  @override
  String get connect => 'সংযোগ করুন';

  @override
  String get thatIsGroupCode =>
      'এটি একটি গ্রুপ কোড। নতুন ফোনের ‘গ্রহণ’ কোড স্ক্যান করুন।';

  @override
  String get cameraOffTypeCode =>
      'ক্যামেরার অনুমতি বন্ধ। নিচে কোডটি লিখতে পারেন।';

  @override
  String get typeCodeExplain =>
      'তাদের QR কোডের নিচের ৬টি অক্ষর ও সংখ্যা। একই Wi-Fi-তে থাকলে কাজ করে।';

  @override
  String get decline => 'প্রত্যাখ্যান করুন';

  @override
  String get accept => 'গ্রহণ করুন';

  @override
  String wantsToSendYou(String name) {
    return '$name আপনাকে পাঠাতে চান';
  }

  @override
  String checkPhoneShowsSameCode(String name) {
    return '$name-এর ফোনে একই কোড দেখাচ্ছে কি না মিলিয়ে নিন';
  }

  @override
  String alwaysAcceptFrom(String name) {
    return '$name-এর ফাইল সবসময় গ্রহণ করুন';
  }

  @override
  String notEnoughSpace(String size) {
    return 'যথেষ্ট জায়গা নেই: $size খালি।';
  }

  @override
  String get savesToQuickieFolder => 'Quickie ফোল্ডারে সংরক্ষিত হবে';

  @override
  String savesToQuickieFolderFree(String size) {
    return 'Quickie ফোল্ডারে সংরক্ষিত হবে · $size খালি';
  }

  @override
  String peerCancelledTransfer(String name) {
    return '$name ট্রান্সফার বাতিল করেছেন';
  }

  @override
  String get messageTitle => 'বার্তা';

  @override
  String get messageCopied => 'বার্তা কপি হয়েছে';

  @override
  String get copy => 'কপি';

  @override
  String get noAppForLink => 'এই লিংক খোলার মতো কোনো অ্যাপ নেই';

  @override
  String get openLink => 'লিংক খুলুন';

  @override
  String get computerWord => 'কম্পিউটার';

  @override
  String get needsNearbyForDirectLink =>
      'সরাসরি সংযোগ চালু করতে Quickie-র কাছের ডিভাইসের অনুমতি দরকার।';

  @override
  String get sendToIphone => 'iPhone-এ পাঠান';

  @override
  String get sendFilesToAnyIphone => 'যেকোনো iPhone-এ ফাইল পাঠান';

  @override
  String get sendFilesToAnyComputer => 'যেকোনো কম্পিউটারে ফাইল পাঠান';

  @override
  String get noAppToInstallIphone =>
      'কোনো অ্যাপ ইনস্টল করতে হয় না। যেকোনো iPhone বা iPad-এর Safari-তে কাজ করে।';

  @override
  String get noAppToInstallPc =>
      'কোনো অ্যাপ ইনস্টল করতে হয় না। Windows, Mac বা iPhone-এর যেকোনো ব্রাউজারে কাজ করে।';

  @override
  String couldNotStart(String error) {
    return 'শুরু করা গেল না: $error';
  }

  @override
  String get browserConnected =>
      'সংযুক্ত · ব্রাউজার এখন ফাইল পাঠাতে ও সংরক্ষণ করতে পারবে';

  @override
  String waitingForDeviceToConnect(String device) {
    return '$device সংযোগের অপেক্ষায়…';
  }

  @override
  String sharingFiles(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countStringটি ফাইল শেয়ার হচ্ছে',
      one: '১টি ফাইল শেয়ার হচ্ছে',
    );
    return '$_temp0';
  }

  @override
  String nSaved(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countStringটি সংরক্ষিত';
  }

  @override
  String get receivedFromBrowser => 'ব্রাউজার থেকে পাওয়া';

  @override
  String get changeFilesToShare => 'শেয়ারের ফাইল বদলান';

  @override
  String get chooseFilesToShare => 'শেয়ারের ফাইল বেছে নিন';

  @override
  String connectDeviceToWifi(String device) {
    return '$device-টি আপনার Wi-Fi-তে সংযোগ করুন';
  }

  @override
  String get noSharedWifiJoin => 'একই Wi-Fi নেই? যোগ দিন: ';

  @override
  String get passwordInline => ', পাসওয়ার্ড ';

  @override
  String scanWithCameraToJoin(String device) {
    return 'যোগ দিতে $device-এর ক্যামেরা দিয়ে স্ক্যান করুন';
  }

  @override
  String get noSharedWifiStartDirectLink =>
      'একই Wi-Fi নেই? সরাসরি সংযোগ চালু করুন';

  @override
  String get connectToWifiFirst => 'আগে Wi-Fi-তে সংযোগ করুন';

  @override
  String get addressCopied => 'ঠিকানা কপি হয়েছে';

  @override
  String ifThatDoesNotOpen(String addresses) {
    return 'না খুললে চেষ্টা করুন $addresses';
  }

  @override
  String orScanWithCameraToOpen(String device) {
    return 'অথবা খুলতে $device-এর ক্যামেরা দিয়ে স্ক্যান করুন';
  }

  @override
  String get dragAndDropFiles => 'শেয়ার করতে ফাইল টেনে আনুন';

  @override
  String get openThisAddress => 'ব্রাউজারে এই ঠিকানা খুলুন';

  @override
  String get computerName => 'কম্পিউটার';

  @override
  String get transferringFiles => 'ফাইল ট্রান্সফার হচ্ছে';

  @override
  String couldNotJoinDirectLink(String name, String ssid) {
    return '$name-এর সরাসরি সংযোগে যোগ দেওয়া গেল না। Wi-Fi সেটিংসে $ssid-এ যোগ দিয়ে দেখুন।';
  }

  @override
  String get noPhoneWithCode =>
      'এই কোডের কোনো ফোন কাছে নেই। কোড ব্যবহারে দুটি ফোনকে একই Wi-Fi-তে থাকতে হবে; নইলে QR কোড স্ক্যান করুন।';

  @override
  String get pickFileOrMessage =>
      'অন্তত একটি ফাইল বেছে নিন বা একটি বার্তা লিখুন';

  @override
  String get notAQuickieCode => 'এটি Quickie কোড নয়';

  @override
  String get codesHaveSix => 'কোডে ৬টি অক্ষর ও সংখ্যা থাকে';

  @override
  String filesAndAMessage(String files) {
    return '$files ও একটি বার্তা';
  }

  @override
  String get quickTools => 'দ্রুত টুলস';

  @override
  String notNearbyAskReceive(String name) {
    return '$name কাছে নেই। তাকে Quickie খুলে ‘গ্রহণ’ চাপতে বলুন।';
  }

  @override
  String joinTheirHotspot(String name) {
    return '$name-এর হটস্পট চালু আছে। আপনার Wi-Fi সেটিংসে সেটিতে যোগ দিন, তারপর আবার পাঠান।';
  }

  @override
  String get phoneHotspotOnReceive =>
      'আপনার হটস্পট চালু আছে। আপনার বন্ধু তার Wi-Fi সেটিংসে এতে যোগ দিলে তার ‘পাঠান’ স্ক্রিনে আপনাকে দেখতে পাবে।';

  @override
  String get phoneHotspotOnGroup =>
      'আপনার হটস্পট আগে থেকেই চালু। সবাইকে তাদের Wi-Fi সেটিংসে এতে যোগ দিতে বলুন; তারপর তারা কোড স্ক্যান বা টাইপ করতে পারবে।';

  @override
  String get phoneHotspotOnWeb =>
      'আপনার হটস্পট আগে থেকেই চালু। কম্পিউটারটি এতে সংযোগ করুন, তারপর নিচের ঠিকানাটি খুলুন।';

  @override
  String get errClosed => 'অন্য ফোনটি সংযোগ বন্ধ করেছে';

  @override
  String get errWrongPhone => 'এটি আপনার বেছে নেওয়া ফোন নয়';

  @override
  String get errNoCode => 'এই কোডটি আর চালু নেই। বর্তমান কোডটি চেয়ে নিন।';

  @override
  String get errNotQuickie => 'এটি Quickie ফোন নয়';

  @override
  String get errOldVersion => 'অন্য ফোনে Quickie আপডেট করতে হবে';

  @override
  String get errGroupUnreachable => 'গ্রুপে পৌঁছানো গেল না';

  @override
  String get errSenderCancelled => 'প্রেরক বাতিল করেছেন';

  @override
  String get errConnectionLost => 'সংযোগ বিচ্ছিন্ন';

  @override
  String get errYouCancelled => 'আপনি বাতিল করেছেন';

  @override
  String get errNoAddress => 'এই নেটওয়ার্কে অন্য ফোনটি পাওয়া গেল না';

  @override
  String get errOtherCancelled => 'অন্য ফোনটি বাতিল করেছে';

  @override
  String get errNotVisible =>
      'অন্য ফোনটি দেখা যাচ্ছে না। তাকে ‘গ্রহণ’ চাপতে বলুন।';

  @override
  String get errNoSpace => 'অন্য ফোনে যথেষ্ট জায়গা নেই';

  @override
  String get errDeclined => 'অন্য ফোনটি প্রত্যাখ্যান করেছে';

  @override
  String get errNotReceiving => 'অন্য ফোনটি এখন গ্রহণ করছে না';

  @override
  String get errUnreachable => 'অন্য ফোনে পৌঁছানো গেল না';

  @override
  String get errTimeout => 'অন্য ফোনটি সময়মতো সাড়া দেয়নি';

  @override
  String errNotVerified(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countStringটি ফাইল যাচাই করা যায়নি',
      one: '১টি ফাইল যাচাই করা যায়নি',
    );
    return '$_temp0';
  }

  @override
  String errConnectionProblem(String detail) {
    return 'সংযোগে সমস্যা: $detail';
  }

  @override
  String errCouldNotRead(String what) {
    return '$what পড়া গেল না';
  }

  @override
  String errSomethingWrong(String detail) {
    return 'কিছু একটা ভুল হয়েছে: $detail';
  }

  @override
  String joinHotspotExplain(String device) {
    return '$device-এ এই ফোনের Wi-Fi-তে যোগ দিন: ক্যামেরা দিয়ে কোডটি স্ক্যান করুন, অথবা Wi-Fi সেটিংসে নিচের নাম ও পাসওয়ার্ড লিখুন।';
  }

  @override
  String get wifiNameLabel => 'Wi-Fi নাম';

  @override
  String get wifiPasswordLabel => 'পাসওয়ার্ড';

  @override
  String copiedValue(String label) {
    return '$label কপি হয়েছে';
  }

  @override
  String get shareQuickie => 'Share Quickie';

  @override
  String get otherPhoneWord => 'other phone';

  @override
  String get inviteHeading => 'Send Quickie to a phone that doesn\'t have it';

  @override
  String get inviteSubtitle =>
      'No internet or Play Store needed: the other phone downloads Quickie from this phone and installs it.';

  @override
  String get inviteInstallStep =>
      'Tap Save, then open the downloaded file to install. Android may ask to allow installs from the browser.';

  @override
  String get inviteSplitInstall =>
      'This copy of Quickie can\'t be passed on (it was installed in parts). Ask them to get Quickie from the Play Store.';

  @override
  String get shareQuickieHint => 'Friend doesn\'t have Quickie? Share it';

  @override
  String get saveDownload => 'Download folder';

  @override
  String get saveDocuments => 'Documents folder';

  @override
  String get saveSdCard => 'SD card';

  @override
  String get sdCardNote =>
      'Kept in Quickie\'s folder on the card; removed if Quickie is uninstalled.';

  @override
  String get saveLocationSubfolders =>
      'Photos, videos, music and other files each get their own folder inside, and folders you receive keep their structure.';

  @override
  String savingNowIn(String path) {
    return 'Saving now in $path';
  }

  @override
  String get showWifiNameAndPassword =>
      'Can\'t scan? Show Wi-Fi name and password';

  @override
  String get joinByHandTitle => 'Join this phone\'s Wi-Fi';

  @override
  String get joinByHandExplain =>
      'On the other phone, open Wi-Fi settings, pick this network and type the password. Then open Quickie and tap Send: this phone appears.';

  @override
  String get highSpeedMode => 'High-speed mode';

  @override
  String get highSpeedModeHint => '5 GHz Wi-Fi Direct';

  @override
  String get soundWhenDone => 'Sound when done';

  @override
  String get bluetoothSpeedTip =>
      'Tip: turning Bluetooth off can make the transfer faster.';

  @override
  String get turnOff => 'Turn off';

  @override
  String get hotspotOpening => 'হটস্পট চালু হচ্ছে…';

  @override
  String get hotspotOn => 'হটস্পট চালু';

  @override
  String get hotspotOff => 'হটস্পট বন্ধ';

  @override
  String get hotspotNeedsLocation =>
      'হটস্পট চালু করতে Android-এ লোকেশন চালু থাকতে হবে।';

  @override
  String get hotspotNeedsPermission =>
      'হটস্পট চালু করতে Quickie-কে অনুমতি দিন।';

  @override
  String get hotspotOtherOn =>
      'অন্য একটি হটস্পট চালু আছে। সেটি বন্ধ করে আবার চেষ্টা করুন।';

  @override
  String get hotspotBlocked => 'এই ফোনে হটস্পট বন্ধ করে রাখা হয়েছে।';

  @override
  String get hotspotNoChannel =>
      'এখন কোনো ফাঁকা Wi-Fi চ্যানেল নেই। আবার চেষ্টা করুন।';

  @override
  String get hotspotUnsupported =>
      'এই ফোন হটস্পট চালু করতে পারে না। একই Wi-Fi ব্যবহার করুন।';

  @override
  String get hotspotFailed => 'হটস্পট চালু হয়নি। আবার চেষ্টা করুন।';

  @override
  String get show => 'দেখান';

  @override
  String get turnOnToConnect => 'সংযোগের জন্য এগুলো চালু করুন';

  @override
  String get turnOnReceiveExplain =>
      'যাতে অন্য ফোন আপনাকে খুঁজে পায় এবং আপনার হটস্পটে যুক্ত হতে পারে।';

  @override
  String get turnOnSendExplain =>
      'যাতে Quickie আশপাশের ফোন খুঁজে সেগুলোর সাথে যুক্ত হতে পারে।';

  @override
  String get locationAccess => 'লোকেশনের অনুমতি';

  @override
  String get locationForHotspotExplain =>
      'হটস্পট চালু করতে Android-এর এটি লাগে। Quickie কখনো আপনার অবস্থান দেখে না।';

  @override
  String get locationForScanExplain =>
      'Bluetooth দিয়ে ফোন খুঁজতে Android-এর এটি লাগে। Quickie কখনো আপনার অবস্থান দেখে না।';

  @override
  String get locationSwitchExplain =>
      'লোকেশন চালু করুন। পরে আবার বন্ধ করতে পারবেন।';

  @override
  String get wifiToJoinExplain => 'অন্য ফোনের হটস্পটে যুক্ত হতে লাগে';

  @override
  String get turnOnAll => 'সব চালু করুন';

  @override
  String get skip => 'এড়িয়ে যান';

  @override
  String get permissionsExplainMany =>
      'আশপাশের ফোন খুঁজে আপনার ফাইল পাঠাতে Quickie-এর এই অনুমতিগুলো লাগবে।';

  @override
  String get hotspotStopped => 'হটস্পট বন্ধ হয়ে গেছে। আবার চেষ্টা করুন।';

  @override
  String get receivedAppsHint =>
      'ইনস্টল চাপুন। কিছু ইনস্টল হওয়ার আগে Android আপনার অনুমতি চাইবে।';

  @override
  String joiningHotspotTitle(String name) {
    return '$name-এর হটস্পটে যুক্ত হচ্ছে';
  }

  @override
  String get joiningHotspotBody =>
      'Android সংযোগের অনুমতি চাইলে সংযোগ বোতামটি চাপুন।';

  @override
  String get hotspotWifiOn =>
      'Wi-Fi চালু থাকলে এই ফোনে হটস্পট চালু হয় না। ফাইল পেতে Wi-Fi বন্ধ করুন।';

  @override
  String get turnOffWifi => 'Wi-Fi বন্ধ করুন';

  @override
  String get install => 'ইনস্টল';

  @override
  String appInstalled(String name) {
    return '$name ইনস্টল হয়েছে';
  }

  @override
  String get allowInstallApps =>
      'Quickie-এর জন্য \"এই উৎস থেকে অনুমতি দিন\" চালু করুন, তারপর আবার ইনস্টল চাপুন।';

  @override
  String couldNotInstallApp(String name, String reason) {
    return '$name ইনস্টল করা যায়নি: $reason';
  }

  @override
  String moreAppsInHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'আরও $countটি অ্যাপ হিস্ট্রিতে',
      one: 'আরও ১টি অ্যাপ হিস্ট্রিতে',
    );
    return '$_temp0';
  }

  @override
  String get phoneStorage => 'ফোন স্টোরেজ';

  @override
  String get phoneStorageHint => 'সব ফোল্ডার দেখুন';

  @override
  String get internalStorage => 'ইন্টারনাল স্টোরেজ';

  @override
  String get folderEmpty => 'এই ফোল্ডারটি খালি';

  @override
  String addSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি যোগ করুন',
      one: '১টি যোগ করুন',
    );
    return '$_temp0';
  }

  @override
  String get allowAllFilesTitle => 'সব ফাইলে অ্যাক্সেস দিন';

  @override
  String get allowAllFilesExplain =>
      'ফোনের ফোল্ডার দেখতে ও যেকোনো ফাইল পাঠাতে পরের স্ক্রিনে Quickie-এর জন্য \"সব ফাইল পরিচালনার অনুমতি দিন\" চালু করুন। Quickie শুধু আপনার বেছে নেওয়া ফাইলগুলোই পড়ে।';
}
