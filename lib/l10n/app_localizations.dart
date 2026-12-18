import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_id.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
    Locale('hi'),
    Locale('id'),
    Locale('pt'),
    Locale('ur'),
  ];

  /// No description provided for @calculating.
  ///
  /// In en, this message translates to:
  /// **'Calculating…'**
  String get calculating;

  /// No description provided for @almostDone.
  ///
  /// In en, this message translates to:
  /// **'Almost done'**
  String get almostDone;

  /// No description provided for @aboutSecondsLeft.
  ///
  /// In en, this message translates to:
  /// **'About {seconds} sec left'**
  String aboutSecondsLeft(int seconds);

  /// No description provided for @aboutMinutesLeft.
  ///
  /// In en, this message translates to:
  /// **'About {minutes} min left'**
  String aboutMinutesLeft(int minutes);

  /// No description provided for @aboutHoursMinutesLeft.
  ///
  /// In en, this message translates to:
  /// **'About {hours} h {minutes} min left'**
  String aboutHoursMinutesLeft(int hours, int minutes);

  /// No description provided for @durationSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{1 second} other{{seconds} seconds}}'**
  String durationSeconds(int seconds);

  /// No description provided for @durationMinutesSeconds.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min {seconds} s'**
  String durationMinutesSeconds(int minutes, int seconds);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min ago'**
  String minutesAgo(int minutes);

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @nPhotos.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo} other{{count} photos}}'**
  String nPhotos(int count);

  /// No description provided for @nVideos.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 video} other{{count} videos}}'**
  String nVideos(int count);

  /// No description provided for @nSongs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 song} other{{count} songs}}'**
  String nSongs(int count);

  /// No description provided for @nFiles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{count} files}}'**
  String nFiles(int count);

  /// No description provided for @nOtherFiles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 other file} other{{count} other files}}'**
  String nOtherFiles(int count);

  /// No description provided for @nPeople.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String nPeople(int count);

  /// No description provided for @listSeparator.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get listSeparator;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @connectionHelp.
  ///
  /// In en, this message translates to:
  /// **'Connection help'**
  String get connectionHelp;

  /// No description provided for @letsGetYouConnected.
  ///
  /// In en, this message translates to:
  /// **'Let\'s get you connected'**
  String get letsGetYouConnected;

  /// No description provided for @wifi.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi'**
  String get wifi;

  /// No description provided for @on.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get on;

  /// No description provided for @turnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get turnOn;

  /// No description provided for @bluetooth.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth'**
  String get bluetooth;

  /// No description provided for @helpsPhonesFindEachOther.
  ///
  /// In en, this message translates to:
  /// **'Helps phones find each other'**
  String get helpsPhonesFindEachOther;

  /// No description provided for @nearbyDevicesAccess.
  ///
  /// In en, this message translates to:
  /// **'Nearby devices access'**
  String get nearbyDevicesAccess;

  /// No description provided for @notNeeded.
  ///
  /// In en, this message translates to:
  /// **'Not needed'**
  String get notNeeded;

  /// No description provided for @allowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get allowed;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @quickTips.
  ///
  /// In en, this message translates to:
  /// **'Quick tips'**
  String get quickTips;

  /// No description provided for @tipFriendTapsReceive.
  ///
  /// In en, this message translates to:
  /// **'Your friend should open Quickie and tap Receive.'**
  String get tipFriendTapsReceive;

  /// No description provided for @tipKeepClose.
  ///
  /// In en, this message translates to:
  /// **'Keep both phones within about 10 metres.'**
  String get tipKeepClose;

  /// No description provided for @searchAgain.
  ///
  /// In en, this message translates to:
  /// **'Search again'**
  String get searchAgain;

  /// No description provided for @fix.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get fix;

  /// No description provided for @checkingYourPhone.
  ///
  /// In en, this message translates to:
  /// **'Checking your phone…'**
  String get checkingYourPhone;

  /// No description provided for @checkedAllGood.
  ///
  /// In en, this message translates to:
  /// **'We checked your phone. Everything looks right.'**
  String get checkedAllGood;

  /// No description provided for @checkedProblems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{We checked your phone. One thing needs fixing.} other{We checked your phone. {count} things need fixing.}}'**
  String checkedProblems(int count);

  /// No description provided for @connectWithQrInstead.
  ///
  /// In en, this message translates to:
  /// **'Connect with a QR code instead'**
  String get connectWithQrInstead;

  /// No description provided for @tipNotSameWifi.
  ///
  /// In en, this message translates to:
  /// **'Not on the same Wi-Fi? Keep Bluetooth on, or scan the code on their Receive screen.'**
  String get tipNotSameWifi;

  /// No description provided for @kindDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get kindDocuments;

  /// No description provided for @kindEbooks.
  ///
  /// In en, this message translates to:
  /// **'eBooks'**
  String get kindEbooks;

  /// No description provided for @kindArchives.
  ///
  /// In en, this message translates to:
  /// **'Archives'**
  String get kindArchives;

  /// No description provided for @kindApks.
  ///
  /// In en, this message translates to:
  /// **'APK files'**
  String get kindApks;

  /// No description provided for @kindApksHint.
  ///
  /// In en, this message translates to:
  /// **'Install files you downloaded'**
  String get kindApksHint;

  /// No description provided for @kindAll.
  ///
  /// In en, this message translates to:
  /// **'All files'**
  String get kindAll;

  /// No description provided for @kindAllHint.
  ///
  /// In en, this message translates to:
  /// **'Anything in your phone\'s storage'**
  String get kindAllHint;

  /// No description provided for @closeSearch.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get closeSearch;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchByName.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get searchByName;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @noPhotosOnPhone.
  ///
  /// In en, this message translates to:
  /// **'No photos on this phone'**
  String get noPhotosOnPhone;

  /// No description provided for @noVideosOnPhone.
  ///
  /// In en, this message translates to:
  /// **'No videos on this phone'**
  String get noVideosOnPhone;

  /// No description provided for @deselectAll.
  ///
  /// In en, this message translates to:
  /// **'Deselect all'**
  String get deselectAll;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @noMusicOnPhone.
  ///
  /// In en, this message translates to:
  /// **'No music on this phone'**
  String get noMusicOnPhone;

  /// No description provided for @song.
  ///
  /// In en, this message translates to:
  /// **'Song'**
  String get song;

  /// No description provided for @wholeFolder.
  ///
  /// In en, this message translates to:
  /// **'Whole folder'**
  String get wholeFolder;

  /// No description provided for @keepsStructure.
  ///
  /// In en, this message translates to:
  /// **'Keeps its structure, names and dates'**
  String get keepsStructure;

  /// No description provided for @pickedFiles.
  ///
  /// In en, this message translates to:
  /// **'Picked files'**
  String get pickedFiles;

  /// No description provided for @noAppsToSend.
  ///
  /// In en, this message translates to:
  /// **'No apps to send'**
  String get noAppsToSend;

  /// No description provided for @allowAccess.
  ///
  /// In en, this message translates to:
  /// **'Allow access'**
  String get allowAccess;

  /// No description provided for @noContactsOnPhone.
  ///
  /// In en, this message translates to:
  /// **'No contacts on this phone'**
  String get noContactsOnPhone;

  /// No description provided for @noName.
  ///
  /// In en, this message translates to:
  /// **'No name'**
  String get noName;

  /// No description provided for @adding.
  ///
  /// In en, this message translates to:
  /// **'Adding…'**
  String get adding;

  /// No description provided for @aMessage.
  ///
  /// In en, this message translates to:
  /// **'A message'**
  String get aMessage;

  /// No description provided for @nothingToPaste.
  ///
  /// In en, this message translates to:
  /// **'Nothing to paste'**
  String get nothingToPaste;

  /// No description provided for @messageHint.
  ///
  /// In en, this message translates to:
  /// **'Type or paste a message, a link or a Wi-Fi password'**
  String get messageHint;

  /// No description provided for @paste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @tabPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get tabPhotos;

  /// No description provided for @tabVideos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get tabVideos;

  /// No description provided for @tabApps.
  ///
  /// In en, this message translates to:
  /// **'Apps'**
  String get tabApps;

  /// No description provided for @tabMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get tabMusic;

  /// No description provided for @tabContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get tabContacts;

  /// No description provided for @tabFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get tabFiles;

  /// No description provided for @tabText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get tabText;

  /// No description provided for @sendToName.
  ///
  /// In en, this message translates to:
  /// **'Send to {name}'**
  String sendToName(String name);

  /// No description provided for @selectFiles.
  ///
  /// In en, this message translates to:
  /// **'Select files'**
  String get selectFiles;

  /// No description provided for @nothingMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches \"{query}\"'**
  String nothingMatches(String query);

  /// No description provided for @addedFiles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 file} other{Added {count} files}}'**
  String addedFiles(int count);

  /// No description provided for @addedFilesWithFolders.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 file with its folder} other{Added {count} files with their folders}}'**
  String addedFilesWithFolders(int count);

  /// No description provided for @appsAreSentAsApk.
  ///
  /// In en, this message translates to:
  /// **'Apps are sent as install files (APK). Some apps from Play come in several parts; Quickie sends all of them in one folder.'**
  String get appsAreSentAsApk;

  /// No description provided for @allowAccessToContacts.
  ///
  /// In en, this message translates to:
  /// **'Allow access to contacts'**
  String get allowAccessToContacts;

  /// No description provided for @contactsAccessExplain.
  ///
  /// In en, this message translates to:
  /// **'Quickie reads your contacts only to show them here. The ones you tick are sent as one contact file, straight to the other phone.'**
  String get contactsAccessExplain;

  /// No description provided for @sentAsOneContactFile.
  ///
  /// In en, this message translates to:
  /// **'Sent as one contact file'**
  String get sentAsOneContactFile;

  /// No description provided for @nTickedSentAsOneContactFile.
  ///
  /// In en, this message translates to:
  /// **'{count} ticked, sent as one contact file'**
  String nTickedSentAsOneContactFile(int count);

  /// No description provided for @allowAccessToPhotos.
  ///
  /// In en, this message translates to:
  /// **'Allow access to photos'**
  String get allowAccessToPhotos;

  /// No description provided for @photosAccessExplain.
  ///
  /// In en, this message translates to:
  /// **'Quickie only reads the photos and videos you pick to send.'**
  String get photosAccessExplain;

  /// No description provided for @nothingSelected.
  ///
  /// In en, this message translates to:
  /// **'Nothing selected'**
  String get nothingSelected;

  /// No description provided for @nSelected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String nSelected(int count);

  /// No description provided for @sizeAndAMessage.
  ///
  /// In en, this message translates to:
  /// **'{size} and a message'**
  String sizeAndAMessage(String size);

  /// No description provided for @sizeInTotal.
  ///
  /// In en, this message translates to:
  /// **'{size} in total'**
  String sizeInTotal(String size);

  /// No description provided for @messageEncryptedExplain.
  ///
  /// In en, this message translates to:
  /// **'Sent end-to-end encrypted, with any files you picked. The other phone can copy it or open a link with one tap.'**
  String get messageEncryptedExplain;

  /// No description provided for @directLinkNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Direct link is not available on this phone'**
  String get directLinkNotAvailable;

  /// No description provided for @pickAtLeastOneFile.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one file'**
  String get pickAtLeastOneFile;

  /// No description provided for @nobodyJoinedYet.
  ///
  /// In en, this message translates to:
  /// **'Nobody has joined yet'**
  String get nobodyJoinedYet;

  /// No description provided for @couldNotJoinGroup.
  ///
  /// In en, this message translates to:
  /// **'Could not join the group: {error}'**
  String couldNotJoinGroup(String error);

  /// No description provided for @groupShare.
  ///
  /// In en, this message translates to:
  /// **'Group Share'**
  String get groupShare;

  /// No description provided for @leaveGroup.
  ///
  /// In en, this message translates to:
  /// **'Leave group'**
  String get leaveGroup;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @joiningTheGroup.
  ///
  /// In en, this message translates to:
  /// **'Joining the group…'**
  String get joiningTheGroup;

  /// No description provided for @connectingSecurely.
  ///
  /// In en, this message translates to:
  /// **'Connecting securely.'**
  String get connectingSecurely;

  /// No description provided for @youAreInGroup.
  ///
  /// In en, this message translates to:
  /// **'You are in {name}\'s group'**
  String youAreInGroup(String name);

  /// No description provided for @keepQuickieOpenGroup.
  ///
  /// In en, this message translates to:
  /// **'Keep Quickie open. Files will arrive when {name} taps Send.'**
  String keepQuickieOpenGroup(String name);

  /// No description provided for @receiving.
  ///
  /// In en, this message translates to:
  /// **'Receiving…'**
  String get receiving;

  /// No description provided for @couldNotJoin.
  ///
  /// In en, this message translates to:
  /// **'Could not join'**
  String get couldNotJoin;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get somethingWentWrong;

  /// No description provided for @groupWasClosed.
  ///
  /// In en, this message translates to:
  /// **'The group was closed'**
  String get groupWasClosed;

  /// No description provided for @hostStoppedGroup.
  ///
  /// In en, this message translates to:
  /// **'{name} stopped the group before sending.'**
  String hostStoppedGroup(String name);

  /// No description provided for @theHost.
  ///
  /// In en, this message translates to:
  /// **'The host'**
  String get theHost;

  /// No description provided for @upTo8People.
  ///
  /// In en, this message translates to:
  /// **'Up to 8 people'**
  String get upTo8People;

  /// No description provided for @joining.
  ///
  /// In en, this message translates to:
  /// **'Joining…'**
  String get joining;

  /// No description provided for @invite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get invite;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failed;

  /// No description provided for @declined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get declined;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @sending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get sending;

  /// No description provided for @chooseFiles.
  ///
  /// In en, this message translates to:
  /// **'Choose files'**
  String get chooseFiles;

  /// No description provided for @waitingForPeopleToJoin.
  ///
  /// In en, this message translates to:
  /// **'Waiting for people to join'**
  String get waitingForPeopleToJoin;

  /// No description provided for @inviteToYourGroup.
  ///
  /// In en, this message translates to:
  /// **'Invite to your group'**
  String get inviteToYourGroup;

  /// No description provided for @inviteToGroupExplain.
  ///
  /// In en, this message translates to:
  /// **'On their phone: open Quickie, tap Receive, then \"Joining a group? Scan its code\". On the same Wi-Fi they can type the code instead.'**
  String get inviteToGroupExplain;

  /// No description provided for @differentWifiStartDirectLink.
  ///
  /// In en, this message translates to:
  /// **'Different Wi-Fi? Start a direct link'**
  String get differentWifiStartDirectLink;

  /// No description provided for @friendsTapReceiveAndScan.
  ///
  /// In en, this message translates to:
  /// **'Friends tap Receive and scan, or enter the code'**
  String get friendsTapReceiveAndScan;

  /// No description provided for @directLinkName.
  ///
  /// In en, this message translates to:
  /// **'Direct link: {name}'**
  String directLinkName(String name);

  /// No description provided for @joinedCount.
  ///
  /// In en, this message translates to:
  /// **'Joined ({count})'**
  String joinedCount(int count);

  /// No description provided for @everyoneGetsFilesAtOnce.
  ///
  /// In en, this message translates to:
  /// **'Everyone gets the files at the same time. Nobody waits in line.'**
  String get everyoneGetsFilesAtOnce;

  /// No description provided for @sendingToEveryone.
  ///
  /// In en, this message translates to:
  /// **'Sending to everyone'**
  String get sendingToEveryone;

  /// No description provided for @sendToNPeople.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Send to 1 person} other{Send to {count} people}}'**
  String sendToNPeople(int count);

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @sent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sent;

  /// No description provided for @received.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// No description provided for @nothingHereYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get nothingHereYet;

  /// No description provided for @clearHistoryQ.
  ///
  /// In en, this message translates to:
  /// **'Clear history?'**
  String get clearHistoryQ;

  /// No description provided for @clearHistoryExplain.
  ///
  /// In en, this message translates to:
  /// **'This removes the list on this phone. Your files are not deleted.'**
  String get clearHistoryExplain;

  /// No description provided for @keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keep;

  /// No description provided for @sendAgain.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get sendAgain;

  /// No description provided for @earlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get earlier;

  /// No description provided for @sentToName.
  ///
  /// In en, this message translates to:
  /// **'Sent to {name}'**
  String sentToName(String name);

  /// No description provided for @receivedFromName.
  ///
  /// In en, this message translates to:
  /// **'Received from {name}'**
  String receivedFromName(String name);

  /// No description provided for @historyEmptyExplain.
  ///
  /// In en, this message translates to:
  /// **'Transfers you send and receive are listed here, on this phone only.'**
  String get historyEmptyExplain;

  /// No description provided for @filesNoLongerOnPhone.
  ///
  /// In en, this message translates to:
  /// **'These files are no longer on this phone.'**
  String get filesNoLongerOnPhone;

  /// No description provided for @nFailed.
  ///
  /// In en, this message translates to:
  /// **'{count} failed'**
  String nFailed(int count);

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @receive.
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get receive;

  /// No description provided for @friends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get friends;

  /// No description provided for @tapToSendInOneStep.
  ///
  /// In en, this message translates to:
  /// **'Tap to send in one step'**
  String get tapToSendInOneStep;

  /// No description provided for @recentTransfers.
  ///
  /// In en, this message translates to:
  /// **'Recent transfers'**
  String get recentTransfers;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @scanTheirCode.
  ///
  /// In en, this message translates to:
  /// **'Scan their code'**
  String get scanTheirCode;

  /// No description provided for @showMyCode.
  ///
  /// In en, this message translates to:
  /// **'Show my code'**
  String get showMyCode;

  /// No description provided for @phoneClone.
  ///
  /// In en, this message translates to:
  /// **'Phone Clone'**
  String get phoneClone;

  /// No description provided for @shareToPc.
  ///
  /// In en, this message translates to:
  /// **'Share to PC'**
  String get shareToPc;

  /// No description provided for @toIphone.
  ///
  /// In en, this message translates to:
  /// **'To iPhone'**
  String get toIphone;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @deviceReadyToShare.
  ///
  /// In en, this message translates to:
  /// **'{device} · Ready to share'**
  String deviceReadyToShare(String device);

  /// No description provided for @yourTransfersShowHere.
  ///
  /// In en, this message translates to:
  /// **'Your transfers will show up here.'**
  String get yourTransfersShowHere;

  /// No description provided for @addAFriend.
  ///
  /// In en, this message translates to:
  /// **'Add a friend'**
  String get addAFriend;

  /// No description provided for @addFriendExplain.
  ///
  /// In en, this message translates to:
  /// **'Send or receive once, then keep \"Save as a friend\" on. Next time you can send in one tap, and they can find you without opening Receive.'**
  String get addFriendExplain;

  /// No description provided for @friendsYouSaveAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Friends you save appear here, one tap to send.'**
  String get friendsYouSaveAppearHere;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @freeForeverNoSignup.
  ///
  /// In en, this message translates to:
  /// **'Free forever · No sign-up needed'**
  String get freeForeverNoSignup;

  /// No description provided for @shareFilesInAFlash.
  ///
  /// In en, this message translates to:
  /// **'Share files in a flash'**
  String get shareFilesInAFlash;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'Send photos, videos and big files to phones nearby. No internet or mobile data needed.'**
  String get welcomeTagline;

  /// No description provided for @superFast.
  ///
  /// In en, this message translates to:
  /// **'Super fast'**
  String get superFast;

  /// No description provided for @noInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet'**
  String get noInternet;

  /// No description provided for @noAds.
  ///
  /// In en, this message translates to:
  /// **'No ads'**
  String get noAds;

  /// No description provided for @editYourProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit your profile'**
  String get editYourProfile;

  /// No description provided for @setUpYourProfile.
  ///
  /// In en, this message translates to:
  /// **'Set up your profile'**
  String get setUpYourProfile;

  /// No description provided for @friendsSeeThis.
  ///
  /// In en, this message translates to:
  /// **'Friends see this when you share with them.'**
  String get friendsSeeThis;

  /// No description provided for @pickAColour.
  ///
  /// In en, this message translates to:
  /// **'Pick a colour'**
  String get pickAColour;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @shownAs.
  ///
  /// In en, this message translates to:
  /// **'Shown as '**
  String get shownAs;

  /// No description provided for @nearbyDevices.
  ///
  /// In en, this message translates to:
  /// **'Nearby devices'**
  String get nearbyDevices;

  /// No description provided for @nearbyDevicesExplain.
  ///
  /// In en, this message translates to:
  /// **'Find and connect to phones around you'**
  String get nearbyDevicesExplain;

  /// No description provided for @photosAndFiles.
  ///
  /// In en, this message translates to:
  /// **'Photos and files'**
  String get photosAndFiles;

  /// No description provided for @photosAndFilesExplain.
  ///
  /// In en, this message translates to:
  /// **'So you can pick what to send'**
  String get photosAndFilesExplain;

  /// No description provided for @allowAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Allow and continue'**
  String get allowAndContinue;

  /// No description provided for @maybeLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get maybeLater;

  /// No description provided for @allowAccessToShare.
  ///
  /// In en, this message translates to:
  /// **'Allow access to share'**
  String get allowAccessToShare;

  /// No description provided for @permissionsExplain.
  ///
  /// In en, this message translates to:
  /// **'Quickie needs two permissions to find phones nearby and send your files.'**
  String get permissionsExplain;

  /// No description provided for @privacyPromise.
  ///
  /// In en, this message translates to:
  /// **'Quickie never tracks your location or collects your data. Files go only to the phone you pick.'**
  String get privacyPromise;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'{step} of {total}'**
  String stepOf(int step, int total);

  /// No description provided for @oldPhone.
  ///
  /// In en, this message translates to:
  /// **'Old phone'**
  String get oldPhone;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @chooseNewPhone.
  ///
  /// In en, this message translates to:
  /// **'Choose new phone'**
  String get chooseNewPhone;

  /// No description provided for @newPhone.
  ///
  /// In en, this message translates to:
  /// **'New phone'**
  String get newPhone;

  /// No description provided for @tapToPick.
  ///
  /// In en, this message translates to:
  /// **'Tap to pick'**
  String get tapToPick;

  /// No description provided for @chooseWhatToCopy.
  ///
  /// In en, this message translates to:
  /// **'Choose what to copy'**
  String get chooseWhatToCopy;

  /// No description provided for @tapToAllowAccess.
  ///
  /// In en, this message translates to:
  /// **'Tap to allow access'**
  String get tapToAllowAccess;

  /// No description provided for @messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @tapToPickFiles.
  ///
  /// In en, this message translates to:
  /// **'Tap to pick files'**
  String get tapToPickFiles;

  /// No description provided for @choosePhone.
  ///
  /// In en, this message translates to:
  /// **'Choose phone'**
  String get choosePhone;

  /// No description provided for @startClone.
  ///
  /// In en, this message translates to:
  /// **'Start Clone'**
  String get startClone;

  /// No description provided for @sameWifiFastest.
  ///
  /// In en, this message translates to:
  /// **'Same Wi-Fi, fastest'**
  String get sameWifiFastest;

  /// No description provided for @directLink.
  ///
  /// In en, this message translates to:
  /// **'Direct link'**
  String get directLink;

  /// No description provided for @nItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String nItems(int count);

  /// No description provided for @nAppsFromPlay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 app · from Play Store} other{{count} apps · from Play Store}}'**
  String nAppsFromPlay(int count);

  /// No description provided for @appsReinstalledFromPlay.
  ///
  /// In en, this message translates to:
  /// **'Apps are reinstalled fresh from the Play Store.'**
  String get appsReinstalledFromPlay;

  /// No description provided for @gettingFilesReady.
  ///
  /// In en, this message translates to:
  /// **'Getting files ready…'**
  String get gettingFilesReady;

  /// No description provided for @sizeToCopy.
  ///
  /// In en, this message translates to:
  /// **'{size} to copy'**
  String sizeToCopy(String size);

  /// No description provided for @aboutMinutesNothingUploaded.
  ///
  /// In en, this message translates to:
  /// **'About {minutes} min · nothing uploaded'**
  String aboutMinutesNothingUploaded(int minutes);

  /// No description provided for @connectYourNewPhone.
  ///
  /// In en, this message translates to:
  /// **'Connect your new phone'**
  String get connectYourNewPhone;

  /// No description provided for @connectNewPhoneExplain.
  ///
  /// In en, this message translates to:
  /// **'On the new phone, install Quickie, open it and tap Receive.'**
  String get connectNewPhoneExplain;

  /// No description provided for @scanNewPhonesCode.
  ///
  /// In en, this message translates to:
  /// **'Scan the new phone\'s code'**
  String get scanNewPhonesCode;

  /// No description provided for @reinstallYourApps.
  ///
  /// In en, this message translates to:
  /// **'Reinstall your apps'**
  String get reinstallYourApps;

  /// No description provided for @installed.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get installed;

  /// No description provided for @get.
  ///
  /// In en, this message translates to:
  /// **'Get'**
  String get get;

  /// No description provided for @couldNotReadAppList.
  ///
  /// In en, this message translates to:
  /// **'Could not read the app list: {error}'**
  String couldNotReadAppList(String error);

  /// No description provided for @everyAppAlreadyHere.
  ///
  /// In en, this message translates to:
  /// **'Every app from your old phone is already here.'**
  String get everyAppAlreadyHere;

  /// No description provided for @appsMissingExplain.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} apps are not on this phone yet. Each one opens in the Play Store, so you get the latest, safe version.'**
  String appsMissingExplain(int count, int total);

  /// No description provided for @chooseNewPhoneFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose the new phone first'**
  String get chooseNewPhoneFirst;

  /// No description provided for @nothingToCopy.
  ///
  /// In en, this message translates to:
  /// **'Nothing to copy'**
  String get nothingToCopy;

  /// No description provided for @mobileDataSaved.
  ///
  /// In en, this message translates to:
  /// **'Mobile data saved'**
  String get mobileDataSaved;

  /// No description provided for @filesShared.
  ///
  /// In en, this message translates to:
  /// **'Files shared'**
  String get filesShared;

  /// No description provided for @saveLocation.
  ///
  /// In en, this message translates to:
  /// **'Save location'**
  String get saveLocation;

  /// No description provided for @quickieFolder.
  ///
  /// In en, this message translates to:
  /// **'Quickie folder'**
  String get quickieFolder;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get darkMode;

  /// No description provided for @privacyAndSecurity.
  ///
  /// In en, this message translates to:
  /// **'Privacy and security'**
  String get privacyAndSecurity;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @aboutQuickie.
  ///
  /// In en, this message translates to:
  /// **'About Quickie'**
  String get aboutQuickie;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @saveLocationExplain.
  ///
  /// In en, this message translates to:
  /// **'Received files are saved in:\n\n{path}\n\nPhotos, videos, music and other files each get their own folder, and folders you receive keep their structure.'**
  String saveLocationExplain(String path);

  /// No description provided for @openInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Open {url} in a browser'**
  String openInBrowser(String url);

  /// No description provided for @ourCommitments.
  ///
  /// In en, this message translates to:
  /// **'Our commitments'**
  String get ourCommitments;

  /// No description provided for @commitNoAds.
  ///
  /// In en, this message translates to:
  /// **'The transfer screen will never contain an advertisement.'**
  String get commitNoAds;

  /// No description provided for @commitNoAccount.
  ///
  /// In en, this message translates to:
  /// **'We will never require an account to transfer a file.'**
  String get commitNoAccount;

  /// No description provided for @commitNoTracking.
  ///
  /// In en, this message translates to:
  /// **'We will never track your location. Android 12 and older ask for it only to open a direct link, and Quickie never reads it.'**
  String get commitNoTracking;

  /// No description provided for @commitNoUpload.
  ///
  /// In en, this message translates to:
  /// **'We will never upload your files to a server you did not choose.'**
  String get commitNoUpload;

  /// No description provided for @commitNoSelling.
  ///
  /// In en, this message translates to:
  /// **'We will never sell, broker or share your data, and there is none to sell.'**
  String get commitNoSelling;

  /// No description provided for @commitChangelog.
  ///
  /// In en, this message translates to:
  /// **'If any of these change, the changelog says so before it ships.'**
  String get commitChangelog;

  /// No description provided for @privacyP2pTitle.
  ///
  /// In en, this message translates to:
  /// **'Files go phone to phone'**
  String get privacyP2pTitle;

  /// No description provided for @privacyP2pBody.
  ///
  /// In en, this message translates to:
  /// **'There is no upload, no relay and no cache. Files never touch a server.'**
  String get privacyP2pBody;

  /// No description provided for @privacyE2eTitle.
  ///
  /// In en, this message translates to:
  /// **'End-to-end encrypted'**
  String get privacyE2eTitle;

  /// No description provided for @privacyE2eBody.
  ///
  /// In en, this message translates to:
  /// **'Every transfer uses fresh X25519 keys and ChaCha20-Poly1305. Both screens show the same 4-digit code so you can check nobody is in between.'**
  String get privacyE2eBody;

  /// No description provided for @privacyCheckedTitle.
  ///
  /// In en, this message translates to:
  /// **'Checked on arrival'**
  String get privacyCheckedTitle;

  /// No description provided for @privacyCheckedBody.
  ///
  /// In en, this message translates to:
  /// **'Each file is verified with SHA-256. A file that does not match is fetched again, never handed over broken.'**
  String get privacyCheckedBody;

  /// No description provided for @privacyNoAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'No account, no tracking'**
  String get privacyNoAccountTitle;

  /// No description provided for @privacyNoAccountBody.
  ///
  /// In en, this message translates to:
  /// **'No email, no phone number, no analytics on your files. Your device identity is a key made on this phone.'**
  String get privacyNoAccountBody;

  /// No description provided for @privacyHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Your history stays here'**
  String get privacyHistoryTitle;

  /// No description provided for @privacyHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Transfer history and friends are stored on this phone only. Clear them any time.'**
  String get privacyHistoryBody;

  /// No description provided for @versionLine.
  ///
  /// In en, this message translates to:
  /// **'Version 1.0 · No ads. No account. No internet needed.'**
  String get versionLine;

  /// No description provided for @transferEngineNote.
  ///
  /// In en, this message translates to:
  /// **'The transfer engine (protocol, encryption, resume) is a separate open-source module in this app\'s source repository.'**
  String get transferEngineNote;

  /// No description provided for @noFriendsYet.
  ///
  /// In en, this message translates to:
  /// **'No friends yet. After a transfer, keep \"Save as a friend\" on and they will appear here.'**
  String get noFriendsYet;

  /// No description provided for @friendsExplain.
  ///
  /// In en, this message translates to:
  /// **'Friends can see this phone without you opening Receive. Files from them still ask first, unless you choose Always accept.'**
  String get friendsExplain;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @alwaysAccept.
  ///
  /// In en, this message translates to:
  /// **'Always accept'**
  String get alwaysAccept;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transfer;

  /// No description provided for @sendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get sendingTitle;

  /// No description provided for @receivingTitle.
  ///
  /// In en, this message translates to:
  /// **'Receiving'**
  String get receivingTitle;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @retryNow.
  ///
  /// In en, this message translates to:
  /// **'Retry now'**
  String get retryNow;

  /// No description provided for @addMore.
  ///
  /// In en, this message translates to:
  /// **'Add more'**
  String get addMore;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @cancelTransferQ.
  ///
  /// In en, this message translates to:
  /// **'Cancel transfer?'**
  String get cancelTransferQ;

  /// No description provided for @keepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get keepGoing;

  /// No description provided for @cancelTransfer.
  ///
  /// In en, this message translates to:
  /// **'Cancel transfer'**
  String get cancelTransfer;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @reconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting'**
  String get reconnecting;

  /// No description provided for @waiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get waiting;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get connecting;

  /// No description provided for @connectingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get connectingEllipsis;

  /// No description provided for @reconnectingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get reconnectingEllipsis;

  /// No description provided for @stopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get stopped;

  /// No description provided for @connectionLostSafe.
  ///
  /// In en, this message translates to:
  /// **'Connection lost. Your files are safe.'**
  String get connectionLostSafe;

  /// No description provided for @notSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get notSent;

  /// No description provided for @transferWasCancelled.
  ///
  /// In en, this message translates to:
  /// **'The transfer was cancelled.'**
  String get transferWasCancelled;

  /// No description provided for @checking.
  ///
  /// In en, this message translates to:
  /// **'Checking'**
  String get checking;

  /// No description provided for @filesCount.
  ///
  /// In en, this message translates to:
  /// **'Files ({count})'**
  String filesCount(int count);

  /// No description provided for @nDone.
  ///
  /// In en, this message translates to:
  /// **'{count} done'**
  String nDone(int count);

  /// No description provided for @nReceived.
  ///
  /// In en, this message translates to:
  /// **'{count} received'**
  String nReceived(int count);

  /// No description provided for @notVisibleSendFromHome.
  ///
  /// In en, this message translates to:
  /// **'{name} is not visible right now. Send again from Home.'**
  String notVisibleSendFromHome(String name);

  /// No description provided for @cancelSendExplain.
  ///
  /// In en, this message translates to:
  /// **'Files {name} already received stay on their phone.'**
  String cancelSendExplain(String name);

  /// No description provided for @cancelReceiveExplain.
  ///
  /// In en, this message translates to:
  /// **'Files already received stay in your Quickie folder.'**
  String get cancelReceiveExplain;

  /// No description provided for @pausedBy.
  ///
  /// In en, this message translates to:
  /// **'Paused by {name}'**
  String pausedBy(String name);

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @waitingForAccept.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to accept'**
  String waitingForAccept(String name);

  /// No description provided for @askThemToTapAccept.
  ///
  /// In en, this message translates to:
  /// **'Ask them to tap Accept.'**
  String get askThemToTapAccept;

  /// No description provided for @checkTheirCode.
  ///
  /// In en, this message translates to:
  /// **'Check their phone shows the code {code}.'**
  String checkTheirCode(String code);

  /// No description provided for @reconnectingExplain.
  ///
  /// In en, this message translates to:
  /// **'Quickie is reconnecting and will carry on from {size}. No need to start again.'**
  String reconnectingExplain(String size);

  /// No description provided for @filesArrivedOf.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} files arrived'**
  String filesArrivedOf(int count, int total);

  /// No description provided for @transferStopped.
  ///
  /// In en, this message translates to:
  /// **'Transfer stopped'**
  String get transferStopped;

  /// No description provided for @peerDeclined.
  ///
  /// In en, this message translates to:
  /// **'{name} declined.'**
  String peerDeclined(String name);

  /// No description provided for @sizeOf.
  ///
  /// In en, this message translates to:
  /// **'{transferred} of {size}'**
  String sizeOf(String transferred, String size);

  /// No description provided for @pausedPercent.
  ///
  /// In en, this message translates to:
  /// **'Paused {percent}%'**
  String pausedPercent(int percent);

  /// No description provided for @size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get size;

  /// No description provided for @speed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get speed;

  /// No description provided for @savedInDownloadQuickie.
  ///
  /// In en, this message translates to:
  /// **'Saved in Download/Quickie. Tap a file to open it.'**
  String get savedInDownloadQuickie;

  /// No description provided for @nextTimeConnectInstantly.
  ///
  /// In en, this message translates to:
  /// **'Next time you connect instantly.'**
  String get nextTimeConnectInstantly;

  /// No description provided for @sendMoreFiles.
  ///
  /// In en, this message translates to:
  /// **'Send more files'**
  String get sendMoreFiles;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backToHome;

  /// No description provided for @importContacts.
  ///
  /// In en, this message translates to:
  /// **'Import contacts'**
  String get importContacts;

  /// No description provided for @reinstallApps.
  ///
  /// In en, this message translates to:
  /// **'Reinstall apps'**
  String get reinstallApps;

  /// No description provided for @messageSent.
  ///
  /// In en, this message translates to:
  /// **'Message sent!'**
  String get messageSent;

  /// No description provided for @messageReceived.
  ///
  /// In en, this message translates to:
  /// **'Message received!'**
  String get messageReceived;

  /// No description provided for @transferComplete.
  ///
  /// In en, this message translates to:
  /// **'Transfer complete!'**
  String get transferComplete;

  /// No description provided for @toName.
  ///
  /// In en, this message translates to:
  /// **'To {name}'**
  String toName(String name);

  /// No description provided for @fromName.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String fromName(String name);

  /// No description provided for @filesSentToIn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file sent to {name} in {time}} other{{count} files sent to {name} in {time}}}'**
  String filesSentToIn(int count, String name, String time);

  /// No description provided for @filesReceivedFromIn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file received from {name} in {time}} other{{count} files received from {name} in {time}}}'**
  String filesReceivedFromIn(int count, String name, String time);

  /// No description provided for @savedAsFriend.
  ///
  /// In en, this message translates to:
  /// **'{name} is saved as a friend'**
  String savedAsFriend(String name);

  /// No description provided for @saveAsFriend.
  ///
  /// In en, this message translates to:
  /// **'Save {name} as a friend'**
  String saveAsFriend(String name);

  /// No description provided for @sendTo.
  ///
  /// In en, this message translates to:
  /// **'Send to'**
  String get sendTo;

  /// No description provided for @groupShareLower.
  ///
  /// In en, this message translates to:
  /// **'Group share'**
  String get groupShareLower;

  /// No description provided for @scanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get scanQr;

  /// No description provided for @messageWord.
  ///
  /// In en, this message translates to:
  /// **'message'**
  String get messageWord;

  /// No description provided for @searchingNearbyPhones.
  ///
  /// In en, this message translates to:
  /// **'Searching for nearby phones…'**
  String get searchingNearbyPhones;

  /// No description provided for @tapAPhoneToSend.
  ///
  /// In en, this message translates to:
  /// **'Tap a phone to send'**
  String get tapAPhoneToSend;

  /// No description provided for @nearbyPhonesCount.
  ///
  /// In en, this message translates to:
  /// **'Nearby phones ({count})'**
  String nearbyPhonesCount(int count);

  /// No description provided for @askFriendOpenReceive.
  ///
  /// In en, this message translates to:
  /// **'Ask your friend to open Quickie and tap Receive. Phones on the same Wi-Fi appear in a second or two; others appear over Bluetooth.'**
  String get askFriendOpenReceive;

  /// No description provided for @cantFindFriend.
  ///
  /// In en, this message translates to:
  /// **'Can\'t find your friend? '**
  String get cantFindFriend;

  /// No description provided for @getHelp.
  ///
  /// In en, this message translates to:
  /// **'Get help'**
  String get getHelp;

  /// No description provided for @friendBadge.
  ///
  /// In en, this message translates to:
  /// **'FRIEND'**
  String get friendBadge;

  /// No description provided for @orLetThemScan.
  ///
  /// In en, this message translates to:
  /// **'Or let them scan your code'**
  String get orLetThemScan;

  /// No description provided for @worksWithoutSameWifi.
  ///
  /// In en, this message translates to:
  /// **'Works even without the same Wi-Fi'**
  String get worksWithoutSameWifi;

  /// No description provided for @joiningGroupScan.
  ///
  /// In en, this message translates to:
  /// **'Joining a group? Scan its code'**
  String get joiningGroupScan;

  /// No description provided for @receiveFromIphoneOrPc.
  ///
  /// In en, this message translates to:
  /// **'Receive from iPhone or PC'**
  String get receiveFromIphoneOrPc;

  /// No description provided for @waitingForSender.
  ///
  /// In en, this message translates to:
  /// **'Waiting for sender…'**
  String get waitingForSender;

  /// No description provided for @askFriendTapSendAndPick.
  ///
  /// In en, this message translates to:
  /// **'Ask your friend to tap Send and pick {name}'**
  String askFriendTapSendAndPick(String name);

  /// No description provided for @notVisibleTapReceiveAgain.
  ///
  /// In en, this message translates to:
  /// **'Not visible. Go back and tap Receive again.'**
  String get notVisibleTapReceiveAgain;

  /// No description provided for @visibleFor.
  ///
  /// In en, this message translates to:
  /// **'Visible to nearby phones for {time}'**
  String visibleFor(String time);

  /// No description provided for @couldNotStartReceiving.
  ///
  /// In en, this message translates to:
  /// **'Could not start receiving: {error}'**
  String couldNotStartReceiving(String error);

  /// No description provided for @scanAQuickieCode.
  ///
  /// In en, this message translates to:
  /// **'Scan a Quickie code'**
  String get scanAQuickieCode;

  /// No description provided for @orTypeTheirCode.
  ///
  /// In en, this message translates to:
  /// **'Or type their code'**
  String get orTypeTheirCode;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @thatIsGroupCode.
  ///
  /// In en, this message translates to:
  /// **'That is a group code. Scan the new phone\'s Receive code.'**
  String get thatIsGroupCode;

  /// No description provided for @cameraOffTypeCode.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off. You can still type the code below.'**
  String get cameraOffTypeCode;

  /// No description provided for @typeCodeExplain.
  ///
  /// In en, this message translates to:
  /// **'The 6 letters and numbers under their QR code. Works when you are on the same Wi-Fi.'**
  String get typeCodeExplain;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @wantsToSendYou.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to send you'**
  String wantsToSendYou(String name);

  /// No description provided for @checkPhoneShowsSameCode.
  ///
  /// In en, this message translates to:
  /// **'Check {name}\'s phone shows the same code'**
  String checkPhoneShowsSameCode(String name);

  /// No description provided for @alwaysAcceptFrom.
  ///
  /// In en, this message translates to:
  /// **'Always accept files from {name}'**
  String alwaysAcceptFrom(String name);

  /// No description provided for @notEnoughSpace.
  ///
  /// In en, this message translates to:
  /// **'Not enough space: {size} free.'**
  String notEnoughSpace(String size);

  /// No description provided for @savesToQuickieFolder.
  ///
  /// In en, this message translates to:
  /// **'Saves to the Quickie folder'**
  String get savesToQuickieFolder;

  /// No description provided for @savesToQuickieFolderFree.
  ///
  /// In en, this message translates to:
  /// **'Saves to the Quickie folder · {size} free'**
  String savesToQuickieFolderFree(String size);

  /// No description provided for @peerCancelledTransfer.
  ///
  /// In en, this message translates to:
  /// **'{name} cancelled the transfer'**
  String peerCancelledTransfer(String name);

  /// No description provided for @messageTitle.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get messageTitle;

  /// No description provided for @messageCopied.
  ///
  /// In en, this message translates to:
  /// **'Message copied'**
  String get messageCopied;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @noAppForLink.
  ///
  /// In en, this message translates to:
  /// **'No app here can open this link'**
  String get noAppForLink;

  /// No description provided for @openLink.
  ///
  /// In en, this message translates to:
  /// **'Open link'**
  String get openLink;

  /// No description provided for @computerWord.
  ///
  /// In en, this message translates to:
  /// **'computer'**
  String get computerWord;

  /// No description provided for @needsNearbyForDirectLink.
  ///
  /// In en, this message translates to:
  /// **'Quickie needs the Nearby devices permission to start a direct link.'**
  String get needsNearbyForDirectLink;

  /// No description provided for @sendToIphone.
  ///
  /// In en, this message translates to:
  /// **'Send to iPhone'**
  String get sendToIphone;

  /// No description provided for @sendFilesToAnyIphone.
  ///
  /// In en, this message translates to:
  /// **'Send files to any iPhone'**
  String get sendFilesToAnyIphone;

  /// No description provided for @sendFilesToAnyComputer.
  ///
  /// In en, this message translates to:
  /// **'Send files to any computer'**
  String get sendFilesToAnyComputer;

  /// No description provided for @noAppToInstallIphone.
  ///
  /// In en, this message translates to:
  /// **'No app to install. Works in Safari on any iPhone or iPad.'**
  String get noAppToInstallIphone;

  /// No description provided for @noAppToInstallPc.
  ///
  /// In en, this message translates to:
  /// **'No app to install. Works in any browser on Windows, Mac or iPhone.'**
  String get noAppToInstallPc;

  /// No description provided for @couldNotStart.
  ///
  /// In en, this message translates to:
  /// **'Could not start: {error}'**
  String couldNotStart(String error);

  /// No description provided for @browserConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected · the browser can now send and save files'**
  String get browserConnected;

  /// No description provided for @waitingForDeviceToConnect.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the {device} to connect…'**
  String waitingForDeviceToConnect(String device);

  /// No description provided for @sharingFiles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Sharing 1 file} other{Sharing {count} files}}'**
  String sharingFiles(int count);

  /// No description provided for @nSaved.
  ///
  /// In en, this message translates to:
  /// **'{count} saved'**
  String nSaved(int count);

  /// No description provided for @receivedFromBrowser.
  ///
  /// In en, this message translates to:
  /// **'Received from the browser'**
  String get receivedFromBrowser;

  /// No description provided for @changeFilesToShare.
  ///
  /// In en, this message translates to:
  /// **'Change files to share'**
  String get changeFilesToShare;

  /// No description provided for @chooseFilesToShare.
  ///
  /// In en, this message translates to:
  /// **'Choose files to share'**
  String get chooseFilesToShare;

  /// No description provided for @connectDeviceToWifi.
  ///
  /// In en, this message translates to:
  /// **'Connect the {device} to your Wi-Fi'**
  String connectDeviceToWifi(String device);

  /// No description provided for @noSharedWifiJoin.
  ///
  /// In en, this message translates to:
  /// **'No shared Wi-Fi? Join '**
  String get noSharedWifiJoin;

  /// No description provided for @passwordInline.
  ///
  /// In en, this message translates to:
  /// **', password '**
  String get passwordInline;

  /// No description provided for @scanWithCameraToJoin.
  ///
  /// In en, this message translates to:
  /// **'Scan with the {device} camera to join'**
  String scanWithCameraToJoin(String device);

  /// No description provided for @noSharedWifiStartDirectLink.
  ///
  /// In en, this message translates to:
  /// **'No shared Wi-Fi? Start a direct link'**
  String get noSharedWifiStartDirectLink;

  /// No description provided for @connectToWifiFirst.
  ///
  /// In en, this message translates to:
  /// **'Connect to Wi-Fi first'**
  String get connectToWifiFirst;

  /// No description provided for @addressCopied.
  ///
  /// In en, this message translates to:
  /// **'Address copied'**
  String get addressCopied;

  /// No description provided for @ifThatDoesNotOpen.
  ///
  /// In en, this message translates to:
  /// **'If that does not open, try {addresses}'**
  String ifThatDoesNotOpen(String addresses);

  /// No description provided for @orScanWithCameraToOpen.
  ///
  /// In en, this message translates to:
  /// **'Or scan with the {device} camera to open it'**
  String orScanWithCameraToOpen(String device);

  /// No description provided for @dragAndDropFiles.
  ///
  /// In en, this message translates to:
  /// **'Drag and drop files to share'**
  String get dragAndDropFiles;

  /// No description provided for @openThisAddress.
  ///
  /// In en, this message translates to:
  /// **'Open this address in the browser'**
  String get openThisAddress;

  /// No description provided for @computerName.
  ///
  /// In en, this message translates to:
  /// **'Computer'**
  String get computerName;

  /// No description provided for @transferringFiles.
  ///
  /// In en, this message translates to:
  /// **'Transferring files'**
  String get transferringFiles;

  /// No description provided for @couldNotJoinDirectLink.
  ///
  /// In en, this message translates to:
  /// **'Could not join {name}\'s direct link. Try joining {ssid} in Wi-Fi settings.'**
  String couldNotJoinDirectLink(String name, String ssid);

  /// No description provided for @noPhoneWithCode.
  ///
  /// In en, this message translates to:
  /// **'No phone with that code nearby. Both phones need the same Wi-Fi to use a code; otherwise scan the QR code.'**
  String get noPhoneWithCode;

  /// No description provided for @pickFileOrMessage.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one file or write a message'**
  String get pickFileOrMessage;

  /// No description provided for @notAQuickieCode.
  ///
  /// In en, this message translates to:
  /// **'This is not a Quickie code'**
  String get notAQuickieCode;

  /// No description provided for @codesHaveSix.
  ///
  /// In en, this message translates to:
  /// **'Codes have 6 letters and numbers'**
  String get codesHaveSix;

  /// No description provided for @filesAndAMessage.
  ///
  /// In en, this message translates to:
  /// **'{files} and a message'**
  String filesAndAMessage(String files);

  /// No description provided for @quickTools.
  ///
  /// In en, this message translates to:
  /// **'Quick tools'**
  String get quickTools;

  /// No description provided for @notNearbyAskReceive.
  ///
  /// In en, this message translates to:
  /// **'{name} is not nearby. Ask them to open Quickie and tap Receive.'**
  String notNearbyAskReceive(String name);

  /// No description provided for @joinTheirHotspot.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s hotspot is on. Join it in your Wi-Fi settings, then send again.'**
  String joinTheirHotspot(String name);

  /// No description provided for @phoneHotspotOnReceive.
  ///
  /// In en, this message translates to:
  /// **'Your hotspot is on. Your friend can join it in their Wi-Fi settings, then you\'ll appear on their Send screen.'**
  String get phoneHotspotOnReceive;

  /// No description provided for @phoneHotspotOnGroup.
  ///
  /// In en, this message translates to:
  /// **'Your hotspot is already on. Ask everyone to join it in their Wi-Fi settings; then they can scan the code or type it.'**
  String get phoneHotspotOnGroup;

  /// No description provided for @phoneHotspotOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Your hotspot is already on. Connect the computer to it, then open the address below.'**
  String get phoneHotspotOnWeb;

  /// No description provided for @errClosed.
  ///
  /// In en, this message translates to:
  /// **'The other phone closed the connection'**
  String get errClosed;

  /// No description provided for @errWrongPhone.
  ///
  /// In en, this message translates to:
  /// **'This is not the phone you picked'**
  String get errWrongPhone;

  /// No description provided for @errNoCode.
  ///
  /// In en, this message translates to:
  /// **'That code is no longer active. Ask for the current one.'**
  String get errNoCode;

  /// No description provided for @errNotQuickie.
  ///
  /// In en, this message translates to:
  /// **'That is not a Quickie phone'**
  String get errNotQuickie;

  /// No description provided for @errOldVersion.
  ///
  /// In en, this message translates to:
  /// **'The other phone needs to update Quickie'**
  String get errOldVersion;

  /// No description provided for @errGroupUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the group'**
  String get errGroupUnreachable;

  /// No description provided for @errSenderCancelled.
  ///
  /// In en, this message translates to:
  /// **'The sender cancelled'**
  String get errSenderCancelled;

  /// No description provided for @errConnectionLost.
  ///
  /// In en, this message translates to:
  /// **'Connection lost'**
  String get errConnectionLost;

  /// No description provided for @errYouCancelled.
  ///
  /// In en, this message translates to:
  /// **'You cancelled'**
  String get errYouCancelled;

  /// No description provided for @errNoAddress.
  ///
  /// In en, this message translates to:
  /// **'Could not find the other phone on this network'**
  String get errNoAddress;

  /// No description provided for @errOtherCancelled.
  ///
  /// In en, this message translates to:
  /// **'The other phone cancelled'**
  String get errOtherCancelled;

  /// No description provided for @errNotVisible.
  ///
  /// In en, this message translates to:
  /// **'The other phone is not visible. Ask them to tap Receive.'**
  String get errNotVisible;

  /// No description provided for @errNoSpace.
  ///
  /// In en, this message translates to:
  /// **'The other phone does not have enough space'**
  String get errNoSpace;

  /// No description provided for @errDeclined.
  ///
  /// In en, this message translates to:
  /// **'The other phone declined'**
  String get errDeclined;

  /// No description provided for @errNotReceiving.
  ///
  /// In en, this message translates to:
  /// **'The other phone is not receiving right now'**
  String get errNotReceiving;

  /// No description provided for @errUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the other phone'**
  String get errUnreachable;

  /// No description provided for @errTimeout.
  ///
  /// In en, this message translates to:
  /// **'The other phone did not answer in time'**
  String get errTimeout;

  /// No description provided for @errNotVerified.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file could not be verified} other{{count} files could not be verified}}'**
  String errNotVerified(int count);

  /// No description provided for @errConnectionProblem.
  ///
  /// In en, this message translates to:
  /// **'Connection problem: {detail}'**
  String errConnectionProblem(String detail);

  /// No description provided for @errCouldNotRead.
  ///
  /// In en, this message translates to:
  /// **'Could not read {what}'**
  String errCouldNotRead(String what);

  /// No description provided for @errSomethingWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {detail}'**
  String errSomethingWrong(String detail);

  /// No description provided for @joinHotspotExplain.
  ///
  /// In en, this message translates to:
  /// **'On the {device}, join this phone\'s Wi-Fi: scan the code with the camera, or type the name and password below in Wi-Fi settings.'**
  String joinHotspotExplain(String device);

  /// No description provided for @wifiNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi name'**
  String get wifiNameLabel;

  /// No description provided for @wifiPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get wifiPasswordLabel;

  /// No description provided for @copiedValue.
  ///
  /// In en, this message translates to:
  /// **'{label} copied'**
  String copiedValue(String label);

  /// No description provided for @shareQuickie.
  ///
  /// In en, this message translates to:
  /// **'Share Quickie'**
  String get shareQuickie;

  /// No description provided for @otherPhoneWord.
  ///
  /// In en, this message translates to:
  /// **'other phone'**
  String get otherPhoneWord;

  /// No description provided for @inviteHeading.
  ///
  /// In en, this message translates to:
  /// **'Send Quickie to a phone that doesn\'t have it'**
  String get inviteHeading;

  /// No description provided for @inviteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No internet or Play Store needed: the other phone downloads Quickie from this phone and installs it.'**
  String get inviteSubtitle;

  /// No description provided for @inviteInstallStep.
  ///
  /// In en, this message translates to:
  /// **'Tap Save, then open the downloaded file to install. Android may ask to allow installs from the browser.'**
  String get inviteInstallStep;

  /// No description provided for @inviteSplitInstall.
  ///
  /// In en, this message translates to:
  /// **'This copy of Quickie can\'t be passed on (it was installed in parts). Ask them to get Quickie from the Play Store.'**
  String get inviteSplitInstall;

  /// No description provided for @shareQuickieHint.
  ///
  /// In en, this message translates to:
  /// **'Friend doesn\'t have Quickie? Share it'**
  String get shareQuickieHint;

  /// No description provided for @saveDownload.
  ///
  /// In en, this message translates to:
  /// **'Download folder'**
  String get saveDownload;

  /// No description provided for @saveDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents folder'**
  String get saveDocuments;

  /// No description provided for @saveSdCard.
  ///
  /// In en, this message translates to:
  /// **'SD card'**
  String get saveSdCard;

  /// No description provided for @sdCardNote.
  ///
  /// In en, this message translates to:
  /// **'Kept in Quickie\'s folder on the card; removed if Quickie is uninstalled.'**
  String get sdCardNote;

  /// No description provided for @saveLocationSubfolders.
  ///
  /// In en, this message translates to:
  /// **'Photos, videos, music and other files each get their own folder inside, and folders you receive keep their structure.'**
  String get saveLocationSubfolders;

  /// No description provided for @savingNowIn.
  ///
  /// In en, this message translates to:
  /// **'Saving now in {path}'**
  String savingNowIn(String path);

  /// No description provided for @showWifiNameAndPassword.
  ///
  /// In en, this message translates to:
  /// **'Can\'t scan? Show Wi-Fi name and password'**
  String get showWifiNameAndPassword;

  /// No description provided for @joinByHandTitle.
  ///
  /// In en, this message translates to:
  /// **'Join this phone\'s Wi-Fi'**
  String get joinByHandTitle;

  /// No description provided for @joinByHandExplain.
  ///
  /// In en, this message translates to:
  /// **'On the other phone, open Wi-Fi settings, pick this network and type the password. Then open Quickie and tap Send: this phone appears.'**
  String get joinByHandExplain;

  /// No description provided for @highSpeedMode.
  ///
  /// In en, this message translates to:
  /// **'High-speed mode'**
  String get highSpeedMode;

  /// No description provided for @highSpeedModeHint.
  ///
  /// In en, this message translates to:
  /// **'5 GHz Wi-Fi Direct'**
  String get highSpeedModeHint;

  /// No description provided for @soundWhenDone.
  ///
  /// In en, this message translates to:
  /// **'Sound when done'**
  String get soundWhenDone;

  /// No description provided for @bluetoothSpeedTip.
  ///
  /// In en, this message translates to:
  /// **'Tip: turning Bluetooth off can make the transfer faster.'**
  String get bluetoothSpeedTip;

  /// No description provided for @turnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get turnOff;

  /// No description provided for @hotspotOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening hotspot…'**
  String get hotspotOpening;

  /// No description provided for @hotspotOn.
  ///
  /// In en, this message translates to:
  /// **'Hotspot on'**
  String get hotspotOn;

  /// No description provided for @hotspotOff.
  ///
  /// In en, this message translates to:
  /// **'Hotspot is off'**
  String get hotspotOff;

  /// No description provided for @hotspotNeedsLocation.
  ///
  /// In en, this message translates to:
  /// **'Android needs Location on to open the hotspot.'**
  String get hotspotNeedsLocation;

  /// No description provided for @hotspotNeedsPermission.
  ///
  /// In en, this message translates to:
  /// **'Allow Quickie to open the hotspot.'**
  String get hotspotNeedsPermission;

  /// No description provided for @hotspotOtherOn.
  ///
  /// In en, this message translates to:
  /// **'Another hotspot is on. Turn it off, then try again.'**
  String get hotspotOtherOn;

  /// No description provided for @hotspotBlocked.
  ///
  /// In en, this message translates to:
  /// **'Hotspots are blocked on this phone.'**
  String get hotspotBlocked;

  /// No description provided for @hotspotNoChannel.
  ///
  /// In en, this message translates to:
  /// **'No free Wi-Fi channel right now. Try again.'**
  String get hotspotNoChannel;

  /// No description provided for @hotspotUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This phone can\'t open a hotspot. Use the same Wi-Fi instead.'**
  String get hotspotUnsupported;

  /// No description provided for @hotspotFailed.
  ///
  /// In en, this message translates to:
  /// **'The hotspot didn\'t open. Try again.'**
  String get hotspotFailed;

  /// No description provided for @show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get show;

  /// No description provided for @turnOnToConnect.
  ///
  /// In en, this message translates to:
  /// **'Turn these on to connect'**
  String get turnOnToConnect;

  /// No description provided for @turnOnReceiveExplain.
  ///
  /// In en, this message translates to:
  /// **'So the other phone can find you and join your hotspot.'**
  String get turnOnReceiveExplain;

  /// No description provided for @turnOnSendExplain.
  ///
  /// In en, this message translates to:
  /// **'So Quickie can find phones nearby and join them.'**
  String get turnOnSendExplain;

  /// No description provided for @locationAccess.
  ///
  /// In en, this message translates to:
  /// **'Location access'**
  String get locationAccess;

  /// No description provided for @locationForHotspotExplain.
  ///
  /// In en, this message translates to:
  /// **'Android needs it to open a hotspot. Quickie never reads where you are.'**
  String get locationForHotspotExplain;

  /// No description provided for @locationForScanExplain.
  ///
  /// In en, this message translates to:
  /// **'Android needs it to find phones over Bluetooth. Quickie never reads where you are.'**
  String get locationForScanExplain;

  /// No description provided for @locationSwitchExplain.
  ///
  /// In en, this message translates to:
  /// **'Switch Location on. You can turn it off again afterwards.'**
  String get locationSwitchExplain;

  /// No description provided for @wifiToJoinExplain.
  ///
  /// In en, this message translates to:
  /// **'Needed to join the other phone\'s hotspot'**
  String get wifiToJoinExplain;

  /// No description provided for @turnOnAll.
  ///
  /// In en, this message translates to:
  /// **'Turn on all'**
  String get turnOnAll;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @permissionsExplainMany.
  ///
  /// In en, this message translates to:
  /// **'Quickie needs these permissions to find phones nearby and send your files.'**
  String get permissionsExplainMany;

  /// No description provided for @hotspotStopped.
  ///
  /// In en, this message translates to:
  /// **'The hotspot was closed. Try again.'**
  String get hotspotStopped;

  /// No description provided for @receivedAppsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap Install. Android asks you to confirm before anything is installed.'**
  String get receivedAppsHint;

  /// No description provided for @joiningHotspotTitle.
  ///
  /// In en, this message translates to:
  /// **'Joining {name}\'s hotspot'**
  String joiningHotspotTitle(String name);

  /// No description provided for @joiningHotspotBody.
  ///
  /// In en, this message translates to:
  /// **'If Android asks to connect to it, tap Connect.'**
  String get joiningHotspotBody;

  /// No description provided for @hotspotWifiOn.
  ///
  /// In en, this message translates to:
  /// **'This phone can\'t run a hotspot while it\'s on Wi-Fi. Turn Wi-Fi off to receive.'**
  String get hotspotWifiOn;

  /// No description provided for @turnOffWifi.
  ///
  /// In en, this message translates to:
  /// **'Turn off Wi-Fi'**
  String get turnOffWifi;

  /// No description provided for @install.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get install;

  /// No description provided for @appInstalled.
  ///
  /// In en, this message translates to:
  /// **'{name} installed'**
  String appInstalled(String name);

  /// No description provided for @allowInstallApps.
  ///
  /// In en, this message translates to:
  /// **'Turn on \"Allow from this source\" for Quickie, then tap Install again.'**
  String get allowInstallApps;

  /// No description provided for @couldNotInstallApp.
  ///
  /// In en, this message translates to:
  /// **'Could not install {name}: {reason}'**
  String couldNotInstallApp(String name, String reason);

  /// No description provided for @moreAppsInHistory.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more app in History} other{{count} more apps in History}}'**
  String moreAppsInHistory(int count);

  /// No description provided for @phoneStorage.
  ///
  /// In en, this message translates to:
  /// **'Phone storage'**
  String get phoneStorage;

  /// No description provided for @phoneStorageHint.
  ///
  /// In en, this message translates to:
  /// **'Browse every folder'**
  String get phoneStorageHint;

  /// No description provided for @internalStorage.
  ///
  /// In en, this message translates to:
  /// **'Internal storage'**
  String get internalStorage;

  /// No description provided for @folderEmpty.
  ///
  /// In en, this message translates to:
  /// **'This folder is empty'**
  String get folderEmpty;

  /// No description provided for @addSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add 1 item} other{Add {count} items}}'**
  String addSelected(int count);

  /// No description provided for @allowAllFilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow access to all files'**
  String get allowAllFilesTitle;

  /// No description provided for @allowAllFilesExplain.
  ///
  /// In en, this message translates to:
  /// **'To browse your phone\'s folders and send any file, turn on \"Allow access to manage all files\" for Quickie on the next screen. Quickie only reads the files you choose to send.'**
  String get allowAllFilesExplain;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'bn',
    'en',
    'hi',
    'id',
    'pt',
    'ur',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'id':
      return AppLocalizationsId();
    case 'pt':
      return AppLocalizationsPt();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
