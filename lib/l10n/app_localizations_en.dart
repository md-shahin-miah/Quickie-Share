// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get calculating => 'Calculating…';

  @override
  String get almostDone => 'Almost done';

  @override
  String aboutSecondsLeft(int seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    return 'About $secondsString sec left';
  }

  @override
  String aboutMinutesLeft(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'About $minutesString min left';
  }

  @override
  String aboutHoursMinutesLeft(int hours, int minutes) {
    final intl.NumberFormat hoursNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String hoursString = hoursNumberFormat.format(hours);
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'About $hoursString h $minutesString min left';
  }

  @override
  String durationSeconds(int seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$secondsString seconds',
      one: '1 second',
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

    return '$minutesString min $secondsString s';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    final intl.NumberFormat hoursNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String hoursString = hoursNumberFormat.format(hours);
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$hoursString h $minutesString min';
  }

  @override
  String get justNow => 'Just now';

  @override
  String minutesAgo(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$minutesString min ago';
  }

  @override
  String get yesterday => 'Yesterday';

  @override
  String get today => 'Today';

  @override
  String nPhotos(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString photos',
      one: '1 photo',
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
      other: '$countString videos',
      one: '1 video',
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
      other: '$countString songs',
      one: '1 song',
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
      other: '$countString files',
      one: '1 file',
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
      other: '$countString other files',
      one: '1 other file',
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
      other: '$countString people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get listSeparator => ', ';

  @override
  String get language => 'Language';

  @override
  String get connectionHelp => 'Connection help';

  @override
  String get letsGetYouConnected => 'Let\'s get you connected';

  @override
  String get wifi => 'Wi-Fi';

  @override
  String get on => 'On';

  @override
  String get turnOn => 'Turn on';

  @override
  String get bluetooth => 'Bluetooth';

  @override
  String get helpsPhonesFindEachOther => 'Helps phones find each other';

  @override
  String get nearbyDevicesAccess => 'Nearby devices access';

  @override
  String get notNeeded => 'Not needed';

  @override
  String get allowed => 'Allowed';

  @override
  String get allow => 'Allow';

  @override
  String get location => 'Location';

  @override
  String get quickTips => 'Quick tips';

  @override
  String get tipFriendTapsReceive =>
      'Your friend should open Quickie and tap Receive.';

  @override
  String get tipKeepClose => 'Keep both phones within about 10 metres.';

  @override
  String get searchAgain => 'Search again';

  @override
  String get fix => 'Fix';

  @override
  String get checkingYourPhone => 'Checking your phone…';

  @override
  String get checkedAllGood => 'We checked your phone. Everything looks right.';

  @override
  String checkedProblems(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'We checked your phone. $countString things need fixing.',
      one: 'We checked your phone. One thing needs fixing.',
    );
    return '$_temp0';
  }

  @override
  String get connectWithQrInstead => 'Connect with a QR code instead';

  @override
  String get tipNotSameWifi =>
      'Not on the same Wi-Fi? Keep Bluetooth on, or scan the code on their Receive screen.';

  @override
  String get kindDocuments => 'Documents';

  @override
  String get kindEbooks => 'eBooks';

  @override
  String get kindArchives => 'Archives';

  @override
  String get kindApks => 'APK files';

  @override
  String get kindApksHint => 'Install files you downloaded';

  @override
  String get kindAll => 'All files';

  @override
  String get kindAllHint => 'Anything in your phone\'s storage';

  @override
  String get closeSearch => 'Close search';

  @override
  String get search => 'Search';

  @override
  String get searchByName => 'Search by name';

  @override
  String get done => 'Done';

  @override
  String get send => 'Send';

  @override
  String get noPhotosOnPhone => 'No photos on this phone';

  @override
  String get noVideosOnPhone => 'No videos on this phone';

  @override
  String get deselectAll => 'Deselect all';

  @override
  String get selectAll => 'Select all';

  @override
  String get noMusicOnPhone => 'No music on this phone';

  @override
  String get song => 'Song';

  @override
  String get wholeFolder => 'Whole folder';

  @override
  String get keepsStructure => 'Keeps its structure, names and dates';

  @override
  String get pickedFiles => 'Picked files';

  @override
  String get noAppsToSend => 'No apps to send';

  @override
  String get allowAccess => 'Allow access';

  @override
  String get noContactsOnPhone => 'No contacts on this phone';

  @override
  String get noName => 'No name';

  @override
  String get adding => 'Adding…';

  @override
  String get aMessage => 'A message';

  @override
  String get nothingToPaste => 'Nothing to paste';

  @override
  String get messageHint =>
      'Type or paste a message, a link or a Wi-Fi password';

  @override
  String get paste => 'Paste';

  @override
  String get clear => 'Clear';

  @override
  String get tabPhotos => 'Photos';

  @override
  String get tabVideos => 'Videos';

  @override
  String get tabApps => 'Apps';

  @override
  String get tabMusic => 'Music';

  @override
  String get tabContacts => 'Contacts';

  @override
  String get tabFiles => 'Files';

  @override
  String get tabText => 'Text';

  @override
  String sendToName(String name) {
    return 'Send to $name';
  }

  @override
  String get selectFiles => 'Select files';

  @override
  String nothingMatches(String query) {
    return 'Nothing matches \"$query\"';
  }

  @override
  String addedFiles(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $countString files',
      one: 'Added 1 file',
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
      other: 'Added $countString files with their folders',
      one: 'Added 1 file with its folder',
    );
    return '$_temp0';
  }

  @override
  String get appsAreSentAsApk =>
      'Apps are sent as install files (APK). Some apps from Play come in several parts; Quickie sends all of them in one folder.';

  @override
  String get allowAccessToContacts => 'Allow access to contacts';

  @override
  String get contactsAccessExplain =>
      'Quickie reads your contacts only to show them here. The ones you tick are sent as one contact file, straight to the other phone.';

  @override
  String get sentAsOneContactFile => 'Sent as one contact file';

  @override
  String nTickedSentAsOneContactFile(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString ticked, sent as one contact file';
  }

  @override
  String get allowAccessToPhotos => 'Allow access to photos';

  @override
  String get photosAccessExplain =>
      'Quickie only reads the photos and videos you pick to send.';

  @override
  String get nothingSelected => 'Nothing selected';

  @override
  String nSelected(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString selected';
  }

  @override
  String sizeAndAMessage(String size) {
    return '$size and a message';
  }

  @override
  String sizeInTotal(String size) {
    return '$size in total';
  }

  @override
  String get messageEncryptedExplain =>
      'Sent end-to-end encrypted, with any files you picked. The other phone can copy it or open a link with one tap.';

  @override
  String get directLinkNotAvailable =>
      'Direct link is not available on this phone';

  @override
  String get pickAtLeastOneFile => 'Pick at least one file';

  @override
  String get nobodyJoinedYet => 'Nobody has joined yet';

  @override
  String couldNotJoinGroup(String error) {
    return 'Could not join the group: $error';
  }

  @override
  String get groupShare => 'Group Share';

  @override
  String get leaveGroup => 'Leave group';

  @override
  String get back => 'Back';

  @override
  String get joiningTheGroup => 'Joining the group…';

  @override
  String get connectingSecurely => 'Connecting securely.';

  @override
  String youAreInGroup(String name) {
    return 'You are in $name\'s group';
  }

  @override
  String keepQuickieOpenGroup(String name) {
    return 'Keep Quickie open. Files will arrive when $name taps Send.';
  }

  @override
  String get receiving => 'Receiving…';

  @override
  String get couldNotJoin => 'Could not join';

  @override
  String get somethingWentWrong => 'Something went wrong.';

  @override
  String get groupWasClosed => 'The group was closed';

  @override
  String hostStoppedGroup(String name) {
    return '$name stopped the group before sending.';
  }

  @override
  String get theHost => 'The host';

  @override
  String get upTo8People => 'Up to 8 people';

  @override
  String get joining => 'Joining…';

  @override
  String get invite => 'Invite';

  @override
  String get failed => 'Failed';

  @override
  String get declined => 'Declined';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get sending => 'Sending…';

  @override
  String get chooseFiles => 'Choose files';

  @override
  String get waitingForPeopleToJoin => 'Waiting for people to join';

  @override
  String get inviteToYourGroup => 'Invite to your group';

  @override
  String get inviteToGroupExplain =>
      'On their phone: open Quickie, tap Receive, then \"Joining a group? Scan its code\". On the same Wi-Fi they can type the code instead.';

  @override
  String get differentWifiStartDirectLink =>
      'Different Wi-Fi? Start a direct link';

  @override
  String get friendsTapReceiveAndScan =>
      'Friends tap Receive and scan, or enter the code';

  @override
  String directLinkName(String name) {
    return 'Direct link: $name';
  }

  @override
  String joinedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Joined ($countString)';
  }

  @override
  String get everyoneGetsFilesAtOnce =>
      'Everyone gets the files at the same time. Nobody waits in line.';

  @override
  String get sendingToEveryone => 'Sending to everyone';

  @override
  String sendToNPeople(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Send to $countString people',
      one: 'Send to 1 person',
    );
    return '$_temp0';
  }

  @override
  String get history => 'History';

  @override
  String get clearAll => 'Clear all';

  @override
  String get all => 'All';

  @override
  String get sent => 'Sent';

  @override
  String get received => 'Received';

  @override
  String get nothingHereYet => 'Nothing here yet';

  @override
  String get clearHistoryQ => 'Clear history?';

  @override
  String get clearHistoryExplain =>
      'This removes the list on this phone. Your files are not deleted.';

  @override
  String get keep => 'Keep';

  @override
  String get sendAgain => 'Send again';

  @override
  String get earlier => 'Earlier';

  @override
  String sentToName(String name) {
    return 'Sent to $name';
  }

  @override
  String receivedFromName(String name) {
    return 'Received from $name';
  }

  @override
  String get historyEmptyExplain =>
      'Transfers you send and receive are listed here, on this phone only.';

  @override
  String get filesNoLongerOnPhone => 'These files are no longer on this phone.';

  @override
  String nFailed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString failed';
  }

  @override
  String get home => 'Home';

  @override
  String get settings => 'Settings';

  @override
  String get receive => 'Receive';

  @override
  String get friends => 'Friends';

  @override
  String get tapToSendInOneStep => 'Tap to send in one step';

  @override
  String get recentTransfers => 'Recent transfers';

  @override
  String get seeAll => 'See all';

  @override
  String get scanTheirCode => 'Scan their code';

  @override
  String get showMyCode => 'Show my code';

  @override
  String get phoneClone => 'Phone Clone';

  @override
  String get shareToPc => 'Share to PC';

  @override
  String get toIphone => 'To iPhone';

  @override
  String get add => 'Add';

  @override
  String deviceReadyToShare(String device) {
    return '$device · Ready to share';
  }

  @override
  String get yourTransfersShowHere => 'Your transfers will show up here.';

  @override
  String get addAFriend => 'Add a friend';

  @override
  String get addFriendExplain =>
      'Send or receive once, then keep \"Save as a friend\" on. Next time you can send in one tap, and they can find you without opening Receive.';

  @override
  String get friendsYouSaveAppearHere =>
      'Friends you save appear here, one tap to send.';

  @override
  String get getStarted => 'Get started';

  @override
  String get freeForeverNoSignup => 'Free forever · No sign-up needed';

  @override
  String get shareFilesInAFlash => 'Share files in a flash';

  @override
  String get welcomeTagline =>
      'Send photos, videos and big files to phones nearby. No internet or mobile data needed.';

  @override
  String get superFast => 'Super fast';

  @override
  String get noInternet => 'No internet';

  @override
  String get noAds => 'No ads';

  @override
  String get editYourProfile => 'Edit your profile';

  @override
  String get setUpYourProfile => 'Set up your profile';

  @override
  String get friendsSeeThis => 'Friends see this when you share with them.';

  @override
  String get pickAColour => 'Pick a colour';

  @override
  String get yourName => 'Your name';

  @override
  String get save => 'Save';

  @override
  String get continueLabel => 'Continue';

  @override
  String get shownAs => 'Shown as ';

  @override
  String get nearbyDevices => 'Nearby devices';

  @override
  String get nearbyDevicesExplain => 'Find and connect to phones around you';

  @override
  String get photosAndFiles => 'Photos and files';

  @override
  String get photosAndFilesExplain => 'So you can pick what to send';

  @override
  String get allowAndContinue => 'Allow and continue';

  @override
  String get maybeLater => 'Maybe later';

  @override
  String get allowAccessToShare => 'Allow access to share';

  @override
  String get permissionsExplain =>
      'Quickie needs two permissions to find phones nearby and send your files.';

  @override
  String get privacyPromise =>
      'Quickie never tracks your location or collects your data. Files go only to the phone you pick.';

  @override
  String stepOf(int step, int total) {
    final intl.NumberFormat stepNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String stepString = stepNumberFormat.format(step);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$stepString of $totalString';
  }

  @override
  String get oldPhone => 'Old phone';

  @override
  String get connected => 'Connected';

  @override
  String get chooseNewPhone => 'Choose new phone';

  @override
  String get newPhone => 'New phone';

  @override
  String get tapToPick => 'Tap to pick';

  @override
  String get chooseWhatToCopy => 'Choose what to copy';

  @override
  String get tapToAllowAccess => 'Tap to allow access';

  @override
  String get messages => 'Messages';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get tapToPickFiles => 'Tap to pick files';

  @override
  String get choosePhone => 'Choose phone';

  @override
  String get startClone => 'Start Clone';

  @override
  String get sameWifiFastest => 'Same Wi-Fi, fastest';

  @override
  String get directLink => 'Direct link';

  @override
  String nItems(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString items',
      one: '1 item',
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
      other: '$countString apps · from Play Store',
      one: '1 app · from Play Store',
    );
    return '$_temp0';
  }

  @override
  String get appsReinstalledFromPlay =>
      'Apps are reinstalled fresh from the Play Store.';

  @override
  String get gettingFilesReady => 'Getting files ready…';

  @override
  String sizeToCopy(String size) {
    return '$size to copy';
  }

  @override
  String aboutMinutesNothingUploaded(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'About $minutesString min · nothing uploaded';
  }

  @override
  String get connectYourNewPhone => 'Connect your new phone';

  @override
  String get connectNewPhoneExplain =>
      'On the new phone, install Quickie, open it and tap Receive.';

  @override
  String get scanNewPhonesCode => 'Scan the new phone\'s code';

  @override
  String get reinstallYourApps => 'Reinstall your apps';

  @override
  String get installed => 'Installed';

  @override
  String get get => 'Get';

  @override
  String couldNotReadAppList(String error) {
    return 'Could not read the app list: $error';
  }

  @override
  String get everyAppAlreadyHere =>
      'Every app from your old phone is already here.';

  @override
  String appsMissingExplain(int count, int total) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$countString of $totalString apps are not on this phone yet. Each one opens in the Play Store, so you get the latest, safe version.';
  }

  @override
  String get chooseNewPhoneFirst => 'Choose the new phone first';

  @override
  String get nothingToCopy => 'Nothing to copy';

  @override
  String get mobileDataSaved => 'Mobile data saved';

  @override
  String get filesShared => 'Files shared';

  @override
  String get saveLocation => 'Save location';

  @override
  String get quickieFolder => 'Quickie folder';

  @override
  String get ok => 'OK';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get privacyAndSecurity => 'Privacy and security';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get aboutQuickie => 'About Quickie';

  @override
  String get edit => 'Edit';

  @override
  String saveLocationExplain(String path) {
    return 'Received files are saved in:\n\n$path\n\nPhotos, videos, music and other files each get their own folder, and folders you receive keep their structure.';
  }

  @override
  String openInBrowser(String url) {
    return 'Open $url in a browser';
  }

  @override
  String get ourCommitments => 'Our commitments';

  @override
  String get commitNoAds =>
      'The transfer screen will never contain an advertisement.';

  @override
  String get commitNoAccount =>
      'We will never require an account to transfer a file.';

  @override
  String get commitNoTracking =>
      'We will never track your location. Android 12 and older ask for it only to open a direct link, and Quickie never reads it.';

  @override
  String get commitNoUpload =>
      'We will never upload your files to a server you did not choose.';

  @override
  String get commitNoSelling =>
      'We will never sell, broker or share your data, and there is none to sell.';

  @override
  String get commitChangelog =>
      'If any of these change, the changelog says so before it ships.';

  @override
  String get privacyP2pTitle => 'Files go phone to phone';

  @override
  String get privacyP2pBody =>
      'There is no upload, no relay and no cache. Files never touch a server.';

  @override
  String get privacyE2eTitle => 'End-to-end encrypted';

  @override
  String get privacyE2eBody =>
      'Every transfer uses fresh X25519 keys and ChaCha20-Poly1305. Both screens show the same 4-digit code so you can check nobody is in between.';

  @override
  String get privacyCheckedTitle => 'Checked on arrival';

  @override
  String get privacyCheckedBody =>
      'Each file is verified with SHA-256. A file that does not match is fetched again, never handed over broken.';

  @override
  String get privacyNoAccountTitle => 'No account, no tracking';

  @override
  String get privacyNoAccountBody =>
      'No email, no phone number, no analytics on your files. Your device identity is a key made on this phone.';

  @override
  String get privacyHistoryTitle => 'Your history stays here';

  @override
  String get privacyHistoryBody =>
      'Transfer history and friends are stored on this phone only. Clear them any time.';

  @override
  String get versionLine =>
      'Version 1.0 · No ads. No account. No internet needed.';

  @override
  String get transferEngineNote =>
      'The transfer engine (protocol, encryption, resume) is a separate open-source module in this app\'s source repository.';

  @override
  String get noFriendsYet =>
      'No friends yet. After a transfer, keep \"Save as a friend\" on and they will appear here.';

  @override
  String get friendsExplain =>
      'Friends can see this phone without you opening Receive. Files from them still ask first, unless you choose Always accept.';

  @override
  String get phone => 'Phone';

  @override
  String get alwaysAccept => 'Always accept';

  @override
  String get remove => 'Remove';

  @override
  String get transfer => 'Transfer';

  @override
  String get sendingTitle => 'Sending';

  @override
  String get receivingTitle => 'Receiving';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get tryAgain => 'Try again';

  @override
  String get retryNow => 'Retry now';

  @override
  String get addMore => 'Add more';

  @override
  String get close => 'Close';

  @override
  String get cancel => 'Cancel';

  @override
  String get cancelTransferQ => 'Cancel transfer?';

  @override
  String get keepGoing => 'Keep going';

  @override
  String get cancelTransfer => 'Cancel transfer';

  @override
  String get you => 'You';

  @override
  String get reconnecting => 'Reconnecting';

  @override
  String get waiting => 'Waiting';

  @override
  String get connecting => 'Connecting';

  @override
  String get connectingEllipsis => 'Connecting…';

  @override
  String get reconnectingEllipsis => 'Reconnecting…';

  @override
  String get stopped => 'Stopped';

  @override
  String get connectionLostSafe => 'Connection lost. Your files are safe.';

  @override
  String get notSent => 'Not sent';

  @override
  String get transferWasCancelled => 'The transfer was cancelled.';

  @override
  String get checking => 'Checking';

  @override
  String filesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Files ($countString)';
  }

  @override
  String nDone(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString done';
  }

  @override
  String nReceived(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString received';
  }

  @override
  String notVisibleSendFromHome(String name) {
    return '$name is not visible right now. Send again from Home.';
  }

  @override
  String cancelSendExplain(String name) {
    return 'Files $name already received stay on their phone.';
  }

  @override
  String get cancelReceiveExplain =>
      'Files already received stay in your Quickie folder.';

  @override
  String pausedBy(String name) {
    return 'Paused by $name';
  }

  @override
  String get paused => 'Paused';

  @override
  String waitingForAccept(String name) {
    return 'Waiting for $name to accept';
  }

  @override
  String get askThemToTapAccept => 'Ask them to tap Accept.';

  @override
  String checkTheirCode(String code) {
    return 'Check their phone shows the code $code.';
  }

  @override
  String reconnectingExplain(String size) {
    return 'Quickie is reconnecting and will carry on from $size. No need to start again.';
  }

  @override
  String filesArrivedOf(int count, int total) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$countString of $totalString files arrived';
  }

  @override
  String get transferStopped => 'Transfer stopped';

  @override
  String peerDeclined(String name) {
    return '$name declined.';
  }

  @override
  String sizeOf(String transferred, String size) {
    return '$transferred of $size';
  }

  @override
  String pausedPercent(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Paused $percentString%';
  }

  @override
  String get size => 'Size';

  @override
  String get speed => 'Speed';

  @override
  String get savedInDownloadQuickie =>
      'Saved in Download/Quickie. Tap a file to open it.';

  @override
  String get nextTimeConnectInstantly => 'Next time you connect instantly.';

  @override
  String get sendMoreFiles => 'Send more files';

  @override
  String get backToHome => 'Back to home';

  @override
  String get importContacts => 'Import contacts';

  @override
  String get reinstallApps => 'Reinstall apps';

  @override
  String get messageSent => 'Message sent!';

  @override
  String get messageReceived => 'Message received!';

  @override
  String get transferComplete => 'Transfer complete!';

  @override
  String toName(String name) {
    return 'To $name';
  }

  @override
  String fromName(String name) {
    return 'From $name';
  }

  @override
  String filesSentToIn(int count, String name, String time) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString files sent to $name in $time',
      one: '1 file sent to $name in $time',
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
      other: '$countString files received from $name in $time',
      one: '1 file received from $name in $time',
    );
    return '$_temp0';
  }

  @override
  String savedAsFriend(String name) {
    return '$name is saved as a friend';
  }

  @override
  String saveAsFriend(String name) {
    return 'Save $name as a friend';
  }

  @override
  String get sendTo => 'Send to';

  @override
  String get groupShareLower => 'Group share';

  @override
  String get scanQr => 'Scan QR';

  @override
  String get messageWord => 'message';

  @override
  String get searchingNearbyPhones => 'Searching for nearby phones…';

  @override
  String get tapAPhoneToSend => 'Tap a phone to send';

  @override
  String nearbyPhonesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Nearby phones ($countString)';
  }

  @override
  String get askFriendOpenReceive =>
      'Ask your friend to open Quickie and tap Receive. Phones on the same Wi-Fi appear in a second or two; others appear over Bluetooth.';

  @override
  String get cantFindFriend => 'Can\'t find your friend? ';

  @override
  String get getHelp => 'Get help';

  @override
  String get friendBadge => 'FRIEND';

  @override
  String get orLetThemScan => 'Or let them scan your code';

  @override
  String get worksWithoutSameWifi => 'Works even without the same Wi-Fi';

  @override
  String get joiningGroupScan => 'Joining a group? Scan its code';

  @override
  String get receiveFromIphoneOrPc => 'Receive from iPhone or PC';

  @override
  String get waitingForSender => 'Waiting for sender…';

  @override
  String askFriendTapSendAndPick(String name) {
    return 'Ask your friend to tap Send and pick $name';
  }

  @override
  String get notVisibleTapReceiveAgain =>
      'Not visible. Go back and tap Receive again.';

  @override
  String visibleFor(String time) {
    return 'Visible to nearby phones for $time';
  }

  @override
  String couldNotStartReceiving(String error) {
    return 'Could not start receiving: $error';
  }

  @override
  String get scanAQuickieCode => 'Scan a Quickie code';

  @override
  String get orTypeTheirCode => 'Or type their code';

  @override
  String get connect => 'Connect';

  @override
  String get thatIsGroupCode =>
      'That is a group code. Scan the new phone\'s Receive code.';

  @override
  String get cameraOffTypeCode =>
      'Camera access is off. You can still type the code below.';

  @override
  String get typeCodeExplain =>
      'The 6 letters and numbers under their QR code. Works when you are on the same Wi-Fi.';

  @override
  String get decline => 'Decline';

  @override
  String get accept => 'Accept';

  @override
  String wantsToSendYou(String name) {
    return '$name wants to send you';
  }

  @override
  String checkPhoneShowsSameCode(String name) {
    return 'Check $name\'s phone shows the same code';
  }

  @override
  String alwaysAcceptFrom(String name) {
    return 'Always accept files from $name';
  }

  @override
  String notEnoughSpace(String size) {
    return 'Not enough space: $size free.';
  }

  @override
  String get savesToQuickieFolder => 'Saves to the Quickie folder';

  @override
  String savesToQuickieFolderFree(String size) {
    return 'Saves to the Quickie folder · $size free';
  }

  @override
  String peerCancelledTransfer(String name) {
    return '$name cancelled the transfer';
  }

  @override
  String get messageTitle => 'Message';

  @override
  String get messageCopied => 'Message copied';

  @override
  String get copy => 'Copy';

  @override
  String get noAppForLink => 'No app here can open this link';

  @override
  String get openLink => 'Open link';

  @override
  String get computerWord => 'computer';

  @override
  String get needsNearbyForDirectLink =>
      'Quickie needs the Nearby devices permission to start a direct link.';

  @override
  String get sendToIphone => 'Send to iPhone';

  @override
  String get sendFilesToAnyIphone => 'Send files to any iPhone';

  @override
  String get sendFilesToAnyComputer => 'Send files to any computer';

  @override
  String get noAppToInstallIphone =>
      'No app to install. Works in Safari on any iPhone or iPad.';

  @override
  String get noAppToInstallPc =>
      'No app to install. Works in any browser on Windows, Mac or iPhone.';

  @override
  String couldNotStart(String error) {
    return 'Could not start: $error';
  }

  @override
  String get browserConnected =>
      'Connected · the browser can now send and save files';

  @override
  String waitingForDeviceToConnect(String device) {
    return 'Waiting for the $device to connect…';
  }

  @override
  String sharingFiles(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sharing $countString files',
      one: 'Sharing 1 file',
    );
    return '$_temp0';
  }

  @override
  String nSaved(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString saved';
  }

  @override
  String get receivedFromBrowser => 'Received from the browser';

  @override
  String get changeFilesToShare => 'Change files to share';

  @override
  String get chooseFilesToShare => 'Choose files to share';

  @override
  String connectDeviceToWifi(String device) {
    return 'Connect the $device to your Wi-Fi';
  }

  @override
  String get noSharedWifiJoin => 'No shared Wi-Fi? Join ';

  @override
  String get passwordInline => ', password ';

  @override
  String scanWithCameraToJoin(String device) {
    return 'Scan with the $device camera to join';
  }

  @override
  String get noSharedWifiStartDirectLink =>
      'No shared Wi-Fi? Start a direct link';

  @override
  String get connectToWifiFirst => 'Connect to Wi-Fi first';

  @override
  String get addressCopied => 'Address copied';

  @override
  String ifThatDoesNotOpen(String addresses) {
    return 'If that does not open, try $addresses';
  }

  @override
  String orScanWithCameraToOpen(String device) {
    return 'Or scan with the $device camera to open it';
  }

  @override
  String get dragAndDropFiles => 'Drag and drop files to share';

  @override
  String get openThisAddress => 'Open this address in the browser';

  @override
  String get computerName => 'Computer';

  @override
  String get transferringFiles => 'Transferring files';

  @override
  String couldNotJoinDirectLink(String name, String ssid) {
    return 'Could not join $name\'s direct link. Try joining $ssid in Wi-Fi settings.';
  }

  @override
  String get noPhoneWithCode =>
      'No phone with that code nearby. Both phones need the same Wi-Fi to use a code; otherwise scan the QR code.';

  @override
  String get pickFileOrMessage => 'Pick at least one file or write a message';

  @override
  String get notAQuickieCode => 'This is not a Quickie code';

  @override
  String get codesHaveSix => 'Codes have 6 letters and numbers';

  @override
  String filesAndAMessage(String files) {
    return '$files and a message';
  }

  @override
  String get quickTools => 'Quick tools';

  @override
  String notNearbyAskReceive(String name) {
    return '$name is not nearby. Ask them to open Quickie and tap Receive.';
  }

  @override
  String joinTheirHotspot(String name) {
    return '$name\'s hotspot is on. Join it in your Wi-Fi settings, then send again.';
  }

  @override
  String get phoneHotspotOnReceive =>
      'Your hotspot is on. Your friend can join it in their Wi-Fi settings, then you\'ll appear on their Send screen.';

  @override
  String get phoneHotspotOnGroup =>
      'Your hotspot is already on. Ask everyone to join it in their Wi-Fi settings; then they can scan the code or type it.';

  @override
  String get phoneHotspotOnWeb =>
      'Your hotspot is already on. Connect the computer to it, then open the address below.';

  @override
  String get errClosed => 'The other phone closed the connection';

  @override
  String get errWrongPhone => 'This is not the phone you picked';

  @override
  String get errNoCode =>
      'That code is no longer active. Ask for the current one.';

  @override
  String get errNotQuickie => 'That is not a Quickie phone';

  @override
  String get errOldVersion => 'The other phone needs to update Quickie';

  @override
  String get errGroupUnreachable => 'Could not reach the group';

  @override
  String get errSenderCancelled => 'The sender cancelled';

  @override
  String get errConnectionLost => 'Connection lost';

  @override
  String get errYouCancelled => 'You cancelled';

  @override
  String get errNoAddress => 'Could not find the other phone on this network';

  @override
  String get errOtherCancelled => 'The other phone cancelled';

  @override
  String get errNotVisible =>
      'The other phone is not visible. Ask them to tap Receive.';

  @override
  String get errNoSpace => 'The other phone does not have enough space';

  @override
  String get errDeclined => 'The other phone declined';

  @override
  String get errNotReceiving => 'The other phone is not receiving right now';

  @override
  String get errUnreachable => 'Could not reach the other phone';

  @override
  String get errTimeout => 'The other phone did not answer in time';

  @override
  String errNotVerified(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString files could not be verified',
      one: '1 file could not be verified',
    );
    return '$_temp0';
  }

  @override
  String errConnectionProblem(String detail) {
    return 'Connection problem: $detail';
  }

  @override
  String errCouldNotRead(String what) {
    return 'Could not read $what';
  }

  @override
  String errSomethingWrong(String detail) {
    return 'Something went wrong: $detail';
  }

  @override
  String joinHotspotExplain(String device) {
    return 'On the $device, join this phone\'s Wi-Fi: scan the code with the camera, or type the name and password below in Wi-Fi settings.';
  }

  @override
  String get wifiNameLabel => 'Wi-Fi name';

  @override
  String get wifiPasswordLabel => 'Password';

  @override
  String copiedValue(String label) {
    return '$label copied';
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
  String get hotspotOpening => 'Opening hotspot…';

  @override
  String get hotspotOn => 'Hotspot on';

  @override
  String get hotspotOff => 'Hotspot is off';

  @override
  String get hotspotNeedsLocation =>
      'Android needs Location on to open the hotspot.';

  @override
  String get hotspotNeedsPermission => 'Allow Quickie to open the hotspot.';

  @override
  String get hotspotOtherOn =>
      'Another hotspot is on. Turn it off, then try again.';

  @override
  String get hotspotBlocked => 'Hotspots are blocked on this phone.';

  @override
  String get hotspotNoChannel => 'No free Wi-Fi channel right now. Try again.';

  @override
  String get hotspotUnsupported =>
      'This phone can\'t open a hotspot. Use the same Wi-Fi instead.';

  @override
  String get hotspotFailed => 'The hotspot didn\'t open. Try again.';

  @override
  String get show => 'Show';

  @override
  String get turnOnToConnect => 'Turn these on to connect';

  @override
  String get turnOnReceiveExplain =>
      'So the other phone can find you and join your hotspot.';

  @override
  String get turnOnSendExplain =>
      'So Quickie can find phones nearby and join them.';

  @override
  String get locationAccess => 'Location access';

  @override
  String get locationForHotspotExplain =>
      'Android needs it to open a hotspot. Quickie never reads where you are.';

  @override
  String get locationForScanExplain =>
      'Android needs it to find phones over Bluetooth. Quickie never reads where you are.';

  @override
  String get locationSwitchExplain =>
      'Switch Location on. You can turn it off again afterwards.';

  @override
  String get wifiToJoinExplain => 'Needed to join the other phone\'s hotspot';

  @override
  String get turnOnAll => 'Turn on all';

  @override
  String get skip => 'Skip';

  @override
  String get permissionsExplainMany =>
      'Quickie needs these permissions to find phones nearby and send your files.';

  @override
  String get hotspotStopped => 'The hotspot was closed. Try again.';

  @override
  String get receivedAppsHint =>
      'Tap Install. Android asks you to confirm before anything is installed.';

  @override
  String joiningHotspotTitle(String name) {
    return 'Joining $name\'s hotspot';
  }

  @override
  String get joiningHotspotBody =>
      'If Android asks to connect to it, tap Connect.';

  @override
  String get hotspotWifiOn =>
      'This phone can\'t run a hotspot while it\'s on Wi-Fi. Turn Wi-Fi off to receive.';

  @override
  String get turnOffWifi => 'Turn off Wi-Fi';

  @override
  String get install => 'Install';

  @override
  String appInstalled(String name) {
    return '$name installed';
  }

  @override
  String get allowInstallApps =>
      'Turn on \"Allow from this source\" for Quickie, then tap Install again.';

  @override
  String couldNotInstallApp(String name, String reason) {
    return 'Could not install $name: $reason';
  }

  @override
  String moreAppsInHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more apps in History',
      one: '1 more app in History',
    );
    return '$_temp0';
  }

  @override
  String get phoneStorage => 'Phone storage';

  @override
  String get phoneStorageHint => 'Browse every folder';

  @override
  String get internalStorage => 'Internal storage';

  @override
  String get folderEmpty => 'This folder is empty';

  @override
  String addSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count items',
      one: 'Add 1 item',
    );
    return '$_temp0';
  }

  @override
  String get allowAllFilesTitle => 'Allow access to all files';

  @override
  String get allowAllFilesExplain =>
      'To browse your phone\'s folders and send any file, turn on \"Allow access to manage all files\" for Quickie on the next screen. Quickie only reads the files you choose to send.';
}
