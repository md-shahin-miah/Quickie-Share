// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get calculating => 'حساب لگایا جا رہا ہے…';

  @override
  String get almostDone => 'تقریباً مکمل';

  @override
  String aboutSecondsLeft(int seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    return 'تقریباً $secondsString سیکنڈ باقی';
  }

  @override
  String aboutMinutesLeft(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'تقریباً $minutesString منٹ باقی';
  }

  @override
  String aboutHoursMinutesLeft(int hours, int minutes) {
    final intl.NumberFormat hoursNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String hoursString = hoursNumberFormat.format(hours);
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'تقریباً $hoursString گھنٹے $minutesString منٹ باقی';
  }

  @override
  String durationSeconds(int seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$secondsString سیکنڈ',
      one: '1 سیکنڈ',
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

    return '$minutesString منٹ $secondsString سیکنڈ';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    final intl.NumberFormat hoursNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String hoursString = hoursNumberFormat.format(hours);
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$hoursString گھنٹے $minutesString منٹ';
  }

  @override
  String get justNow => 'ابھی ابھی';

  @override
  String minutesAgo(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$minutesString منٹ پہلے';
  }

  @override
  String get yesterday => 'کل';

  @override
  String get today => 'آج';

  @override
  String nPhotos(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString تصاویر',
      one: '1 تصویر',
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
      other: '$countString ویڈیوز',
      one: '1 ویڈیو',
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
      other: '$countString گانے',
      one: '1 گانا',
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
      other: '$countString فائلیں',
      one: '1 فائل',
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
      other: '$countString دیگر فائلیں',
      one: '1 دیگر فائل',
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
      other: '$countString افراد',
      one: '1 شخص',
    );
    return '$_temp0';
  }

  @override
  String get listSeparator => '، ';

  @override
  String get language => 'زبان';

  @override
  String get connectionHelp => 'کنکشن میں مدد';

  @override
  String get letsGetYouConnected => 'آئیے آپ کو جوڑتے ہیں';

  @override
  String get wifi => 'Wi-Fi';

  @override
  String get on => 'آن';

  @override
  String get turnOn => 'آن کریں';

  @override
  String get bluetooth => 'Bluetooth';

  @override
  String get helpsPhonesFindEachOther =>
      'فونز کو ایک دوسرے کو ڈھونڈنے میں مدد دیتا ہے';

  @override
  String get nearbyDevicesAccess => 'قریبی آلات کی اجازت';

  @override
  String get notNeeded => 'ضرورت نہیں';

  @override
  String get allowed => 'اجازت ہے';

  @override
  String get allow => 'اجازت دیں';

  @override
  String get location => 'مقام';

  @override
  String get quickTips => 'مختصر مشورے';

  @override
  String get tipFriendTapsReceive =>
      'آپ کا دوست Quickie کھول کر ’وصول کریں‘ دبائے۔';

  @override
  String get tipKeepClose => 'دونوں فون تقریباً 10 میٹر کے اندر رکھیں۔';

  @override
  String get searchAgain => 'دوبارہ تلاش کریں';

  @override
  String get fix => 'ٹھیک کریں';

  @override
  String get checkingYourPhone => 'آپ کا فون چیک ہو رہا ہے…';

  @override
  String get checkedAllGood => 'ہم نے آپ کا فون چیک کیا۔ سب کچھ درست ہے۔';

  @override
  String checkedProblems(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ہم نے آپ کا فون چیک کیا۔ $countString چیزیں ٹھیک کرنی ہیں۔',
      one: 'ہم نے آپ کا فون چیک کیا۔ ایک چیز ٹھیک کرنی ہے۔',
    );
    return '$_temp0';
  }

  @override
  String get connectWithQrInstead => 'اس کے بجائے QR کوڈ سے جڑیں';

  @override
  String get tipNotSameWifi =>
      'ایک ہی Wi-Fi پر نہیں؟ Bluetooth آن رکھیں، یا ان کی ’وصول کریں‘ اسکرین کا کوڈ اسکین کریں۔';

  @override
  String get kindDocuments => 'دستاویزات';

  @override
  String get kindEbooks => 'ای بکس';

  @override
  String get kindArchives => 'آرکائیوز';

  @override
  String get kindApks => 'APK فائلیں';

  @override
  String get kindApksHint => 'آپ کی ڈاؤن لوڈ کی ہوئی انسٹال فائلیں';

  @override
  String get kindAll => 'تمام فائلیں';

  @override
  String get kindAllHint => 'آپ کے فون کی اسٹوریج میں کچھ بھی';

  @override
  String get closeSearch => 'تلاش بند کریں';

  @override
  String get search => 'تلاش';

  @override
  String get searchByName => 'نام سے تلاش کریں';

  @override
  String get done => 'مکمل';

  @override
  String get send => 'بھیجیں';

  @override
  String get noPhotosOnPhone => 'اس فون پر کوئی تصویر نہیں';

  @override
  String get noVideosOnPhone => 'اس فون پر کوئی ویڈیو نہیں';

  @override
  String get deselectAll => 'سب ہٹائیں';

  @override
  String get selectAll => 'سب منتخب کریں';

  @override
  String get noMusicOnPhone => 'اس فون پر کوئی موسیقی نہیں';

  @override
  String get song => 'گانا';

  @override
  String get wholeFolder => 'پورا فولڈر';

  @override
  String get keepsStructure => 'اس کی ترتیب، نام اور تاریخیں برقرار رہتی ہیں';

  @override
  String get pickedFiles => 'منتخب فائلیں';

  @override
  String get noAppsToSend => 'بھیجنے کے لیے کوئی ایپ نہیں';

  @override
  String get allowAccess => 'اجازت دیں';

  @override
  String get noContactsOnPhone => 'اس فون پر کوئی رابطہ نہیں';

  @override
  String get noName => 'کوئی نام نہیں';

  @override
  String get adding => 'شامل کیا جا رہا ہے…';

  @override
  String get aMessage => 'ایک پیغام';

  @override
  String get nothingToPaste => 'پیسٹ کرنے کو کچھ نہیں';

  @override
  String get messageHint => 'پیغام، لنک یا Wi-Fi پاس ورڈ لکھیں یا پیسٹ کریں';

  @override
  String get paste => 'پیسٹ';

  @override
  String get clear => 'صاف کریں';

  @override
  String get tabPhotos => 'تصاویر';

  @override
  String get tabVideos => 'ویڈیوز';

  @override
  String get tabApps => 'ایپس';

  @override
  String get tabMusic => 'موسیقی';

  @override
  String get tabContacts => 'رابطے';

  @override
  String get tabFiles => 'فائلیں';

  @override
  String get tabText => 'تحریر';

  @override
  String sendToName(String name) {
    return '$name کو بھیجیں';
  }

  @override
  String get selectFiles => 'فائلیں منتخب کریں';

  @override
  String nothingMatches(String query) {
    return '\"$query\" سے کچھ نہیں ملا';
  }

  @override
  String addedFiles(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString فائلیں شامل ہوئیں',
      one: '1 فائل شامل ہوئی',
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
      other: 'فولڈرز سمیت $countString فائلیں شامل ہوئیں',
      one: 'فولڈر سمیت 1 فائل شامل ہوئی',
    );
    return '$_temp0';
  }

  @override
  String get appsAreSentAsApk =>
      'ایپس انسٹال فائل (APK) کے طور پر بھیجی جاتی ہیں۔ Play کی کچھ ایپس کئی حصوں میں آتی ہیں؛ Quickie ان سب کو ایک فولڈر میں بھیجتا ہے۔';

  @override
  String get allowAccessToContacts => 'رابطوں کی اجازت دیں';

  @override
  String get contactsAccessExplain =>
      'Quickie آپ کے رابطے صرف یہاں دکھانے کے لیے پڑھتا ہے۔ جن پر آپ نشان لگاتے ہیں وہ ایک رابطہ فائل کے طور پر سیدھے دوسرے فون پر جاتے ہیں۔';

  @override
  String get sentAsOneContactFile => 'ایک رابطہ فائل کے طور پر بھیجا جائے گا';

  @override
  String nTickedSentAsOneContactFile(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString پر نشان، ایک رابطہ فائل کے طور پر بھیجا جائے گا';
  }

  @override
  String get allowAccessToPhotos => 'تصاویر کی اجازت دیں';

  @override
  String get photosAccessExplain =>
      'Quickie صرف وہی تصاویر اور ویڈیوز پڑھتا ہے جو آپ بھیجنے کے لیے چنتے ہیں۔';

  @override
  String get nothingSelected => 'کچھ منتخب نہیں';

  @override
  String nSelected(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString منتخب';
  }

  @override
  String sizeAndAMessage(String size) {
    return '$size اور ایک پیغام';
  }

  @override
  String sizeInTotal(String size) {
    return 'کل $size';
  }

  @override
  String get messageEncryptedExplain =>
      'آپ کی منتخب فائلوں کے ساتھ اینڈ ٹو اینڈ انکرپٹڈ بھیجا جاتا ہے۔ دوسرا فون ایک ٹیپ میں اسے کاپی کر سکتا ہے یا لنک کھول سکتا ہے۔';

  @override
  String get directLinkNotAvailable => 'اس فون پر براہ راست کنکشن دستیاب نہیں';

  @override
  String get pickAtLeastOneFile => 'کم از کم ایک فائل منتخب کریں';

  @override
  String get nobodyJoinedYet => 'ابھی تک کوئی شامل نہیں ہوا';

  @override
  String couldNotJoinGroup(String error) {
    return 'گروپ میں شامل نہیں ہو سکے: $error';
  }

  @override
  String get groupShare => 'گروپ شیئر';

  @override
  String get leaveGroup => 'گروپ چھوڑیں';

  @override
  String get back => 'واپس';

  @override
  String get joiningTheGroup => 'گروپ میں شامل ہو رہے ہیں…';

  @override
  String get connectingSecurely => 'محفوظ طریقے سے جڑ رہا ہے۔';

  @override
  String youAreInGroup(String name) {
    return 'آپ $name کے گروپ میں ہیں';
  }

  @override
  String keepQuickieOpenGroup(String name) {
    return 'Quickie کھلا رکھیں۔ جب $name ’بھیجیں‘ دبائیں گے تو فائلیں آ جائیں گی۔';
  }

  @override
  String get receiving => 'وصول ہو رہا ہے…';

  @override
  String get couldNotJoin => 'شامل نہیں ہو سکے';

  @override
  String get somethingWentWrong => 'کچھ غلط ہو گیا۔';

  @override
  String get groupWasClosed => 'گروپ بند کر دیا گیا';

  @override
  String hostStoppedGroup(String name) {
    return '$name نے بھیجنے سے پہلے گروپ بند کر دیا۔';
  }

  @override
  String get theHost => 'میزبان';

  @override
  String get upTo8People => '8 افراد تک';

  @override
  String get joining => 'شامل ہو رہے ہیں…';

  @override
  String get invite => 'دعوت دیں';

  @override
  String get failed => 'ناکام';

  @override
  String get declined => 'مسترد';

  @override
  String get cancelled => 'منسوخ';

  @override
  String get sending => 'بھیجا جا رہا ہے…';

  @override
  String get chooseFiles => 'فائلیں چنیں';

  @override
  String get waitingForPeopleToJoin => 'لوگوں کے شامل ہونے کا انتظار';

  @override
  String get inviteToYourGroup => 'اپنے گروپ میں دعوت دیں';

  @override
  String get inviteToGroupExplain =>
      'ان کے فون پر: Quickie کھولیں، ’وصول کریں‘ دبائیں، پھر \"گروپ میں شامل ہو رہے ہیں؟ اس کا کوڈ اسکین کریں\"۔ ایک ہی Wi-Fi پر وہ کوڈ ٹائپ بھی کر سکتے ہیں۔';

  @override
  String get differentWifiStartDirectLink =>
      'الگ Wi-Fi؟ براہ راست کنکشن شروع کریں';

  @override
  String get friendsTapReceiveAndScan =>
      'دوست ’وصول کریں‘ دبا کر اسکین کریں، یا کوڈ درج کریں';

  @override
  String directLinkName(String name) {
    return 'براہ راست کنکشن: $name';
  }

  @override
  String joinedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'شامل ($countString)';
  }

  @override
  String get everyoneGetsFilesAtOnce =>
      'سب کو ایک ساتھ فائلیں ملتی ہیں۔ کسی کو قطار میں انتظار نہیں کرنا پڑتا۔';

  @override
  String get sendingToEveryone => 'سب کو بھیجا جا رہا ہے';

  @override
  String sendToNPeople(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString افراد کو بھیجیں',
      one: '1 شخص کو بھیجیں',
    );
    return '$_temp0';
  }

  @override
  String get history => 'تاریخچہ';

  @override
  String get clearAll => 'سب صاف کریں';

  @override
  String get all => 'سب';

  @override
  String get sent => 'بھیجا';

  @override
  String get received => 'وصول';

  @override
  String get nothingHereYet => 'یہاں ابھی کچھ نہیں';

  @override
  String get clearHistoryQ => 'تاریخچہ صاف کریں؟';

  @override
  String get clearHistoryExplain =>
      'یہ صرف اس فون کی فہرست ہٹاتا ہے۔ آپ کی فائلیں حذف نہیں ہوتیں۔';

  @override
  String get keep => 'رکھیں';

  @override
  String get sendAgain => 'دوبارہ بھیجیں';

  @override
  String get earlier => 'پہلے';

  @override
  String sentToName(String name) {
    return '$name کو بھیجا';
  }

  @override
  String receivedFromName(String name) {
    return '$name سے وصول';
  }

  @override
  String get historyEmptyExplain =>
      'آپ کی بھیجی اور وصول کی گئی منتقلیاں یہاں دکھائی دیتی ہیں، صرف اسی فون پر۔';

  @override
  String get filesNoLongerOnPhone => 'یہ فائلیں اب اس فون پر نہیں ہیں۔';

  @override
  String nFailed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString ناکام';
  }

  @override
  String get home => 'ہوم';

  @override
  String get settings => 'ترتیبات';

  @override
  String get receive => 'وصول کریں';

  @override
  String get friends => 'دوست';

  @override
  String get tapToSendInOneStep => 'ایک قدم میں بھیجنے کے لیے ٹیپ کریں';

  @override
  String get recentTransfers => 'حالیہ منتقلیاں';

  @override
  String get seeAll => 'سب دیکھیں';

  @override
  String get scanTheirCode => 'ان کا کوڈ اسکین کریں';

  @override
  String get showMyCode => 'میرا کوڈ دکھائیں';

  @override
  String get phoneClone => 'فون کلون';

  @override
  String get shareToPc => 'PC پر شیئر';

  @override
  String get toIphone => 'iPhone پر';

  @override
  String get add => 'شامل کریں';

  @override
  String deviceReadyToShare(String device) {
    return '$device · شیئر کے لیے تیار';
  }

  @override
  String get yourTransfersShowHere => 'آپ کی منتقلیاں یہاں دکھائی دیں گی۔';

  @override
  String get addAFriend => 'دوست شامل کریں';

  @override
  String get addFriendExplain =>
      'ایک بار بھیجیں یا وصول کریں، پھر \"دوست کے طور پر محفوظ کریں\" آن رکھیں۔ اگلی بار آپ ایک ٹیپ میں بھیج سکیں گے، اور وہ ’وصول کریں‘ کھولے بغیر آپ کو ڈھونڈ لیں گے۔';

  @override
  String get friendsYouSaveAppearHere =>
      'محفوظ کیے گئے دوست یہاں دکھائی دیتے ہیں، ایک ٹیپ میں بھیجیں۔';

  @override
  String get getStarted => 'شروع کریں';

  @override
  String get freeForeverNoSignup => 'ہمیشہ مفت · سائن اپ کی ضرورت نہیں';

  @override
  String get shareFilesInAFlash => 'پل بھر میں فائلیں شیئر کریں';

  @override
  String get welcomeTagline =>
      'قریبی فونز پر تصاویر، ویڈیوز اور بڑی فائلیں بھیجیں۔ انٹرنیٹ یا موبائل ڈیٹا کی ضرورت نہیں۔';

  @override
  String get superFast => 'انتہائی تیز';

  @override
  String get noInternet => 'انٹرنیٹ کے بغیر';

  @override
  String get noAds => 'کوئی اشتہار نہیں';

  @override
  String get editYourProfile => 'اپنی پروفائل میں ترمیم کریں';

  @override
  String get setUpYourProfile => 'اپنی پروفائل بنائیں';

  @override
  String get friendsSeeThis => 'جب آپ شیئر کرتے ہیں تو دوست یہ دیکھتے ہیں۔';

  @override
  String get pickAColour => 'ایک رنگ چنیں';

  @override
  String get yourName => 'آپ کا نام';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get continueLabel => 'جاری رکھیں';

  @override
  String get shownAs => 'یوں دکھائی دے گا: ';

  @override
  String get nearbyDevices => 'قریبی آلات';

  @override
  String get nearbyDevicesExplain => 'آپ کے آس پاس کے فونز ڈھونڈیں اور جڑیں';

  @override
  String get photosAndFiles => 'تصاویر اور فائلیں';

  @override
  String get photosAndFilesExplain => 'تاکہ آپ چن سکیں کہ کیا بھیجنا ہے';

  @override
  String get allowAndContinue => 'اجازت دیں اور جاری رکھیں';

  @override
  String get maybeLater => 'شاید بعد میں';

  @override
  String get allowAccessToShare => 'شیئر کرنے کی اجازت دیں';

  @override
  String get permissionsExplain =>
      'قریبی فونز ڈھونڈنے اور آپ کی فائلیں بھیجنے کے لیے Quickie کو دو اجازتیں چاہییں۔';

  @override
  String get privacyPromise =>
      'Quickie کبھی آپ کا مقام ٹریک نہیں کرتا اور نہ ہی آپ کا ڈیٹا جمع کرتا ہے۔ فائلیں صرف آپ کے چنے ہوئے فون پر جاتی ہیں۔';

  @override
  String stepOf(int step, int total) {
    final intl.NumberFormat stepNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String stepString = stepNumberFormat.format(step);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$totalString میں سے $stepString';
  }

  @override
  String get oldPhone => 'پرانا فون';

  @override
  String get connected => 'جڑا ہوا';

  @override
  String get chooseNewPhone => 'نیا فون چنیں';

  @override
  String get newPhone => 'نیا فون';

  @override
  String get tapToPick => 'چننے کے لیے ٹیپ کریں';

  @override
  String get chooseWhatToCopy => 'چنیں کیا کاپی کرنا ہے';

  @override
  String get tapToAllowAccess => 'اجازت دینے کے لیے ٹیپ کریں';

  @override
  String get messages => 'پیغامات';

  @override
  String get comingSoon => 'جلد آ رہا ہے';

  @override
  String get tapToPickFiles => 'فائلیں چننے کے لیے ٹیپ کریں';

  @override
  String get choosePhone => 'فون چنیں';

  @override
  String get startClone => 'کلون شروع کریں';

  @override
  String get sameWifiFastest => 'ایک ہی Wi-Fi، سب سے تیز';

  @override
  String get directLink => 'براہ راست کنکشن';

  @override
  String nItems(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString آئٹمز',
      one: '1 آئٹم',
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
      other: '$countString ایپس · Play Store سے',
      one: '1 ایپ · Play Store سے',
    );
    return '$_temp0';
  }

  @override
  String get appsReinstalledFromPlay =>
      'ایپس Play Store سے نئے سرے سے انسٹال ہوتی ہیں۔';

  @override
  String get gettingFilesReady => 'فائلیں تیار ہو رہی ہیں…';

  @override
  String sizeToCopy(String size) {
    return '$size کاپی ہوگا';
  }

  @override
  String aboutMinutesNothingUploaded(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'تقریباً $minutesString منٹ · کچھ بھی اپ لوڈ نہیں ہوتا';
  }

  @override
  String get connectYourNewPhone => 'اپنا نیا فون جوڑیں';

  @override
  String get connectNewPhoneExplain =>
      'نئے فون پر Quickie انسٹال کریں، کھولیں اور ’وصول کریں‘ دبائیں۔';

  @override
  String get scanNewPhonesCode => 'نئے فون کا کوڈ اسکین کریں';

  @override
  String get reinstallYourApps => 'اپنی ایپس دوبارہ انسٹال کریں';

  @override
  String get installed => 'انسٹال شدہ';

  @override
  String get get => 'انسٹال کریں';

  @override
  String couldNotReadAppList(String error) {
    return 'ایپس کی فہرست نہیں پڑھ سکے: $error';
  }

  @override
  String get everyAppAlreadyHere =>
      'پرانے فون کی ہر ایپ یہاں پہلے سے موجود ہے۔';

  @override
  String appsMissingExplain(int count, int total) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$totalString میں سے $countString ایپس ابھی اس فون پر نہیں ہیں۔ ہر ایک Play Store میں کھلتی ہے، تاکہ آپ کو تازہ اور محفوظ ورژن ملے۔';
  }

  @override
  String get chooseNewPhoneFirst => 'پہلے نیا فون چنیں';

  @override
  String get nothingToCopy => 'کاپی کرنے کو کچھ نہیں';

  @override
  String get mobileDataSaved => 'موبائل ڈیٹا بچا';

  @override
  String get filesShared => 'شیئر کی گئی فائلیں';

  @override
  String get saveLocation => 'محفوظ کرنے کی جگہ';

  @override
  String get quickieFolder => 'Quickie فولڈر';

  @override
  String get ok => 'ٹھیک ہے';

  @override
  String get darkMode => 'ڈارک موڈ';

  @override
  String get privacyAndSecurity => 'رازداری اور سیکیورٹی';

  @override
  String get privacyPolicy => 'رازداری کی پالیسی';

  @override
  String get aboutQuickie => 'Quickie کے بارے میں';

  @override
  String get edit => 'ترمیم';

  @override
  String saveLocationExplain(String path) {
    return 'وصول شدہ فائلیں یہاں محفوظ ہوتی ہیں:\n\n$path\n\nتصاویر، ویڈیوز، موسیقی اور دیگر فائلوں کا اپنا اپنا فولڈر ہوتا ہے، اور وصول شدہ فولڈرز کی ترتیب برقرار رہتی ہے۔';
  }

  @override
  String openInBrowser(String url) {
    return '$url براؤزر میں کھولیں';
  }

  @override
  String get ourCommitments => 'ہمارے وعدے';

  @override
  String get commitNoAds => 'منتقلی کی اسکرین پر کبھی کوئی اشتہار نہیں ہوگا۔';

  @override
  String get commitNoAccount =>
      'فائل بھیجنے کے لیے ہم کبھی اکاؤنٹ نہیں مانگیں گے۔';

  @override
  String get commitNoTracking =>
      'ہم کبھی آپ کا مقام ٹریک نہیں کریں گے۔ Android 12 اور اس سے پرانے ورژن اسے صرف براہ راست کنکشن کھولنے کے لیے مانگتے ہیں، اور Quickie اسے کبھی نہیں پڑھتا۔';

  @override
  String get commitNoUpload =>
      'ہم کبھی آپ کی فائلیں ایسے سرور پر اپ لوڈ نہیں کریں گے جو آپ نے نہیں چنا۔';

  @override
  String get commitNoSelling =>
      'ہم کبھی آپ کا ڈیٹا نہ بیچیں گے، نہ دلالی کریں گے، نہ شیئر کریں گے، اور بیچنے کو کوئی ڈیٹا ہے بھی نہیں۔';

  @override
  String get commitChangelog =>
      'اگر ان میں سے کچھ بدلا تو جاری ہونے سے پہلے چینج لاگ میں بتایا جائے گا۔';

  @override
  String get privacyP2pTitle => 'فائلیں فون سے فون جاتی ہیں';

  @override
  String get privacyP2pBody =>
      'کوئی اپ لوڈ، ریلے یا کیش نہیں۔ فائلیں کبھی کسی سرور تک نہیں پہنچتیں۔';

  @override
  String get privacyE2eTitle => 'اینڈ ٹو اینڈ انکرپٹڈ';

  @override
  String get privacyE2eBody =>
      'ہر منتقلی نئی X25519 کلیدیں اور ChaCha20-Poly1305 استعمال کرتی ہے۔ دونوں اسکرینوں پر ایک ہی 4 ہندسوں کا کوڈ دکھتا ہے تاکہ آپ دیکھ سکیں کہ بیچ میں کوئی نہیں۔';

  @override
  String get privacyCheckedTitle => 'پہنچنے پر جانچ';

  @override
  String get privacyCheckedBody =>
      'ہر فائل SHA-256 سے جانچی جاتی ہے۔ جو فائل میل نہ کھائے وہ دوبارہ لائی جاتی ہے، کبھی ٹوٹی ہوئی نہیں دی جاتی۔';

  @override
  String get privacyNoAccountTitle => 'نہ اکاؤنٹ، نہ ٹریکنگ';

  @override
  String get privacyNoAccountBody =>
      'نہ ای میل، نہ فون نمبر، نہ آپ کی فائلوں پر کوئی اینالیٹکس۔ آپ کے آلے کی شناخت اسی فون پر بنی ایک کلید ہے۔';

  @override
  String get privacyHistoryTitle => 'آپ کا تاریخچہ یہیں رہتا ہے';

  @override
  String get privacyHistoryBody =>
      'منتقلی کا تاریخچہ اور دوست صرف اسی فون پر محفوظ ہیں۔ جب چاہیں صاف کریں۔';

  @override
  String get versionLine =>
      'ورژن 1.0 · کوئی اشتہار نہیں۔ کوئی اکاؤنٹ نہیں۔ انٹرنیٹ کی ضرورت نہیں۔';

  @override
  String get transferEngineNote =>
      'منتقلی کا انجن (پروٹوکول، انکرپشن، دوبارہ شروع) اس ایپ کی سورس ریپوزیٹری میں ایک الگ اوپن سورس ماڈیول ہے۔';

  @override
  String get noFriendsYet =>
      'ابھی کوئی دوست نہیں۔ منتقلی کے بعد \"دوست کے طور پر محفوظ کریں\" آن رکھیں، وہ یہاں دکھائی دیں گے۔';

  @override
  String get friendsExplain =>
      'دوست اس فون کو دیکھ سکتے ہیں چاہے آپ نے ’وصول کریں‘ نہ کھولا ہو۔ ان کی فائلیں پھر بھی پہلے پوچھتی ہیں، جب تک آپ ’ہمیشہ قبول کریں‘ نہ چنیں۔';

  @override
  String get phone => 'فون';

  @override
  String get alwaysAccept => 'ہمیشہ قبول کریں';

  @override
  String get remove => 'ہٹائیں';

  @override
  String get transfer => 'منتقلی';

  @override
  String get sendingTitle => 'بھیجا جا رہا ہے';

  @override
  String get receivingTitle => 'وصول ہو رہا ہے';

  @override
  String get pause => 'روکیں';

  @override
  String get resume => 'جاری رکھیں';

  @override
  String get tryAgain => 'دوبارہ کوشش کریں';

  @override
  String get retryNow => 'ابھی دوبارہ کوشش کریں';

  @override
  String get addMore => 'مزید شامل کریں';

  @override
  String get close => 'بند کریں';

  @override
  String get cancel => 'منسوخ کریں';

  @override
  String get cancelTransferQ => 'منتقلی منسوخ کریں؟';

  @override
  String get keepGoing => 'جاری رکھیں';

  @override
  String get cancelTransfer => 'منتقلی منسوخ کریں';

  @override
  String get you => 'آپ';

  @override
  String get reconnecting => 'دوبارہ جڑ رہا ہے';

  @override
  String get waiting => 'انتظار';

  @override
  String get connecting => 'جڑ رہا ہے';

  @override
  String get connectingEllipsis => 'جڑ رہا ہے…';

  @override
  String get reconnectingEllipsis => 'دوبارہ جڑ رہا ہے…';

  @override
  String get stopped => 'رک گیا';

  @override
  String get connectionLostSafe => 'کنکشن ٹوٹ گیا۔ آپ کی فائلیں محفوظ ہیں۔';

  @override
  String get notSent => 'نہیں بھیجا گیا';

  @override
  String get transferWasCancelled => 'منتقلی منسوخ کر دی گئی۔';

  @override
  String get checking => 'جانچ جاری';

  @override
  String filesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'فائلیں ($countString)';
  }

  @override
  String nDone(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString مکمل';
  }

  @override
  String nReceived(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString وصول';
  }

  @override
  String notVisibleSendFromHome(String name) {
    return '$name ابھی نظر نہیں آ رہے۔ ہوم سے دوبارہ بھیجیں۔';
  }

  @override
  String cancelSendExplain(String name) {
    return 'جو فائلیں $name کو مل چکی ہیں وہ ان کے فون پر رہیں گی۔';
  }

  @override
  String get cancelReceiveExplain =>
      'وصول شدہ فائلیں آپ کے Quickie فولڈر میں رہیں گی۔';

  @override
  String pausedBy(String name) {
    return '$name نے روکا';
  }

  @override
  String get paused => 'رکا ہوا';

  @override
  String waitingForAccept(String name) {
    return '$name کے قبول کرنے کا انتظار';
  }

  @override
  String get askThemToTapAccept => 'انہیں ’قبول کریں‘ دبانے کو کہیں۔';

  @override
  String checkTheirCode(String code) {
    return 'دیکھیں کہ ان کے فون پر کوڈ $code دکھ رہا ہے۔';
  }

  @override
  String reconnectingExplain(String size) {
    return 'Quickie دوبارہ جڑ رہا ہے اور $size سے آگے جاری رکھے گا۔ دوبارہ شروع کرنے کی ضرورت نہیں۔';
  }

  @override
  String filesArrivedOf(int count, int total) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$totalString میں سے $countString فائلیں پہنچیں';
  }

  @override
  String get transferStopped => 'منتقلی رک گئی';

  @override
  String peerDeclined(String name) {
    return '$name نے مسترد کر دیا۔';
  }

  @override
  String sizeOf(String transferred, String size) {
    return '$size میں سے $transferred';
  }

  @override
  String pausedPercent(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'رکا ہوا $percentString%';
  }

  @override
  String get size => 'سائز';

  @override
  String get speed => 'رفتار';

  @override
  String get savedInDownloadQuickie =>
      'Download/Quickie میں محفوظ۔ کھولنے کے لیے فائل پر ٹیپ کریں۔';

  @override
  String get nextTimeConnectInstantly => 'اگلی بار فوراً جڑیں گے۔';

  @override
  String get sendMoreFiles => 'مزید فائلیں بھیجیں';

  @override
  String get backToHome => 'ہوم پر واپس';

  @override
  String get importContacts => 'رابطے درآمد کریں';

  @override
  String get reinstallApps => 'ایپس دوبارہ انسٹال کریں';

  @override
  String get messageSent => 'پیغام بھیج دیا!';

  @override
  String get messageReceived => 'پیغام موصول!';

  @override
  String get transferComplete => 'منتقلی مکمل!';

  @override
  String toName(String name) {
    return '$name کو';
  }

  @override
  String fromName(String name) {
    return '$name سے';
  }

  @override
  String filesSentToIn(int count, String name, String time) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$time میں $name کو $countString فائلیں بھیجیں',
      one: '$time میں $name کو 1 فائل بھیجی',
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
      other: '$time میں $name سے $countString فائلیں ملیں',
      one: '$time میں $name سے 1 فائل ملی',
    );
    return '$_temp0';
  }

  @override
  String savedAsFriend(String name) {
    return '$name دوست کے طور پر محفوظ ہے';
  }

  @override
  String saveAsFriend(String name) {
    return '$name کو دوست کے طور پر محفوظ کریں';
  }

  @override
  String get sendTo => 'بھیجیں';

  @override
  String get groupShareLower => 'گروپ شیئر';

  @override
  String get scanQr => 'QR اسکین کریں';

  @override
  String get messageWord => 'پیغام';

  @override
  String get searchingNearbyPhones => 'قریبی فون تلاش ہو رہے ہیں…';

  @override
  String get tapAPhoneToSend => 'بھیجنے کے لیے کسی فون پر ٹیپ کریں';

  @override
  String nearbyPhonesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'قریبی فون ($countString)';
  }

  @override
  String get askFriendOpenReceive =>
      'اپنے دوست سے Quickie کھول کر ’وصول کریں‘ دبانے کو کہیں۔ ایک ہی Wi-Fi والے فون ایک دو سیکنڈ میں دکھتے ہیں؛ باقی Bluetooth سے دکھتے ہیں۔';

  @override
  String get cantFindFriend => 'دوست نہیں مل رہا؟ ';

  @override
  String get getHelp => 'مدد لیں';

  @override
  String get friendBadge => 'دوست';

  @override
  String get orLetThemScan => 'یا انہیں اپنا کوڈ اسکین کرنے دیں';

  @override
  String get worksWithoutSameWifi => 'ایک ہی Wi-Fi کے بغیر بھی کام کرتا ہے';

  @override
  String get joiningGroupScan =>
      'گروپ میں شامل ہو رہے ہیں؟ اس کا کوڈ اسکین کریں';

  @override
  String get receiveFromIphoneOrPc => 'iPhone یا PC سے وصول کریں';

  @override
  String get waitingForSender => 'بھیجنے والے کا انتظار…';

  @override
  String askFriendTapSendAndPick(String name) {
    return 'اپنے دوست سے ’بھیجیں‘ دبا کر $name چننے کو کہیں';
  }

  @override
  String get notVisibleTapReceiveAgain =>
      'نظر نہیں آ رہا۔ واپس جا کر دوبارہ ’وصول کریں‘ دبائیں۔';

  @override
  String visibleFor(String time) {
    return 'قریبی فونز کو $time تک دکھائی دے گا';
  }

  @override
  String couldNotStartReceiving(String error) {
    return 'وصولی شروع نہیں ہو سکی: $error';
  }

  @override
  String get scanAQuickieCode => 'Quickie کوڈ اسکین کریں';

  @override
  String get orTypeTheirCode => 'یا ان کا کوڈ ٹائپ کریں';

  @override
  String get connect => 'جوڑیں';

  @override
  String get thatIsGroupCode =>
      'یہ گروپ کوڈ ہے۔ نئے فون کا ’وصول کریں‘ کوڈ اسکین کریں۔';

  @override
  String get cameraOffTypeCode =>
      'کیمرے کی اجازت بند ہے۔ آپ نیچے کوڈ ٹائپ کر سکتے ہیں۔';

  @override
  String get typeCodeExplain =>
      'ان کے QR کوڈ کے نیچے کے 6 حروف اور ہندسے۔ ایک ہی Wi-Fi پر ہونے پر کام کرتا ہے۔';

  @override
  String get decline => 'مسترد کریں';

  @override
  String get accept => 'قبول کریں';

  @override
  String wantsToSendYou(String name) {
    return '$name آپ کو بھیجنا چاہتے ہیں';
  }

  @override
  String checkPhoneShowsSameCode(String name) {
    return 'دیکھیں کہ $name کے فون پر یہی کوڈ دکھ رہا ہے';
  }

  @override
  String alwaysAcceptFrom(String name) {
    return '$name کی فائلیں ہمیشہ قبول کریں';
  }

  @override
  String notEnoughSpace(String size) {
    return 'کافی جگہ نہیں: $size خالی۔';
  }

  @override
  String get savesToQuickieFolder => 'Quickie فولڈر میں محفوظ ہوگا';

  @override
  String savesToQuickieFolderFree(String size) {
    return 'Quickie فولڈر میں محفوظ ہوگا · $size خالی';
  }

  @override
  String peerCancelledTransfer(String name) {
    return '$name نے منتقلی منسوخ کر دی';
  }

  @override
  String get messageTitle => 'پیغام';

  @override
  String get messageCopied => 'پیغام کاپی ہو گیا';

  @override
  String get copy => 'کاپی';

  @override
  String get noAppForLink => 'یہ لنک کھولنے کے لیے کوئی ایپ نہیں';

  @override
  String get openLink => 'لنک کھولیں';

  @override
  String get computerWord => 'کمپیوٹر';

  @override
  String get needsNearbyForDirectLink =>
      'براہ راست کنکشن شروع کرنے کے لیے Quickie کو قریبی آلات کی اجازت چاہیے۔';

  @override
  String get sendToIphone => 'iPhone پر بھیجیں';

  @override
  String get sendFilesToAnyIphone => 'کسی بھی iPhone پر فائلیں بھیجیں';

  @override
  String get sendFilesToAnyComputer => 'کسی بھی کمپیوٹر پر فائلیں بھیجیں';

  @override
  String get noAppToInstallIphone =>
      'کوئی ایپ انسٹال نہیں کرنی۔ کسی بھی iPhone یا iPad کے Safari میں کام کرتا ہے۔';

  @override
  String get noAppToInstallPc =>
      'کوئی ایپ انسٹال نہیں کرنی۔ Windows، Mac یا iPhone کے کسی بھی براؤزر میں کام کرتا ہے۔';

  @override
  String couldNotStart(String error) {
    return 'شروع نہیں ہو سکا: $error';
  }

  @override
  String get browserConnected =>
      'جڑا ہوا · براؤزر اب فائلیں بھیج اور محفوظ کر سکتا ہے';

  @override
  String waitingForDeviceToConnect(String device) {
    return '$device کے جڑنے کا انتظار…';
  }

  @override
  String sharingFiles(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString فائلیں شیئر ہو رہی ہیں',
      one: '1 فائل شیئر ہو رہی ہے',
    );
    return '$_temp0';
  }

  @override
  String nSaved(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString محفوظ';
  }

  @override
  String get receivedFromBrowser => 'براؤزر سے وصول';

  @override
  String get changeFilesToShare => 'شیئر کی فائلیں بدلیں';

  @override
  String get chooseFilesToShare => 'شیئر کے لیے فائلیں چنیں';

  @override
  String connectDeviceToWifi(String device) {
    return '$device کو اپنے Wi-Fi سے جوڑیں';
  }

  @override
  String get noSharedWifiJoin => 'ایک ہی Wi-Fi نہیں؟ اس سے جڑیں: ';

  @override
  String get passwordInline => '، پاس ورڈ ';

  @override
  String scanWithCameraToJoin(String device) {
    return 'جڑنے کے لیے $device کے کیمرے سے اسکین کریں';
  }

  @override
  String get noSharedWifiStartDirectLink =>
      'ایک ہی Wi-Fi نہیں؟ براہ راست کنکشن شروع کریں';

  @override
  String get connectToWifiFirst => 'پہلے Wi-Fi سے جڑیں';

  @override
  String get addressCopied => 'پتہ کاپی ہو گیا';

  @override
  String ifThatDoesNotOpen(String addresses) {
    return 'اگر وہ نہ کھلے تو آزمائیں $addresses';
  }

  @override
  String orScanWithCameraToOpen(String device) {
    return 'یا اسے کھولنے کے لیے $device کے کیمرے سے اسکین کریں';
  }

  @override
  String get dragAndDropFiles => 'شیئر کرنے کے لیے فائلیں گھسیٹ کر چھوڑیں';

  @override
  String get openThisAddress => 'یہ پتہ براؤزر میں کھولیں';

  @override
  String get computerName => 'کمپیوٹر';

  @override
  String get transferringFiles => 'فائلیں منتقل ہو رہی ہیں';

  @override
  String couldNotJoinDirectLink(String name, String ssid) {
    return '$name کے براہ راست کنکشن سے نہیں جڑ سکے۔ Wi-Fi ترتیبات میں $ssid سے جڑ کر دیکھیں۔';
  }

  @override
  String get noPhoneWithCode =>
      'اس کوڈ والا کوئی فون قریب نہیں۔ کوڈ استعمال کرنے کے لیے دونوں فون ایک ہی Wi-Fi پر ہونے چاہییں؛ ورنہ QR کوڈ اسکین کریں۔';

  @override
  String get pickFileOrMessage => 'کم از کم ایک فائل چنیں یا پیغام لکھیں';

  @override
  String get notAQuickieCode => 'یہ Quickie کوڈ نہیں ہے';

  @override
  String get codesHaveSix => 'کوڈ میں 6 حروف اور ہندسے ہوتے ہیں';

  @override
  String filesAndAMessage(String files) {
    return '$files اور ایک پیغام';
  }

  @override
  String get quickTools => 'فوری ٹولز';

  @override
  String notNearbyAskReceive(String name) {
    return '$name قریب نہیں ہیں۔ ان سے Quickie کھول کر ’وصول کریں‘ دبانے کو کہیں۔';
  }

  @override
  String joinTheirHotspot(String name) {
    return '$name کا ہاٹ اسپاٹ آن ہے۔ اپنی Wi-Fi ترتیبات میں اس سے جڑیں، پھر دوبارہ بھیجیں۔';
  }

  @override
  String get phoneHotspotOnReceive =>
      'آپ کا ہاٹ اسپاٹ آن ہے۔ آپ کا دوست اپنی Wi-Fi ترتیبات میں اس سے جڑ جائے، پھر آپ اس کی ’بھیجیں‘ اسکرین پر نظر آئیں گے۔';

  @override
  String get phoneHotspotOnGroup =>
      'آپ کا ہاٹ اسپاٹ پہلے سے آن ہے۔ سب سے کہیں کہ اپنی Wi-Fi ترتیبات میں اس سے جڑیں؛ پھر وہ کوڈ اسکین یا ٹائپ کر سکتے ہیں۔';

  @override
  String get phoneHotspotOnWeb =>
      'آپ کا ہاٹ اسپاٹ پہلے سے آن ہے۔ کمپیوٹر کو اس سے جوڑیں، پھر نیچے دیا گیا پتہ کھولیں۔';

  @override
  String get errClosed => 'دوسرے فون نے کنکشن بند کر دیا';

  @override
  String get errWrongPhone => 'یہ وہ فون نہیں جو آپ نے چنا';

  @override
  String get errNoCode => 'یہ کوڈ اب فعال نہیں۔ موجودہ کوڈ مانگیں۔';

  @override
  String get errNotQuickie => 'یہ Quickie فون نہیں ہے';

  @override
  String get errOldVersion => 'دوسرے فون کو Quickie اپ ڈیٹ کرنا ہوگا';

  @override
  String get errGroupUnreachable => 'گروپ تک نہیں پہنچ سکے';

  @override
  String get errSenderCancelled => 'بھیجنے والے نے منسوخ کر دیا';

  @override
  String get errConnectionLost => 'کنکشن ٹوٹ گیا';

  @override
  String get errYouCancelled => 'آپ نے منسوخ کیا';

  @override
  String get errNoAddress => 'اس نیٹ ورک پر دوسرا فون نہیں ملا';

  @override
  String get errOtherCancelled => 'دوسرے فون نے منسوخ کر دیا';

  @override
  String get errNotVisible =>
      'دوسرا فون نظر نہیں آ رہا۔ ان سے ’وصول کریں‘ دبانے کو کہیں۔';

  @override
  String get errNoSpace => 'دوسرے فون میں کافی جگہ نہیں';

  @override
  String get errDeclined => 'دوسرے فون نے مسترد کر دیا';

  @override
  String get errNotReceiving => 'دوسرا فون ابھی وصول نہیں کر رہا';

  @override
  String get errUnreachable => 'دوسرے فون تک نہیں پہنچ سکے';

  @override
  String get errTimeout => 'دوسرے فون نے وقت پر جواب نہیں دیا';

  @override
  String errNotVerified(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString فائلوں کی تصدیق نہیں ہو سکی',
      one: '1 فائل کی تصدیق نہیں ہو سکی',
    );
    return '$_temp0';
  }

  @override
  String errConnectionProblem(String detail) {
    return 'کنکشن میں مسئلہ: $detail';
  }

  @override
  String errCouldNotRead(String what) {
    return '$what نہیں پڑھ سکے';
  }

  @override
  String errSomethingWrong(String detail) {
    return 'کچھ غلط ہو گیا: $detail';
  }

  @override
  String joinHotspotExplain(String device) {
    return '$device پر اس فون کے Wi-Fi سے جڑیں: کیمرے سے کوڈ اسکین کریں، یا Wi-Fi ترتیبات میں نیچے دیا گیا نام اور پاس ورڈ درج کریں۔';
  }

  @override
  String get wifiNameLabel => 'Wi-Fi کا نام';

  @override
  String get wifiPasswordLabel => 'پاس ورڈ';

  @override
  String copiedValue(String label) {
    return '$label کاپی ہو گیا';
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
  String get hotspotOpening => 'ہاٹ اسپاٹ آن ہو رہا ہے…';

  @override
  String get hotspotOn => 'ہاٹ اسپاٹ آن ہے';

  @override
  String get hotspotOff => 'ہاٹ اسپاٹ بند ہے';

  @override
  String get hotspotNeedsLocation =>
      'ہاٹ اسپاٹ آن کرنے کے لیے Android میں لوکیشن آن ہونی چاہیے۔';

  @override
  String get hotspotNeedsPermission =>
      'ہاٹ اسپاٹ آن کرنے کے لیے Quickie کو اجازت دیں۔';

  @override
  String get hotspotOtherOn =>
      'کوئی دوسرا ہاٹ اسپاٹ آن ہے۔ اسے بند کر کے دوبارہ کوشش کریں۔';

  @override
  String get hotspotBlocked => 'اس فون پر ہاٹ اسپاٹ بند کیے گئے ہیں۔';

  @override
  String get hotspotNoChannel =>
      'ابھی کوئی خالی Wi-Fi چینل نہیں ہے۔ دوبارہ کوشش کریں۔';

  @override
  String get hotspotUnsupported =>
      'یہ فون ہاٹ اسپاٹ نہیں کھول سکتا۔ اس کے بجائے ایک ہی Wi-Fi استعمال کریں۔';

  @override
  String get hotspotFailed => 'ہاٹ اسپاٹ آن نہیں ہوا۔ دوبارہ کوشش کریں۔';

  @override
  String get show => 'دکھائیں';

  @override
  String get turnOnToConnect => 'جڑنے کے لیے یہ آن کریں';

  @override
  String get turnOnReceiveExplain =>
      'تاکہ دوسرا فون آپ کو ڈھونڈ سکے اور آپ کے ہاٹ اسپاٹ سے جڑ سکے۔';

  @override
  String get turnOnSendExplain =>
      'تاکہ Quickie آس پاس کے فونز ڈھونڈ کر ان سے جڑ سکے۔';

  @override
  String get locationAccess => 'لوکیشن کی اجازت';

  @override
  String get locationForHotspotExplain =>
      'ہاٹ اسپاٹ کھولنے کے لیے Android کو اس کی ضرورت ہے۔ Quickie کبھی نہیں دیکھتا کہ آپ کہاں ہیں۔';

  @override
  String get locationForScanExplain =>
      'Bluetooth سے فون ڈھونڈنے کے لیے Android کو اس کی ضرورت ہے۔ Quickie کبھی نہیں دیکھتا کہ آپ کہاں ہیں۔';

  @override
  String get locationSwitchExplain =>
      'لوکیشن آن کریں۔ بعد میں آپ اسے دوبارہ بند کر سکتے ہیں۔';

  @override
  String get wifiToJoinExplain => 'دوسرے فون کے ہاٹ اسپاٹ سے جڑنے کے لیے ضروری';

  @override
  String get turnOnAll => 'سب آن کریں';

  @override
  String get skip => 'چھوڑیں';

  @override
  String get permissionsExplainMany =>
      'آس پاس کے فونز ڈھونڈنے اور آپ کی فائلیں بھیجنے کے لیے Quickie کو یہ اجازتیں چاہییں۔';

  @override
  String get hotspotStopped => 'ہاٹ اسپاٹ بند ہو گیا۔ دوبارہ کوشش کریں۔';

  @override
  String get receivedAppsHint =>
      'انسٹال پر ٹیپ کریں۔ کچھ بھی انسٹال ہونے سے پہلے Android آپ سے تصدیق کرے گا۔';

  @override
  String joiningHotspotTitle(String name) {
    return '$name کے ہاٹ اسپاٹ سے جڑ رہے ہیں';
  }

  @override
  String get joiningHotspotBody =>
      'اگر Android جڑنے کا پوچھے تو کنیکٹ کا بٹن دبائیں۔';

  @override
  String get hotspotWifiOn =>
      'Wi-Fi آن ہونے پر اس فون میں ہاٹ اسپاٹ نہیں چل سکتا۔ فائلیں وصول کرنے کے لیے Wi-Fi بند کریں۔';

  @override
  String get turnOffWifi => 'Wi-Fi بند کریں';

  @override
  String get install => 'انسٹال کریں';

  @override
  String appInstalled(String name) {
    return '$name انسٹال ہو گئی';
  }

  @override
  String get allowInstallApps =>
      'Quickie کے لیے \"اس ذریعے سے اجازت دیں\" آن کریں، پھر دوبارہ انسٹال پر ٹیپ کریں۔';

  @override
  String couldNotInstallApp(String name, String reason) {
    return '$name انسٹال نہیں ہو سکی: $reason';
  }

  @override
  String moreAppsInHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ہسٹری میں $count اور ایپس',
      one: 'ہسٹری میں 1 اور ایپ',
    );
    return '$_temp0';
  }

  @override
  String get phoneStorage => 'فون اسٹوریج';

  @override
  String get phoneStorageHint => 'ہر فولڈر دیکھیں';

  @override
  String get internalStorage => 'انٹرنل اسٹوریج';

  @override
  String get folderEmpty => 'یہ فولڈر خالی ہے';

  @override
  String addSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آئٹمز شامل کریں',
      one: '1 آئٹم شامل کریں',
    );
    return '$_temp0';
  }

  @override
  String get allowAllFilesTitle => 'تمام فائلوں تک رسائی دیں';

  @override
  String get allowAllFilesExplain =>
      'فون کے فولڈر دیکھنے اور کوئی بھی فائل بھیجنے کے لیے، اگلی اسکرین پر Quickie کے لیے \"تمام فائلوں کے انتظام کی اجازت دیں\" آن کریں۔ Quickie صرف وہی فائلیں پڑھتا ہے جو آپ بھیجنے کے لیے چنتے ہیں۔';
}
