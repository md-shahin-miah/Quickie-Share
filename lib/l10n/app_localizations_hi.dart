// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get calculating => 'हिसाब लगाया जा रहा है…';

  @override
  String get almostDone => 'लगभग पूरा';

  @override
  String aboutSecondsLeft(int seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    return 'लगभग $secondsString सेकंड बाकी';
  }

  @override
  String aboutMinutesLeft(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'लगभग $minutesString मिनट बाकी';
  }

  @override
  String aboutHoursMinutesLeft(int hours, int minutes) {
    final intl.NumberFormat hoursNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String hoursString = hoursNumberFormat.format(hours);
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'लगभग $hoursString घंटे $minutesString मिनट बाकी';
  }

  @override
  String durationSeconds(int seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$secondsString सेकंड',
      one: '1 सेकंड',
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

    return '$minutesString मिनट $secondsString सेकंड';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    final intl.NumberFormat hoursNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String hoursString = hoursNumberFormat.format(hours);
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$hoursString घंटे $minutesString मिनट';
  }

  @override
  String get justNow => 'अभी-अभी';

  @override
  String minutesAgo(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$minutesString मिनट पहले';
  }

  @override
  String get yesterday => 'कल';

  @override
  String get today => 'आज';

  @override
  String nPhotos(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString फ़ोटो',
      one: '1 फ़ोटो',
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
      other: '$countString वीडियो',
      one: '1 वीडियो',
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
      other: '$countString गाने',
      one: '1 गाना',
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
      other: '$countString फ़ाइलें',
      one: '1 फ़ाइल',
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
      other: '$countString अन्य फ़ाइलें',
      one: '1 अन्य फ़ाइल',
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
      other: '$countString लोग',
      one: '1 व्यक्ति',
    );
    return '$_temp0';
  }

  @override
  String get listSeparator => ', ';

  @override
  String get language => 'भाषा';

  @override
  String get connectionHelp => 'कनेक्शन में मदद';

  @override
  String get letsGetYouConnected => 'चलिए आपको कनेक्ट करते हैं';

  @override
  String get wifi => 'Wi-Fi';

  @override
  String get on => 'चालू';

  @override
  String get turnOn => 'चालू करें';

  @override
  String get bluetooth => 'Bluetooth';

  @override
  String get helpsPhonesFindEachOther =>
      'फ़ोन को एक-दूसरे को ढूंढने में मदद करता है';

  @override
  String get nearbyDevicesAccess => 'आस-पास के डिवाइस की अनुमति';

  @override
  String get notNeeded => 'ज़रूरी नहीं';

  @override
  String get allowed => 'अनुमति है';

  @override
  String get allow => 'अनुमति दें';

  @override
  String get location => 'लोकेशन';

  @override
  String get quickTips => 'छोटे सुझाव';

  @override
  String get tipFriendTapsReceive => 'आपका दोस्त Quickie खोलकर ‘पाएं’ दबाए।';

  @override
  String get tipKeepClose => 'दोनों फ़ोन लगभग 10 मीटर के अंदर रखें।';

  @override
  String get searchAgain => 'फिर से खोजें';

  @override
  String get fix => 'ठीक करें';

  @override
  String get checkingYourPhone => 'आपका फ़ोन जांचा जा रहा है…';

  @override
  String get checkedAllGood => 'हमने आपका फ़ोन जांचा। सब ठीक है।';

  @override
  String checkedProblems(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हमने आपका फ़ोन जांचा। $countString चीज़ें ठीक करनी हैं।',
      one: 'हमने आपका फ़ोन जांचा। एक चीज़ ठीक करनी है।',
    );
    return '$_temp0';
  }

  @override
  String get connectWithQrInstead => 'इसके बजाय QR कोड से कनेक्ट करें';

  @override
  String get tipNotSameWifi =>
      'एक ही Wi-Fi पर नहीं हैं? Bluetooth चालू रखें, या उनकी ‘पाएं’ स्क्रीन का कोड स्कैन करें।';

  @override
  String get kindDocuments => 'दस्तावेज़';

  @override
  String get kindEbooks => 'ई-बुक';

  @override
  String get kindArchives => 'आर्काइव';

  @override
  String get kindApks => 'APK फ़ाइलें';

  @override
  String get kindApksHint => 'आपकी डाउनलोड की हुई इंस्टॉल फ़ाइलें';

  @override
  String get kindAll => 'सभी फ़ाइलें';

  @override
  String get kindAllHint => 'आपके फ़ोन की स्टोरेज में कुछ भी';

  @override
  String get closeSearch => 'खोज बंद करें';

  @override
  String get search => 'खोजें';

  @override
  String get searchByName => 'नाम से खोजें';

  @override
  String get done => 'हो गया';

  @override
  String get send => 'भेजें';

  @override
  String get noPhotosOnPhone => 'इस फ़ोन पर कोई फ़ोटो नहीं';

  @override
  String get noVideosOnPhone => 'इस फ़ोन पर कोई वीडियो नहीं';

  @override
  String get deselectAll => 'सभी हटाएं';

  @override
  String get selectAll => 'सभी चुनें';

  @override
  String get noMusicOnPhone => 'इस फ़ोन पर कोई गाना नहीं';

  @override
  String get song => 'गाना';

  @override
  String get wholeFolder => 'पूरा फ़ोल्डर';

  @override
  String get keepsStructure => 'इसकी बनावट, नाम और तारीखें बनी रहती हैं';

  @override
  String get pickedFiles => 'चुनी गई फ़ाइलें';

  @override
  String get noAppsToSend => 'भेजने के लिए कोई ऐप नहीं';

  @override
  String get allowAccess => 'अनुमति दें';

  @override
  String get noContactsOnPhone => 'इस फ़ोन पर कोई संपर्क नहीं';

  @override
  String get noName => 'कोई नाम नहीं';

  @override
  String get adding => 'जोड़ा जा रहा है…';

  @override
  String get aMessage => 'एक संदेश';

  @override
  String get nothingToPaste => 'पेस्ट करने के लिए कुछ नहीं';

  @override
  String get messageHint =>
      'कोई संदेश, लिंक या Wi-Fi पासवर्ड लिखें या पेस्ट करें';

  @override
  String get paste => 'पेस्ट';

  @override
  String get clear => 'मिटाएं';

  @override
  String get tabPhotos => 'फ़ोटो';

  @override
  String get tabVideos => 'वीडियो';

  @override
  String get tabApps => 'ऐप';

  @override
  String get tabMusic => 'संगीत';

  @override
  String get tabContacts => 'संपर्क';

  @override
  String get tabFiles => 'फ़ाइलें';

  @override
  String get tabText => 'टेक्स्ट';

  @override
  String sendToName(String name) {
    return '$name को भेजें';
  }

  @override
  String get selectFiles => 'फ़ाइलें चुनें';

  @override
  String nothingMatches(String query) {
    return '\"$query\" से कुछ नहीं मिला';
  }

  @override
  String addedFiles(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString फ़ाइलें जोड़ी गईं',
      one: '1 फ़ाइल जोड़ी गई',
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
      other: 'फ़ोल्डर के साथ $countString फ़ाइलें जोड़ी गईं',
      one: 'फ़ोल्डर के साथ 1 फ़ाइल जोड़ी गई',
    );
    return '$_temp0';
  }

  @override
  String get appsAreSentAsApk =>
      'ऐप इंस्टॉल फ़ाइल (APK) के रूप में भेजे जाते हैं। Play के कुछ ऐप कई हिस्सों में आते हैं; Quickie उन सभी को एक फ़ोल्डर में भेजता है।';

  @override
  String get allowAccessToContacts => 'संपर्कों की अनुमति दें';

  @override
  String get contactsAccessExplain =>
      'Quickie आपके संपर्क सिर्फ़ यहां दिखाने के लिए पढ़ता है। जिन पर आप टिक करते हैं वे एक संपर्क फ़ाइल के रूप में सीधे दूसरे फ़ोन पर जाते हैं।';

  @override
  String get sentAsOneContactFile => 'एक संपर्क फ़ाइल के रूप में भेजा जाएगा';

  @override
  String nTickedSentAsOneContactFile(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString पर टिक, एक संपर्क फ़ाइल के रूप में भेजा जाएगा';
  }

  @override
  String get allowAccessToPhotos => 'फ़ोटो की अनुमति दें';

  @override
  String get photosAccessExplain =>
      'Quickie सिर्फ़ वही फ़ोटो और वीडियो पढ़ता है जिन्हें आप भेजने के लिए चुनते हैं।';

  @override
  String get nothingSelected => 'कुछ नहीं चुना गया';

  @override
  String nSelected(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString चुने गए';
  }

  @override
  String sizeAndAMessage(String size) {
    return '$size और एक संदेश';
  }

  @override
  String sizeInTotal(String size) {
    return 'कुल $size';
  }

  @override
  String get messageEncryptedExplain =>
      'आपकी चुनी फ़ाइलों के साथ एंड-टू-एंड एन्क्रिप्टेड भेजा जाता है। दूसरा फ़ोन एक टैप में इसे कॉपी कर सकता है या लिंक खोल सकता है।';

  @override
  String get directLinkNotAvailable =>
      'इस फ़ोन पर डायरेक्ट लिंक उपलब्ध नहीं है';

  @override
  String get pickAtLeastOneFile => 'कम से कम एक फ़ाइल चुनें';

  @override
  String get nobodyJoinedYet => 'अभी तक कोई नहीं जुड़ा';

  @override
  String couldNotJoinGroup(String error) {
    return 'ग्रुप में नहीं जुड़ सके: $error';
  }

  @override
  String get groupShare => 'ग्रुप शेयर';

  @override
  String get leaveGroup => 'ग्रुप छोड़ें';

  @override
  String get back => 'वापस';

  @override
  String get joiningTheGroup => 'ग्रुप में जुड़ रहे हैं…';

  @override
  String get connectingSecurely => 'सुरक्षित रूप से कनेक्ट हो रहा है।';

  @override
  String youAreInGroup(String name) {
    return 'आप $name के ग्रुप में हैं';
  }

  @override
  String keepQuickieOpenGroup(String name) {
    return 'Quickie खुला रखें। जब $name ‘भेजें’ दबाएंगे, फ़ाइलें आ जाएंगी।';
  }

  @override
  String get receiving => 'मिल रहा है…';

  @override
  String get couldNotJoin => 'नहीं जुड़ सके';

  @override
  String get somethingWentWrong => 'कुछ गड़बड़ हो गई।';

  @override
  String get groupWasClosed => 'ग्रुप बंद कर दिया गया';

  @override
  String hostStoppedGroup(String name) {
    return '$name ने भेजने से पहले ग्रुप बंद कर दिया।';
  }

  @override
  String get theHost => 'होस्ट';

  @override
  String get upTo8People => '8 लोगों तक';

  @override
  String get joining => 'जुड़ रहे हैं…';

  @override
  String get invite => 'बुलाएं';

  @override
  String get failed => 'विफल';

  @override
  String get declined => 'मना किया';

  @override
  String get cancelled => 'रद्द';

  @override
  String get sending => 'भेजा जा रहा है…';

  @override
  String get chooseFiles => 'फ़ाइलें चुनें';

  @override
  String get waitingForPeopleToJoin => 'लोगों के जुड़ने का इंतज़ार';

  @override
  String get inviteToYourGroup => 'अपने ग्रुप में बुलाएं';

  @override
  String get inviteToGroupExplain =>
      'उनके फ़ोन पर: Quickie खोलें, ‘पाएं’ दबाएं, फिर \"ग्रुप में जुड़ रहे हैं? उसका कोड स्कैन करें\"। एक ही Wi-Fi पर वे कोड टाइप भी कर सकते हैं।';

  @override
  String get differentWifiStartDirectLink =>
      'अलग Wi-Fi? डायरेक्ट लिंक शुरू करें';

  @override
  String get friendsTapReceiveAndScan =>
      'दोस्त ‘पाएं’ दबाकर स्कैन करें, या कोड डालें';

  @override
  String directLinkName(String name) {
    return 'डायरेक्ट लिंक: $name';
  }

  @override
  String joinedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'जुड़े ($countString)';
  }

  @override
  String get everyoneGetsFilesAtOnce =>
      'सभी को एक साथ फ़ाइलें मिलती हैं। किसी को लाइन में इंतज़ार नहीं करना पड़ता।';

  @override
  String get sendingToEveryone => 'सभी को भेजा जा रहा है';

  @override
  String sendToNPeople(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString लोगों को भेजें',
      one: '1 व्यक्ति को भेजें',
    );
    return '$_temp0';
  }

  @override
  String get history => 'इतिहास';

  @override
  String get clearAll => 'सब मिटाएं';

  @override
  String get all => 'सभी';

  @override
  String get sent => 'भेजा';

  @override
  String get received => 'मिला';

  @override
  String get nothingHereYet => 'यहां अभी कुछ नहीं';

  @override
  String get clearHistoryQ => 'इतिहास मिटाएं?';

  @override
  String get clearHistoryExplain =>
      'इससे सिर्फ़ इस फ़ोन की सूची हटती है। आपकी फ़ाइलें नहीं मिटतीं।';

  @override
  String get keep => 'रखें';

  @override
  String get sendAgain => 'फिर से भेजें';

  @override
  String get earlier => 'पहले';

  @override
  String sentToName(String name) {
    return '$name को भेजा';
  }

  @override
  String receivedFromName(String name) {
    return '$name से मिला';
  }

  @override
  String get historyEmptyExplain =>
      'आपके भेजे और पाए ट्रांसफ़र यहां दिखते हैं, सिर्फ़ इसी फ़ोन पर।';

  @override
  String get filesNoLongerOnPhone => 'ये फ़ाइलें अब इस फ़ोन पर नहीं हैं।';

  @override
  String nFailed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString विफल';
  }

  @override
  String get home => 'होम';

  @override
  String get settings => 'सेटिंग';

  @override
  String get receive => 'पाएं';

  @override
  String get friends => 'दोस्त';

  @override
  String get tapToSendInOneStep => 'एक टैप में भेजने के लिए टैप करें';

  @override
  String get recentTransfers => 'हाल के ट्रांसफ़र';

  @override
  String get seeAll => 'सभी देखें';

  @override
  String get scanTheirCode => 'उनका कोड स्कैन करें';

  @override
  String get showMyCode => 'मेरा कोड दिखाएं';

  @override
  String get phoneClone => 'फ़ोन क्लोन';

  @override
  String get shareToPc => 'PC पर शेयर';

  @override
  String get toIphone => 'iPhone पर';

  @override
  String get add => 'जोड़ें';

  @override
  String deviceReadyToShare(String device) {
    return '$device · शेयर के लिए तैयार';
  }

  @override
  String get yourTransfersShowHere => 'आपके ट्रांसफ़र यहां दिखेंगे।';

  @override
  String get addAFriend => 'दोस्त जोड़ें';

  @override
  String get addFriendExplain =>
      'एक बार भेजें या पाएं, फिर \"दोस्त के रूप में सेव करें\" चालू रखें। अगली बार आप एक टैप में भेज सकेंगे, और वे ‘पाएं’ खोले बिना आपको ढूंढ लेंगे।';

  @override
  String get friendsYouSaveAppearHere =>
      'सेव किए दोस्त यहां दिखते हैं, एक टैप में भेजें।';

  @override
  String get getStarted => 'शुरू करें';

  @override
  String get freeForeverNoSignup => 'हमेशा मुफ़्त · साइन-अप की ज़रूरत नहीं';

  @override
  String get shareFilesInAFlash => 'पल भर में फ़ाइलें शेयर करें';

  @override
  String get welcomeTagline =>
      'आस-पास के फ़ोन पर फ़ोटो, वीडियो और बड़ी फ़ाइलें भेजें। इंटरनेट या मोबाइल डेटा की ज़रूरत नहीं।';

  @override
  String get superFast => 'बहुत तेज़';

  @override
  String get noInternet => 'इंटरनेट नहीं चाहिए';

  @override
  String get noAds => 'कोई विज्ञापन नहीं';

  @override
  String get editYourProfile => 'अपनी प्रोफ़ाइल बदलें';

  @override
  String get setUpYourProfile => 'अपनी प्रोफ़ाइल सेट करें';

  @override
  String get friendsSeeThis => 'जब आप शेयर करते हैं तो दोस्त यह देखते हैं।';

  @override
  String get pickAColour => 'एक रंग चुनें';

  @override
  String get yourName => 'आपका नाम';

  @override
  String get save => 'सेव करें';

  @override
  String get continueLabel => 'जारी रखें';

  @override
  String get shownAs => 'ऐसे दिखेगा: ';

  @override
  String get nearbyDevices => 'आस-पास के डिवाइस';

  @override
  String get nearbyDevicesExplain =>
      'आपके आस-पास के फ़ोन ढूंढने और कनेक्ट करने के लिए';

  @override
  String get photosAndFiles => 'फ़ोटो और फ़ाइलें';

  @override
  String get photosAndFilesExplain => 'ताकि आप चुन सकें कि क्या भेजना है';

  @override
  String get allowAndContinue => 'अनुमति दें और जारी रखें';

  @override
  String get maybeLater => 'बाद में';

  @override
  String get allowAccessToShare => 'शेयर करने की अनुमति दें';

  @override
  String get permissionsExplain =>
      'आस-पास के फ़ोन ढूंढने और आपकी फ़ाइलें भेजने के लिए Quickie को दो अनुमतियां चाहिए।';

  @override
  String get privacyPromise =>
      'Quickie कभी आपकी लोकेशन ट्रैक नहीं करता और न ही आपका डेटा इकट्ठा करता है। फ़ाइलें सिर्फ़ आपके चुने फ़ोन पर जाती हैं।';

  @override
  String stepOf(int step, int total) {
    final intl.NumberFormat stepNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String stepString = stepNumberFormat.format(step);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$totalString में से $stepString';
  }

  @override
  String get oldPhone => 'पुराना फ़ोन';

  @override
  String get connected => 'कनेक्टेड';

  @override
  String get chooseNewPhone => 'नया फ़ोन चुनें';

  @override
  String get newPhone => 'नया फ़ोन';

  @override
  String get tapToPick => 'चुनने के लिए टैप करें';

  @override
  String get chooseWhatToCopy => 'चुनें क्या कॉपी करना है';

  @override
  String get tapToAllowAccess => 'अनुमति देने के लिए टैप करें';

  @override
  String get messages => 'मैसेज';

  @override
  String get comingSoon => 'जल्द आ रहा है';

  @override
  String get tapToPickFiles => 'फ़ाइलें चुनने के लिए टैप करें';

  @override
  String get choosePhone => 'फ़ोन चुनें';

  @override
  String get startClone => 'क्लोन शुरू करें';

  @override
  String get sameWifiFastest => 'एक ही Wi-Fi, सबसे तेज़';

  @override
  String get directLink => 'डायरेक्ट लिंक';

  @override
  String nItems(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString आइटम',
      one: '1 आइटम',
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
      other: '$countString ऐप · Play Store से',
      one: '1 ऐप · Play Store से',
    );
    return '$_temp0';
  }

  @override
  String get appsReinstalledFromPlay =>
      'ऐप Play Store से नए सिरे से इंस्टॉल होते हैं।';

  @override
  String get gettingFilesReady => 'फ़ाइलें तैयार की जा रही हैं…';

  @override
  String sizeToCopy(String size) {
    return '$size कॉपी होगा';
  }

  @override
  String aboutMinutesNothingUploaded(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'लगभग $minutesString मिनट · कुछ भी अपलोड नहीं होता';
  }

  @override
  String get connectYourNewPhone => 'अपना नया फ़ोन कनेक्ट करें';

  @override
  String get connectNewPhoneExplain =>
      'नए फ़ोन पर Quickie इंस्टॉल करें, खोलें और ‘पाएं’ दबाएं।';

  @override
  String get scanNewPhonesCode => 'नए फ़ोन का कोड स्कैन करें';

  @override
  String get reinstallYourApps => 'अपने ऐप फिर से इंस्टॉल करें';

  @override
  String get installed => 'इंस्टॉल है';

  @override
  String get get => 'इंस्टॉल करें';

  @override
  String couldNotReadAppList(String error) {
    return 'ऐप सूची नहीं पढ़ सके: $error';
  }

  @override
  String get everyAppAlreadyHere => 'पुराने फ़ोन का हर ऐप यहां पहले से है।';

  @override
  String appsMissingExplain(int count, int total) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$totalString में से $countString ऐप अभी इस फ़ोन पर नहीं हैं। हर ऐप Play Store में खुलता है, ताकि आपको नया और सुरक्षित संस्करण मिले।';
  }

  @override
  String get chooseNewPhoneFirst => 'पहले नया फ़ोन चुनें';

  @override
  String get nothingToCopy => 'कॉपी करने के लिए कुछ नहीं';

  @override
  String get mobileDataSaved => 'मोबाइल डेटा बचा';

  @override
  String get filesShared => 'शेयर की गई फ़ाइलें';

  @override
  String get saveLocation => 'सेव करने की जगह';

  @override
  String get quickieFolder => 'Quickie फ़ोल्डर';

  @override
  String get ok => 'ठीक है';

  @override
  String get darkMode => 'डार्क मोड';

  @override
  String get privacyAndSecurity => 'निजता और सुरक्षा';

  @override
  String get privacyPolicy => 'निजता नीति';

  @override
  String get aboutQuickie => 'Quickie के बारे में';

  @override
  String get edit => 'बदलें';

  @override
  String saveLocationExplain(String path) {
    return 'मिली फ़ाइलें यहां सेव होती हैं:\n\n$path\n\nफ़ोटो, वीडियो, संगीत और अन्य फ़ाइलों का अपना-अपना फ़ोल्डर होता है, और मिले फ़ोल्डरों की बनावट बनी रहती है।';
  }

  @override
  String openInBrowser(String url) {
    return '$url को ब्राउज़र में खोलें';
  }

  @override
  String get ourCommitments => 'हमारे वादे';

  @override
  String get commitNoAds => 'ट्रांसफ़र स्क्रीन पर कभी कोई विज्ञापन नहीं होगा।';

  @override
  String get commitNoAccount =>
      'फ़ाइल भेजने के लिए हम कभी अकाउंट नहीं मांगेंगे।';

  @override
  String get commitNoTracking =>
      'हम कभी आपकी लोकेशन ट्रैक नहीं करेंगे। Android 12 और पुराने वर्ज़न इसे सिर्फ़ डायरेक्ट लिंक खोलने के लिए मांगते हैं, और Quickie इसे कभी नहीं पढ़ता।';

  @override
  String get commitNoUpload =>
      'हम कभी आपकी फ़ाइलें ऐसे सर्वर पर अपलोड नहीं करेंगे जिसे आपने नहीं चुना।';

  @override
  String get commitNoSelling =>
      'हम कभी आपका डेटा न बेचेंगे, न दलाली करेंगे, न शेयर करेंगे, और बेचने के लिए कोई डेटा है भी नहीं।';

  @override
  String get commitChangelog =>
      'इनमें से कुछ भी बदला तो लागू होने से पहले चेंजलॉग में बताया जाएगा।';

  @override
  String get privacyP2pTitle => 'फ़ाइलें फ़ोन से फ़ोन जाती हैं';

  @override
  String get privacyP2pBody =>
      'कोई अपलोड, रिले या कैश नहीं। फ़ाइलें कभी किसी सर्वर तक नहीं पहुंचतीं।';

  @override
  String get privacyE2eTitle => 'एंड-टू-एंड एन्क्रिप्टेड';

  @override
  String get privacyE2eBody =>
      'हर ट्रांसफ़र नई X25519 कुंजियां और ChaCha20-Poly1305 इस्तेमाल करता है। दोनों स्क्रीन पर एक ही 4 अंकों का कोड दिखता है ताकि आप जांच सकें कि बीच में कोई नहीं है।';

  @override
  String get privacyCheckedTitle => 'पहुंचने पर जांच';

  @override
  String get privacyCheckedBody =>
      'हर फ़ाइल SHA-256 से जांची जाती है। जो फ़ाइल मेल नहीं खाती वह फिर से लाई जाती है, कभी टूटी हुई नहीं दी जाती।';

  @override
  String get privacyNoAccountTitle => 'न अकाउंट, न ट्रैकिंग';

  @override
  String get privacyNoAccountBody =>
      'न ईमेल, न फ़ोन नंबर, न आपकी फ़ाइलों पर कोई एनालिटिक्स। आपके डिवाइस की पहचान इसी फ़ोन पर बनी एक कुंजी है।';

  @override
  String get privacyHistoryTitle => 'आपका इतिहास यहीं रहता है';

  @override
  String get privacyHistoryBody =>
      'ट्रांसफ़र इतिहास और दोस्त सिर्फ़ इसी फ़ोन पर रहते हैं। कभी भी मिटा दें।';

  @override
  String get versionLine =>
      'वर्ज़न 1.0 · कोई विज्ञापन नहीं। कोई अकाउंट नहीं। इंटरनेट नहीं चाहिए।';

  @override
  String get transferEngineNote =>
      'ट्रांसफ़र इंजन (प्रोटोकॉल, एन्क्रिप्शन, रिज़्यूम) इस ऐप के सोर्स रिपॉज़िटरी में एक अलग ओपन-सोर्स मॉड्यूल है।';

  @override
  String get noFriendsYet =>
      'अभी कोई दोस्त नहीं। ट्रांसफ़र के बाद \"दोस्त के रूप में सेव करें\" चालू रखें, वे यहां दिखेंगे।';

  @override
  String get friendsExplain =>
      'दोस्त इस फ़ोन को देख सकते हैं, भले आपने ‘पाएं’ न खोला हो। उनकी फ़ाइलें फिर भी पहले पूछती हैं, जब तक आप ‘हमेशा स्वीकार करें’ न चुनें।';

  @override
  String get phone => 'फ़ोन';

  @override
  String get alwaysAccept => 'हमेशा स्वीकार करें';

  @override
  String get remove => 'हटाएं';

  @override
  String get transfer => 'ट्रांसफ़र';

  @override
  String get sendingTitle => 'भेजा जा रहा है';

  @override
  String get receivingTitle => 'मिल रहा है';

  @override
  String get pause => 'रोकें';

  @override
  String get resume => 'जारी रखें';

  @override
  String get tryAgain => 'फिर कोशिश करें';

  @override
  String get retryNow => 'अभी फिर कोशिश करें';

  @override
  String get addMore => 'और जोड़ें';

  @override
  String get close => 'बंद करें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get cancelTransferQ => 'ट्रांसफ़र रद्द करें?';

  @override
  String get keepGoing => 'जारी रखें';

  @override
  String get cancelTransfer => 'ट्रांसफ़र रद्द करें';

  @override
  String get you => 'आप';

  @override
  String get reconnecting => 'फिर से कनेक्ट हो रहा है';

  @override
  String get waiting => 'इंतज़ार';

  @override
  String get connecting => 'कनेक्ट हो रहा है';

  @override
  String get connectingEllipsis => 'कनेक्ट हो रहा है…';

  @override
  String get reconnectingEllipsis => 'फिर से कनेक्ट हो रहा है…';

  @override
  String get stopped => 'रुक गया';

  @override
  String get connectionLostSafe =>
      'कनेक्शन टूट गया। आपकी फ़ाइलें सुरक्षित हैं।';

  @override
  String get notSent => 'नहीं भेजा गया';

  @override
  String get transferWasCancelled => 'ट्रांसफ़र रद्द कर दिया गया।';

  @override
  String get checking => 'जांच रहे हैं';

  @override
  String filesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'फ़ाइलें ($countString)';
  }

  @override
  String nDone(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString पूरी';
  }

  @override
  String nReceived(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString मिलीं';
  }

  @override
  String notVisibleSendFromHome(String name) {
    return '$name अभी दिख नहीं रहे। होम से फिर भेजें।';
  }

  @override
  String cancelSendExplain(String name) {
    return 'जो फ़ाइलें $name को मिल चुकी हैं वे उनके फ़ोन पर रहेंगी।';
  }

  @override
  String get cancelReceiveExplain =>
      'मिल चुकी फ़ाइलें आपके Quickie फ़ोल्डर में रहेंगी।';

  @override
  String pausedBy(String name) {
    return '$name ने रोका';
  }

  @override
  String get paused => 'रुका हुआ';

  @override
  String waitingForAccept(String name) {
    return '$name के स्वीकार करने का इंतज़ार';
  }

  @override
  String get askThemToTapAccept => 'उन्हें ‘स्वीकार करें’ दबाने को कहें।';

  @override
  String checkTheirCode(String code) {
    return 'जांचें कि उनके फ़ोन पर कोड $code दिख रहा है।';
  }

  @override
  String reconnectingExplain(String size) {
    return 'Quickie फिर से कनेक्ट हो रहा है और $size से आगे जारी रखेगा। फिर से शुरू करने की ज़रूरत नहीं।';
  }

  @override
  String filesArrivedOf(int count, int total) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$totalString में से $countString फ़ाइलें पहुंचीं';
  }

  @override
  String get transferStopped => 'ट्रांसफ़र रुक गया';

  @override
  String peerDeclined(String name) {
    return '$name ने मना कर दिया।';
  }

  @override
  String sizeOf(String transferred, String size) {
    return '$size में से $transferred';
  }

  @override
  String pausedPercent(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'रुका $percentString%';
  }

  @override
  String get size => 'आकार';

  @override
  String get speed => 'स्पीड';

  @override
  String get savedInDownloadQuickie =>
      'Download/Quickie में सेव। खोलने के लिए फ़ाइल पर टैप करें।';

  @override
  String get nextTimeConnectInstantly => 'अगली बार तुरंत कनेक्ट होंगे।';

  @override
  String get sendMoreFiles => 'और फ़ाइलें भेजें';

  @override
  String get backToHome => 'होम पर वापस';

  @override
  String get importContacts => 'संपर्क इंपोर्ट करें';

  @override
  String get reinstallApps => 'ऐप फिर से इंस्टॉल करें';

  @override
  String get messageSent => 'संदेश भेज दिया!';

  @override
  String get messageReceived => 'संदेश मिला!';

  @override
  String get transferComplete => 'ट्रांसफ़र पूरा!';

  @override
  String toName(String name) {
    return '$name को';
  }

  @override
  String fromName(String name) {
    return '$name से';
  }

  @override
  String filesSentToIn(int count, String name, String time) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$time में $name को $countString फ़ाइलें भेजीं',
      one: '$time में $name को 1 फ़ाइल भेजी',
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
      other: '$time में $name से $countString फ़ाइलें मिलीं',
      one: '$time में $name से 1 फ़ाइल मिली',
    );
    return '$_temp0';
  }

  @override
  String savedAsFriend(String name) {
    return '$name दोस्त के रूप में सेव है';
  }

  @override
  String saveAsFriend(String name) {
    return '$name को दोस्त के रूप में सेव करें';
  }

  @override
  String get sendTo => 'भेजें';

  @override
  String get groupShareLower => 'ग्रुप शेयर';

  @override
  String get scanQr => 'QR स्कैन करें';

  @override
  String get messageWord => 'संदेश';

  @override
  String get searchingNearbyPhones => 'आस-पास के फ़ोन खोजे जा रहे हैं…';

  @override
  String get tapAPhoneToSend => 'भेजने के लिए किसी फ़ोन पर टैप करें';

  @override
  String nearbyPhonesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'आस-पास के फ़ोन ($countString)';
  }

  @override
  String get askFriendOpenReceive =>
      'अपने दोस्त से Quickie खोलकर ‘पाएं’ दबाने को कहें। एक ही Wi-Fi वाले फ़ोन एक-दो सेकंड में दिखते हैं; बाकी Bluetooth से दिखते हैं।';

  @override
  String get cantFindFriend => 'दोस्त नहीं मिल रहा? ';

  @override
  String get getHelp => 'मदद लें';

  @override
  String get friendBadge => 'दोस्त';

  @override
  String get orLetThemScan => 'या उन्हें अपना कोड स्कैन करने दें';

  @override
  String get worksWithoutSameWifi => 'एक ही Wi-Fi के बिना भी काम करता है';

  @override
  String get joiningGroupScan => 'ग्रुप में जुड़ रहे हैं? उसका कोड स्कैन करें';

  @override
  String get receiveFromIphoneOrPc => 'iPhone या PC से पाएं';

  @override
  String get waitingForSender => 'भेजने वाले का इंतज़ार…';

  @override
  String askFriendTapSendAndPick(String name) {
    return 'अपने दोस्त से ‘भेजें’ दबाकर $name चुनने को कहें';
  }

  @override
  String get notVisibleTapReceiveAgain =>
      'दिख नहीं रहा। वापस जाकर फिर से ‘पाएं’ दबाएं।';

  @override
  String visibleFor(String time) {
    return 'आस-पास के फ़ोन को $time तक दिखेगा';
  }

  @override
  String couldNotStartReceiving(String error) {
    return 'पाना शुरू नहीं हो सका: $error';
  }

  @override
  String get scanAQuickieCode => 'Quickie कोड स्कैन करें';

  @override
  String get orTypeTheirCode => 'या उनका कोड टाइप करें';

  @override
  String get connect => 'कनेक्ट करें';

  @override
  String get thatIsGroupCode =>
      'यह ग्रुप कोड है। नए फ़ोन का ‘पाएं’ कोड स्कैन करें।';

  @override
  String get cameraOffTypeCode =>
      'कैमरा की अनुमति बंद है। आप नीचे कोड टाइप कर सकते हैं।';

  @override
  String get typeCodeExplain =>
      'उनके QR कोड के नीचे के 6 अक्षर और अंक। एक ही Wi-Fi पर होने पर काम करता है।';

  @override
  String get decline => 'मना करें';

  @override
  String get accept => 'स्वीकार करें';

  @override
  String wantsToSendYou(String name) {
    return '$name आपको भेजना चाहते हैं';
  }

  @override
  String checkPhoneShowsSameCode(String name) {
    return 'जांचें कि $name के फ़ोन पर यही कोड दिख रहा है';
  }

  @override
  String alwaysAcceptFrom(String name) {
    return '$name की फ़ाइलें हमेशा स्वीकार करें';
  }

  @override
  String notEnoughSpace(String size) {
    return 'पर्याप्त जगह नहीं: $size खाली।';
  }

  @override
  String get savesToQuickieFolder => 'Quickie फ़ोल्डर में सेव होगा';

  @override
  String savesToQuickieFolderFree(String size) {
    return 'Quickie फ़ोल्डर में सेव होगा · $size खाली';
  }

  @override
  String peerCancelledTransfer(String name) {
    return '$name ने ट्रांसफ़र रद्द कर दिया';
  }

  @override
  String get messageTitle => 'संदेश';

  @override
  String get messageCopied => 'संदेश कॉपी हुआ';

  @override
  String get copy => 'कॉपी';

  @override
  String get noAppForLink => 'यह लिंक खोलने के लिए कोई ऐप नहीं है';

  @override
  String get openLink => 'लिंक खोलें';

  @override
  String get computerWord => 'कंप्यूटर';

  @override
  String get needsNearbyForDirectLink =>
      'डायरेक्ट लिंक शुरू करने के लिए Quickie को आस-पास के डिवाइस की अनुमति चाहिए।';

  @override
  String get sendToIphone => 'iPhone पर भेजें';

  @override
  String get sendFilesToAnyIphone => 'किसी भी iPhone पर फ़ाइलें भेजें';

  @override
  String get sendFilesToAnyComputer => 'किसी भी कंप्यूटर पर फ़ाइलें भेजें';

  @override
  String get noAppToInstallIphone =>
      'कोई ऐप इंस्टॉल नहीं करना। किसी भी iPhone या iPad के Safari में काम करता है।';

  @override
  String get noAppToInstallPc =>
      'कोई ऐप इंस्टॉल नहीं करना। Windows, Mac या iPhone के किसी भी ब्राउज़र में काम करता है।';

  @override
  String couldNotStart(String error) {
    return 'शुरू नहीं हो सका: $error';
  }

  @override
  String get browserConnected =>
      'कनेक्टेड · ब्राउज़र अब फ़ाइलें भेज और सेव कर सकता है';

  @override
  String waitingForDeviceToConnect(String device) {
    return '$device के कनेक्ट होने का इंतज़ार…';
  }

  @override
  String sharingFiles(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString फ़ाइलें शेयर हो रही हैं',
      one: '1 फ़ाइल शेयर हो रही है',
    );
    return '$_temp0';
  }

  @override
  String nSaved(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString सेव हुईं';
  }

  @override
  String get receivedFromBrowser => 'ब्राउज़र से मिली';

  @override
  String get changeFilesToShare => 'शेयर की फ़ाइलें बदलें';

  @override
  String get chooseFilesToShare => 'शेयर के लिए फ़ाइलें चुनें';

  @override
  String connectDeviceToWifi(String device) {
    return '$device को अपने Wi-Fi से कनेक्ट करें';
  }

  @override
  String get noSharedWifiJoin => 'एक ही Wi-Fi नहीं? जुड़ें: ';

  @override
  String get passwordInline => ', पासवर्ड ';

  @override
  String scanWithCameraToJoin(String device) {
    return 'जुड़ने के लिए $device के कैमरे से स्कैन करें';
  }

  @override
  String get noSharedWifiStartDirectLink =>
      'एक ही Wi-Fi नहीं? डायरेक्ट लिंक शुरू करें';

  @override
  String get connectToWifiFirst => 'पहले Wi-Fi से कनेक्ट करें';

  @override
  String get addressCopied => 'पता कॉपी हुआ';

  @override
  String ifThatDoesNotOpen(String addresses) {
    return 'अगर वह न खुले, तो आज़माएं $addresses';
  }

  @override
  String orScanWithCameraToOpen(String device) {
    return 'या इसे खोलने के लिए $device के कैमरे से स्कैन करें';
  }

  @override
  String get dragAndDropFiles => 'शेयर करने के लिए फ़ाइलें खींचकर छोड़ें';

  @override
  String get openThisAddress => 'यह पता ब्राउज़र में खोलें';

  @override
  String get computerName => 'कंप्यूटर';

  @override
  String get transferringFiles => 'फ़ाइलें ट्रांसफ़र हो रही हैं';

  @override
  String couldNotJoinDirectLink(String name, String ssid) {
    return '$name के डायरेक्ट लिंक से नहीं जुड़ सके। Wi-Fi सेटिंग में $ssid से जुड़कर देखें।';
  }

  @override
  String get noPhoneWithCode =>
      'उस कोड वाला कोई फ़ोन आस-पास नहीं। कोड इस्तेमाल करने के लिए दोनों फ़ोन एक ही Wi-Fi पर होने चाहिए; नहीं तो QR कोड स्कैन करें।';

  @override
  String get pickFileOrMessage => 'कम से कम एक फ़ाइल चुनें या संदेश लिखें';

  @override
  String get notAQuickieCode => 'यह Quickie कोड नहीं है';

  @override
  String get codesHaveSix => 'कोड में 6 अक्षर और अंक होते हैं';

  @override
  String filesAndAMessage(String files) {
    return '$files और एक संदेश';
  }

  @override
  String get quickTools => 'क्विक टूल';

  @override
  String notNearbyAskReceive(String name) {
    return '$name आस-पास नहीं हैं। उनसे Quickie खोलकर ‘पाएं’ दबाने को कहें।';
  }

  @override
  String joinTheirHotspot(String name) {
    return '$name का हॉटस्पॉट चालू है। अपनी Wi-Fi सेटिंग में उससे जुड़ें, फिर दोबारा भेजें।';
  }

  @override
  String get phoneHotspotOnReceive =>
      'आपका हॉटस्पॉट चालू है। आपका दोस्त अपनी Wi-Fi सेटिंग में इससे जुड़ जाए, फिर आप उसकी ‘भेजें’ स्क्रीन पर दिखेंगे।';

  @override
  String get phoneHotspotOnGroup =>
      'आपका हॉटस्पॉट पहले से चालू है। सबसे अपनी Wi-Fi सेटिंग में इससे जुड़ने को कहें; फिर वे कोड स्कैन या टाइप कर सकते हैं।';

  @override
  String get phoneHotspotOnWeb =>
      'आपका हॉटस्पॉट पहले से चालू है। कंप्यूटर को इससे कनेक्ट करें, फिर नीचे दिया पता खोलें।';

  @override
  String get errClosed => 'दूसरे फ़ोन ने कनेक्शन बंद कर दिया';

  @override
  String get errWrongPhone => 'यह वह फ़ोन नहीं है जिसे आपने चुना';

  @override
  String get errNoCode => 'यह कोड अब सक्रिय नहीं है। मौजूदा कोड मांगें।';

  @override
  String get errNotQuickie => 'यह Quickie फ़ोन नहीं है';

  @override
  String get errOldVersion => 'दूसरे फ़ोन को Quickie अपडेट करना होगा';

  @override
  String get errGroupUnreachable => 'ग्रुप तक नहीं पहुंच सके';

  @override
  String get errSenderCancelled => 'भेजने वाले ने रद्द कर दिया';

  @override
  String get errConnectionLost => 'कनेक्शन टूट गया';

  @override
  String get errYouCancelled => 'आपने रद्द किया';

  @override
  String get errNoAddress => 'इस नेटवर्क पर दूसरा फ़ोन नहीं मिला';

  @override
  String get errOtherCancelled => 'दूसरे फ़ोन ने रद्द कर दिया';

  @override
  String get errNotVisible =>
      'दूसरा फ़ोन दिख नहीं रहा। उनसे ‘पाएं’ दबाने को कहें।';

  @override
  String get errNoSpace => 'दूसरे फ़ोन में पर्याप्त जगह नहीं है';

  @override
  String get errDeclined => 'दूसरे फ़ोन ने मना कर दिया';

  @override
  String get errNotReceiving => 'दूसरा फ़ोन अभी नहीं ले रहा';

  @override
  String get errUnreachable => 'दूसरे फ़ोन तक नहीं पहुंच सके';

  @override
  String get errTimeout => 'दूसरे फ़ोन ने समय पर जवाब नहीं दिया';

  @override
  String errNotVerified(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString फ़ाइलें जांची नहीं जा सकीं',
      one: '1 फ़ाइल जांची नहीं जा सकी',
    );
    return '$_temp0';
  }

  @override
  String errConnectionProblem(String detail) {
    return 'कनेक्शन में समस्या: $detail';
  }

  @override
  String errCouldNotRead(String what) {
    return '$what नहीं पढ़ सके';
  }

  @override
  String errSomethingWrong(String detail) {
    return 'कुछ गड़बड़ हो गई: $detail';
  }

  @override
  String joinHotspotExplain(String device) {
    return '$device पर इस फ़ोन के Wi-Fi से जुड़ें: कैमरे से कोड स्कैन करें, या Wi-Fi सेटिंग में नीचे दिया नाम और पासवर्ड डालें।';
  }

  @override
  String get wifiNameLabel => 'Wi-Fi नाम';

  @override
  String get wifiPasswordLabel => 'पासवर्ड';

  @override
  String copiedValue(String label) {
    return '$label कॉपी हुआ';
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
  String get hotspotOpening => 'हॉटस्पॉट चालू हो रहा है…';

  @override
  String get hotspotOn => 'हॉटस्पॉट चालू';

  @override
  String get hotspotOff => 'हॉटस्पॉट बंद है';

  @override
  String get hotspotNeedsLocation =>
      'हॉटस्पॉट चालू करने के लिए Android में लोकेशन चालू होनी चाहिए।';

  @override
  String get hotspotNeedsPermission =>
      'हॉटस्पॉट चालू करने के लिए Quickie को अनुमति दें।';

  @override
  String get hotspotOtherOn =>
      'कोई दूसरा हॉटस्पॉट चालू है। उसे बंद करके फिर से कोशिश करें।';

  @override
  String get hotspotBlocked => 'इस फ़ोन पर हॉटस्पॉट बंद किए गए हैं।';

  @override
  String get hotspotNoChannel =>
      'अभी कोई खाली Wi-Fi चैनल नहीं है। फिर से कोशिश करें।';

  @override
  String get hotspotUnsupported =>
      'यह फ़ोन हॉटस्पॉट नहीं खोल सकता। इसके बजाय एक ही Wi-Fi इस्तेमाल करें।';

  @override
  String get hotspotFailed => 'हॉटस्पॉट चालू नहीं हुआ। फिर से कोशिश करें।';

  @override
  String get show => 'दिखाएं';

  @override
  String get turnOnToConnect => 'कनेक्ट करने के लिए इन्हें चालू करें';

  @override
  String get turnOnReceiveExplain =>
      'ताकि दूसरा फ़ोन आपको ढूंढ सके और आपके हॉटस्पॉट से जुड़ सके।';

  @override
  String get turnOnSendExplain =>
      'ताकि Quickie आस-पास के फ़ोन ढूंढकर उनसे जुड़ सके।';

  @override
  String get locationAccess => 'लोकेशन की अनुमति';

  @override
  String get locationForHotspotExplain =>
      'हॉटस्पॉट खोलने के लिए Android को इसकी ज़रूरत है। Quickie कभी नहीं देखता कि आप कहां हैं।';

  @override
  String get locationForScanExplain =>
      'Bluetooth से फ़ोन ढूंढने के लिए Android को इसकी ज़रूरत है। Quickie कभी नहीं देखता कि आप कहां हैं।';

  @override
  String get locationSwitchExplain =>
      'लोकेशन चालू करें। बाद में आप इसे फिर से बंद कर सकते हैं।';

  @override
  String get wifiToJoinExplain =>
      'दूसरे फ़ोन के हॉटस्पॉट से जुड़ने के लिए ज़रूरी';

  @override
  String get turnOnAll => 'सभी चालू करें';

  @override
  String get skip => 'छोड़ें';

  @override
  String get permissionsExplainMany =>
      'आस-पास के फ़ोन ढूंढने और आपकी फ़ाइलें भेजने के लिए Quickie को ये अनुमतियां चाहिए।';

  @override
  String get hotspotStopped => 'हॉटस्पॉट बंद हो गया। फिर से कोशिश करें।';

  @override
  String get receivedAppsHint =>
      'इंस्टॉल पर टैप करें। कुछ भी इंस्टॉल होने से पहले Android आपसे पुष्टि करेगा।';

  @override
  String joiningHotspotTitle(String name) {
    return '$name के हॉटस्पॉट से जुड़ रहे हैं';
  }

  @override
  String get joiningHotspotBody =>
      'अगर Android कनेक्ट करने के लिए पूछे, तो कनेक्ट बटन पर टैप करें।';

  @override
  String get hotspotWifiOn =>
      'Wi-Fi चालू रहने पर इस फ़ोन में हॉटस्पॉट नहीं चल सकता। फ़ाइलें पाने के लिए Wi-Fi बंद करें।';

  @override
  String get turnOffWifi => 'Wi-Fi बंद करें';

  @override
  String get install => 'इंस्टॉल करें';

  @override
  String appInstalled(String name) {
    return '$name इंस्टॉल हो गया';
  }

  @override
  String get allowInstallApps =>
      'Quickie के लिए \"इस स्रोत से अनुमति दें\" चालू करें, फिर दोबारा इंस्टॉल पर टैप करें।';

  @override
  String couldNotInstallApp(String name, String reason) {
    return '$name इंस्टॉल नहीं हो सका: $reason';
  }

  @override
  String moreAppsInHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हिस्ट्री में $count और ऐप',
      one: 'हिस्ट्री में 1 और ऐप',
    );
    return '$_temp0';
  }

  @override
  String get phoneStorage => 'फ़ोन स्टोरेज';

  @override
  String get phoneStorageHint => 'हर फ़ोल्डर देखें';

  @override
  String get internalStorage => 'इंटरनल स्टोरेज';

  @override
  String get folderEmpty => 'यह फ़ोल्डर खाली है';

  @override
  String addSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आइटम जोड़ें',
      one: '1 आइटम जोड़ें',
    );
    return '$_temp0';
  }

  @override
  String get allowAllFilesTitle => 'सभी फ़ाइलों का एक्सेस दें';

  @override
  String get allowAllFilesExplain =>
      'फ़ोन के फ़ोल्डर देखने और कोई भी फ़ाइल भेजने के लिए, अगली स्क्रीन पर Quickie के लिए \"सभी फ़ाइलें मैनेज करने का एक्सेस दें\" चालू करें। Quickie सिर्फ़ वही फ़ाइलें पढ़ता है जो आप भेजने के लिए चुनते हैं।';
}
