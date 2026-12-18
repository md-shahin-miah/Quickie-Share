// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get calculating => 'Menghitung…';

  @override
  String get almostDone => 'Hampir selesai';

  @override
  String aboutSecondsLeft(int seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    return 'Sekitar $secondsString detik lagi';
  }

  @override
  String aboutMinutesLeft(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'Sekitar $minutesString menit lagi';
  }

  @override
  String aboutHoursMinutesLeft(int hours, int minutes) {
    final intl.NumberFormat hoursNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String hoursString = hoursNumberFormat.format(hours);
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'Sekitar $hoursString jam $minutesString menit lagi';
  }

  @override
  String durationSeconds(int seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$secondsString detik',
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

    return '$minutesString mnt $secondsString dtk';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    final intl.NumberFormat hoursNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String hoursString = hoursNumberFormat.format(hours);
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$hoursString jam $minutesString mnt';
  }

  @override
  String get justNow => 'Baru saja';

  @override
  String minutesAgo(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$minutesString mnt lalu';
  }

  @override
  String get yesterday => 'Kemarin';

  @override
  String get today => 'Hari ini';

  @override
  String nPhotos(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString foto',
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
      other: '$countString video',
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
      other: '$countString lagu',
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
      other: '$countString file',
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
      other: '$countString file lain',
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
      other: '$countString orang',
    );
    return '$_temp0';
  }

  @override
  String get listSeparator => ', ';

  @override
  String get language => 'Bahasa';

  @override
  String get connectionHelp => 'Bantuan koneksi';

  @override
  String get letsGetYouConnected => 'Ayo sambungkan';

  @override
  String get wifi => 'Wi-Fi';

  @override
  String get on => 'Aktif';

  @override
  String get turnOn => 'Aktifkan';

  @override
  String get bluetooth => 'Bluetooth';

  @override
  String get helpsPhonesFindEachOther => 'Membantu ponsel saling menemukan';

  @override
  String get nearbyDevicesAccess => 'Akses perangkat sekitar';

  @override
  String get notNeeded => 'Tidak perlu';

  @override
  String get allowed => 'Diizinkan';

  @override
  String get allow => 'Izinkan';

  @override
  String get location => 'Lokasi';

  @override
  String get quickTips => 'Tips singkat';

  @override
  String get tipFriendTapsReceive =>
      'Teman Anda perlu membuka Quickie dan mengetuk ‘Terima’.';

  @override
  String get tipKeepClose => 'Jaga kedua ponsel dalam jarak sekitar 10 meter.';

  @override
  String get searchAgain => 'Cari lagi';

  @override
  String get fix => 'Perbaiki';

  @override
  String get checkingYourPhone => 'Memeriksa ponsel Anda…';

  @override
  String get checkedAllGood =>
      'Kami sudah memeriksa ponsel Anda. Semuanya sudah benar.';

  @override
  String checkedProblems(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Kami sudah memeriksa ponsel Anda. Ada $countString hal yang perlu diperbaiki.',
      one: 'Kami sudah memeriksa ponsel Anda. Ada satu hal yang perlu diperbaiki.',
    );
    return '$_temp0';
  }

  @override
  String get connectWithQrInstead => 'Sambungkan dengan kode QR saja';

  @override
  String get tipNotSameWifi =>
      'Tidak di Wi-Fi yang sama? Biarkan Bluetooth aktif, atau pindai kode di layar ‘Terima’ mereka.';

  @override
  String get kindDocuments => 'Dokumen';

  @override
  String get kindEbooks => 'eBook';

  @override
  String get kindArchives => 'Arsip';

  @override
  String get kindApks => 'File APK';

  @override
  String get kindApksHint => 'File instalasi yang Anda unduh';

  @override
  String get kindAll => 'Semua file';

  @override
  String get kindAllHint => 'Apa saja di penyimpanan ponsel Anda';

  @override
  String get closeSearch => 'Tutup pencarian';

  @override
  String get search => 'Cari';

  @override
  String get searchByName => 'Cari berdasarkan nama';

  @override
  String get done => 'Selesai';

  @override
  String get send => 'Kirim';

  @override
  String get noPhotosOnPhone => 'Tidak ada foto di ponsel ini';

  @override
  String get noVideosOnPhone => 'Tidak ada video di ponsel ini';

  @override
  String get deselectAll => 'Batalkan semua';

  @override
  String get selectAll => 'Pilih semua';

  @override
  String get noMusicOnPhone => 'Tidak ada musik di ponsel ini';

  @override
  String get song => 'Lagu';

  @override
  String get wholeFolder => 'Seluruh folder';

  @override
  String get keepsStructure => 'Struktur, nama, dan tanggalnya tetap';

  @override
  String get pickedFiles => 'File yang dipilih';

  @override
  String get noAppsToSend => 'Tidak ada aplikasi untuk dikirim';

  @override
  String get allowAccess => 'Izinkan akses';

  @override
  String get noContactsOnPhone => 'Tidak ada kontak di ponsel ini';

  @override
  String get noName => 'Tanpa nama';

  @override
  String get adding => 'Menambahkan…';

  @override
  String get aMessage => 'Sebuah pesan';

  @override
  String get nothingToPaste => 'Tidak ada yang bisa ditempel';

  @override
  String get messageHint => 'Ketik atau tempel pesan, tautan, atau sandi Wi-Fi';

  @override
  String get paste => 'Tempel';

  @override
  String get clear => 'Hapus';

  @override
  String get tabPhotos => 'Foto';

  @override
  String get tabVideos => 'Video';

  @override
  String get tabApps => 'Aplikasi';

  @override
  String get tabMusic => 'Musik';

  @override
  String get tabContacts => 'Kontak';

  @override
  String get tabFiles => 'File';

  @override
  String get tabText => 'Teks';

  @override
  String sendToName(String name) {
    return 'Kirim ke $name';
  }

  @override
  String get selectFiles => 'Pilih file';

  @override
  String nothingMatches(String query) {
    return 'Tidak ada yang cocok dengan \"$query\"';
  }

  @override
  String addedFiles(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString file ditambahkan',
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
      other: '$countString file ditambahkan beserta foldernya',
    );
    return '$_temp0';
  }

  @override
  String get appsAreSentAsApk =>
      'Aplikasi dikirim sebagai file instalasi (APK). Beberapa aplikasi dari Play terdiri dari beberapa bagian; Quickie mengirim semuanya dalam satu folder.';

  @override
  String get allowAccessToContacts => 'Izinkan akses ke kontak';

  @override
  String get contactsAccessExplain =>
      'Quickie membaca kontak Anda hanya untuk menampilkannya di sini. Kontak yang Anda centang dikirim sebagai satu file kontak, langsung ke ponsel lain.';

  @override
  String get sentAsOneContactFile => 'Dikirim sebagai satu file kontak';

  @override
  String nTickedSentAsOneContactFile(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString dicentang, dikirim sebagai satu file kontak';
  }

  @override
  String get allowAccessToPhotos => 'Izinkan akses ke foto';

  @override
  String get photosAccessExplain =>
      'Quickie hanya membaca foto dan video yang Anda pilih untuk dikirim.';

  @override
  String get nothingSelected => 'Belum ada yang dipilih';

  @override
  String nSelected(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString dipilih';
  }

  @override
  String sizeAndAMessage(String size) {
    return '$size dan sebuah pesan';
  }

  @override
  String sizeInTotal(String size) {
    return 'Total $size';
  }

  @override
  String get messageEncryptedExplain =>
      'Dikirim dengan enkripsi end-to-end, bersama file yang Anda pilih. Ponsel lain bisa menyalinnya atau membuka tautan dengan sekali ketuk.';

  @override
  String get directLinkNotAvailable =>
      'Koneksi langsung tidak tersedia di ponsel ini';

  @override
  String get pickAtLeastOneFile => 'Pilih setidaknya satu file';

  @override
  String get nobodyJoinedYet => 'Belum ada yang bergabung';

  @override
  String couldNotJoinGroup(String error) {
    return 'Tidak bisa bergabung ke grup: $error';
  }

  @override
  String get groupShare => 'Berbagi Grup';

  @override
  String get leaveGroup => 'Keluar grup';

  @override
  String get back => 'Kembali';

  @override
  String get joiningTheGroup => 'Bergabung ke grup…';

  @override
  String get connectingSecurely => 'Menyambung dengan aman.';

  @override
  String youAreInGroup(String name) {
    return 'Anda ada di grup $name';
  }

  @override
  String keepQuickieOpenGroup(String name) {
    return 'Biarkan Quickie terbuka. File akan tiba saat $name mengetuk ‘Kirim’.';
  }

  @override
  String get receiving => 'Menerima…';

  @override
  String get couldNotJoin => 'Tidak bisa bergabung';

  @override
  String get somethingWentWrong => 'Terjadi kesalahan.';

  @override
  String get groupWasClosed => 'Grup ditutup';

  @override
  String hostStoppedGroup(String name) {
    return '$name menghentikan grup sebelum mengirim.';
  }

  @override
  String get theHost => 'Tuan rumah';

  @override
  String get upTo8People => 'Hingga 8 orang';

  @override
  String get joining => 'Bergabung…';

  @override
  String get invite => 'Undang';

  @override
  String get failed => 'Gagal';

  @override
  String get declined => 'Ditolak';

  @override
  String get cancelled => 'Dibatalkan';

  @override
  String get sending => 'Mengirim…';

  @override
  String get chooseFiles => 'Pilih file';

  @override
  String get waitingForPeopleToJoin => 'Menunggu orang bergabung';

  @override
  String get inviteToYourGroup => 'Undang ke grup Anda';

  @override
  String get inviteToGroupExplain =>
      'Di ponsel mereka: buka Quickie, ketuk ‘Terima’, lalu \"Bergabung ke grup? Pindai kodenya\". Di Wi-Fi yang sama, mereka bisa mengetik kodenya.';

  @override
  String get differentWifiStartDirectLink =>
      'Wi-Fi berbeda? Mulai koneksi langsung';

  @override
  String get friendsTapReceiveAndScan =>
      'Teman mengetuk ‘Terima’ lalu memindai, atau memasukkan kode';

  @override
  String directLinkName(String name) {
    return 'Koneksi langsung: $name';
  }

  @override
  String joinedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Bergabung ($countString)';
  }

  @override
  String get everyoneGetsFilesAtOnce =>
      'Semua orang menerima file bersamaan. Tidak ada yang mengantre.';

  @override
  String get sendingToEveryone => 'Mengirim ke semua orang';

  @override
  String sendToNPeople(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kirim ke $countString orang',
    );
    return '$_temp0';
  }

  @override
  String get history => 'Riwayat';

  @override
  String get clearAll => 'Hapus semua';

  @override
  String get all => 'Semua';

  @override
  String get sent => 'Terkirim';

  @override
  String get received => 'Diterima';

  @override
  String get nothingHereYet => 'Belum ada apa-apa';

  @override
  String get clearHistoryQ => 'Hapus riwayat?';

  @override
  String get clearHistoryExplain =>
      'Ini menghapus daftar di ponsel ini. File Anda tidak dihapus.';

  @override
  String get keep => 'Simpan';

  @override
  String get sendAgain => 'Kirim lagi';

  @override
  String get earlier => 'Sebelumnya';

  @override
  String sentToName(String name) {
    return 'Dikirim ke $name';
  }

  @override
  String receivedFromName(String name) {
    return 'Diterima dari $name';
  }

  @override
  String get historyEmptyExplain =>
      'Transfer yang Anda kirim dan terima tercantum di sini, hanya di ponsel ini.';

  @override
  String get filesNoLongerOnPhone => 'File ini sudah tidak ada di ponsel ini.';

  @override
  String nFailed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString gagal';
  }

  @override
  String get home => 'Beranda';

  @override
  String get settings => 'Setelan';

  @override
  String get receive => 'Terima';

  @override
  String get friends => 'Teman';

  @override
  String get tapToSendInOneStep => 'Ketuk untuk kirim sekali langkah';

  @override
  String get recentTransfers => 'Transfer terbaru';

  @override
  String get seeAll => 'Lihat semua';

  @override
  String get scanTheirCode => 'Pindai kode mereka';

  @override
  String get showMyCode => 'Tampilkan kode saya';

  @override
  String get phoneClone => 'Kloning Ponsel';

  @override
  String get shareToPc => 'Bagikan ke PC';

  @override
  String get toIphone => 'Ke iPhone';

  @override
  String get add => 'Tambah';

  @override
  String deviceReadyToShare(String device) {
    return '$device · Siap berbagi';
  }

  @override
  String get yourTransfersShowHere => 'Transfer Anda akan muncul di sini.';

  @override
  String get addAFriend => 'Tambah teman';

  @override
  String get addFriendExplain =>
      'Kirim atau terima sekali, lalu biarkan \"Simpan sebagai teman\" aktif. Lain kali Anda bisa mengirim dengan sekali ketuk, dan mereka bisa menemukan Anda tanpa membuka ‘Terima’.';

  @override
  String get friendsYouSaveAppearHere =>
      'Teman yang Anda simpan muncul di sini, sekali ketuk untuk kirim.';

  @override
  String get getStarted => 'Mulai';

  @override
  String get freeForeverNoSignup => 'Gratis selamanya · Tanpa daftar';

  @override
  String get shareFilesInAFlash => 'Berbagi file secepat kilat';

  @override
  String get welcomeTagline =>
      'Kirim foto, video, dan file besar ke ponsel di sekitar. Tanpa internet atau data seluler.';

  @override
  String get superFast => 'Super cepat';

  @override
  String get noInternet => 'Tanpa internet';

  @override
  String get noAds => 'Tanpa iklan';

  @override
  String get editYourProfile => 'Ubah profil Anda';

  @override
  String get setUpYourProfile => 'Atur profil Anda';

  @override
  String get friendsSeeThis =>
      'Teman melihat ini saat Anda berbagi dengan mereka.';

  @override
  String get pickAColour => 'Pilih warna';

  @override
  String get yourName => 'Nama Anda';

  @override
  String get save => 'Simpan';

  @override
  String get continueLabel => 'Lanjut';

  @override
  String get shownAs => 'Ditampilkan sebagai ';

  @override
  String get nearbyDevices => 'Perangkat sekitar';

  @override
  String get nearbyDevicesExplain =>
      'Temukan dan sambungkan ke ponsel di sekitar Anda';

  @override
  String get photosAndFiles => 'Foto dan file';

  @override
  String get photosAndFilesExplain => 'Agar Anda bisa memilih apa yang dikirim';

  @override
  String get allowAndContinue => 'Izinkan dan lanjutkan';

  @override
  String get maybeLater => 'Nanti saja';

  @override
  String get allowAccessToShare => 'Izinkan akses untuk berbagi';

  @override
  String get permissionsExplain =>
      'Quickie butuh dua izin untuk menemukan ponsel di sekitar dan mengirim file Anda.';

  @override
  String get privacyPromise =>
      'Quickie tidak pernah melacak lokasi Anda atau mengumpulkan data Anda. File hanya dikirim ke ponsel yang Anda pilih.';

  @override
  String stepOf(int step, int total) {
    final intl.NumberFormat stepNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String stepString = stepNumberFormat.format(step);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$stepString dari $totalString';
  }

  @override
  String get oldPhone => 'Ponsel lama';

  @override
  String get connected => 'Tersambung';

  @override
  String get chooseNewPhone => 'Pilih ponsel baru';

  @override
  String get newPhone => 'Ponsel baru';

  @override
  String get tapToPick => 'Ketuk untuk memilih';

  @override
  String get chooseWhatToCopy => 'Pilih yang akan disalin';

  @override
  String get tapToAllowAccess => 'Ketuk untuk mengizinkan akses';

  @override
  String get messages => 'Pesan';

  @override
  String get comingSoon => 'Segera hadir';

  @override
  String get tapToPickFiles => 'Ketuk untuk memilih file';

  @override
  String get choosePhone => 'Pilih ponsel';

  @override
  String get startClone => 'Mulai Kloning';

  @override
  String get sameWifiFastest => 'Wi-Fi sama, paling cepat';

  @override
  String get directLink => 'Koneksi langsung';

  @override
  String nItems(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString item',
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
      other: '$countString aplikasi · dari Play Store',
    );
    return '$_temp0';
  }

  @override
  String get appsReinstalledFromPlay =>
      'Aplikasi dipasang ulang langsung dari Play Store.';

  @override
  String get gettingFilesReady => 'Menyiapkan file…';

  @override
  String sizeToCopy(String size) {
    return '$size untuk disalin';
  }

  @override
  String aboutMinutesNothingUploaded(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'Sekitar $minutesString mnt · tidak ada yang diunggah';
  }

  @override
  String get connectYourNewPhone => 'Sambungkan ponsel baru Anda';

  @override
  String get connectNewPhoneExplain =>
      'Di ponsel baru, pasang Quickie, buka, lalu ketuk ‘Terima’.';

  @override
  String get scanNewPhonesCode => 'Pindai kode ponsel baru';

  @override
  String get reinstallYourApps => 'Pasang ulang aplikasi Anda';

  @override
  String get installed => 'Terpasang';

  @override
  String get get => 'Pasang';

  @override
  String couldNotReadAppList(String error) {
    return 'Tidak bisa membaca daftar aplikasi: $error';
  }

  @override
  String get everyAppAlreadyHere =>
      'Semua aplikasi dari ponsel lama sudah ada di sini.';

  @override
  String appsMissingExplain(int count, int total) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$countString dari $totalString aplikasi belum ada di ponsel ini. Masing-masing terbuka di Play Store, jadi Anda mendapat versi terbaru yang aman.';
  }

  @override
  String get chooseNewPhoneFirst => 'Pilih ponsel baru terlebih dahulu';

  @override
  String get nothingToCopy => 'Tidak ada yang disalin';

  @override
  String get mobileDataSaved => 'Data seluler dihemat';

  @override
  String get filesShared => 'File dibagikan';

  @override
  String get saveLocation => 'Lokasi simpan';

  @override
  String get quickieFolder => 'Folder Quickie';

  @override
  String get ok => 'OK';

  @override
  String get darkMode => 'Mode gelap';

  @override
  String get privacyAndSecurity => 'Privasi dan keamanan';

  @override
  String get privacyPolicy => 'Kebijakan privasi';

  @override
  String get aboutQuickie => 'Tentang Quickie';

  @override
  String get edit => 'Ubah';

  @override
  String saveLocationExplain(String path) {
    return 'File yang diterima disimpan di:\n\n$path\n\nFoto, video, musik, dan file lain masing-masing punya foldernya sendiri, dan folder yang Anda terima tetap terstruktur.';
  }

  @override
  String openInBrowser(String url) {
    return 'Buka $url di browser';
  }

  @override
  String get ourCommitments => 'Komitmen kami';

  @override
  String get commitNoAds => 'Layar transfer tidak akan pernah berisi iklan.';

  @override
  String get commitNoAccount =>
      'Kami tidak akan pernah mewajibkan akun untuk mengirim file.';

  @override
  String get commitNoTracking =>
      'Kami tidak akan pernah melacak lokasi Anda. Android 12 ke bawah memintanya hanya untuk membuka koneksi langsung, dan Quickie tidak pernah membacanya.';

  @override
  String get commitNoUpload =>
      'Kami tidak akan pernah mengunggah file Anda ke server yang tidak Anda pilih.';

  @override
  String get commitNoSelling =>
      'Kami tidak akan pernah menjual, memperdagangkan, atau membagikan data Anda, dan memang tidak ada data untuk dijual.';

  @override
  String get commitChangelog =>
      'Jika ada yang berubah, changelog akan memberitahukannya sebelum dirilis.';

  @override
  String get privacyP2pTitle => 'File langsung dari ponsel ke ponsel';

  @override
  String get privacyP2pBody =>
      'Tidak ada unggahan, relay, atau cache. File tidak pernah menyentuh server.';

  @override
  String get privacyE2eTitle => 'Terenkripsi end-to-end';

  @override
  String get privacyE2eBody =>
      'Setiap transfer memakai kunci X25519 baru dan ChaCha20-Poly1305. Kedua layar menampilkan kode 4 digit yang sama agar Anda bisa memastikan tidak ada pihak lain di tengah.';

  @override
  String get privacyCheckedTitle => 'Diperiksa saat tiba';

  @override
  String get privacyCheckedBody =>
      'Setiap file diverifikasi dengan SHA-256. File yang tidak cocok diambil ulang, tidak pernah diserahkan dalam keadaan rusak.';

  @override
  String get privacyNoAccountTitle => 'Tanpa akun, tanpa pelacakan';

  @override
  String get privacyNoAccountBody =>
      'Tanpa email, tanpa nomor telepon, tanpa analitik atas file Anda. Identitas perangkat Anda adalah kunci yang dibuat di ponsel ini.';

  @override
  String get privacyHistoryTitle => 'Riwayat Anda tetap di sini';

  @override
  String get privacyHistoryBody =>
      'Riwayat transfer dan teman hanya disimpan di ponsel ini. Hapus kapan saja.';

  @override
  String get versionLine =>
      'Versi 1.0 · Tanpa iklan. Tanpa akun. Tanpa internet.';

  @override
  String get transferEngineNote =>
      'Mesin transfer (protokol, enkripsi, lanjutkan) adalah modul open-source terpisah di repositori sumber aplikasi ini.';

  @override
  String get noFriendsYet =>
      'Belum ada teman. Setelah transfer, biarkan \"Simpan sebagai teman\" aktif dan mereka akan muncul di sini.';

  @override
  String get friendsExplain =>
      'Teman bisa melihat ponsel ini tanpa Anda membuka ‘Terima’. File dari mereka tetap meminta izin dulu, kecuali Anda memilih Selalu setujui.';

  @override
  String get phone => 'Ponsel';

  @override
  String get alwaysAccept => 'Selalu setujui';

  @override
  String get remove => 'Hapus';

  @override
  String get transfer => 'Transfer';

  @override
  String get sendingTitle => 'Mengirim';

  @override
  String get receivingTitle => 'Menerima';

  @override
  String get pause => 'Jeda';

  @override
  String get resume => 'Lanjutkan';

  @override
  String get tryAgain => 'Coba lagi';

  @override
  String get retryNow => 'Coba sekarang';

  @override
  String get addMore => 'Tambah lagi';

  @override
  String get close => 'Tutup';

  @override
  String get cancel => 'Batal';

  @override
  String get cancelTransferQ => 'Batalkan transfer?';

  @override
  String get keepGoing => 'Lanjutkan';

  @override
  String get cancelTransfer => 'Batalkan transfer';

  @override
  String get you => 'Anda';

  @override
  String get reconnecting => 'Menyambung ulang';

  @override
  String get waiting => 'Menunggu';

  @override
  String get connecting => 'Menyambung';

  @override
  String get connectingEllipsis => 'Menyambung…';

  @override
  String get reconnectingEllipsis => 'Menyambung ulang…';

  @override
  String get stopped => 'Berhenti';

  @override
  String get connectionLostSafe => 'Koneksi terputus. File Anda aman.';

  @override
  String get notSent => 'Tidak terkirim';

  @override
  String get transferWasCancelled => 'Transfer dibatalkan.';

  @override
  String get checking => 'Memeriksa';

  @override
  String filesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'File ($countString)';
  }

  @override
  String nDone(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString selesai';
  }

  @override
  String nReceived(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString diterima';
  }

  @override
  String notVisibleSendFromHome(String name) {
    return '$name tidak terlihat sekarang. Kirim lagi dari Beranda.';
  }

  @override
  String cancelSendExplain(String name) {
    return 'File yang sudah diterima $name tetap ada di ponsel mereka.';
  }

  @override
  String get cancelReceiveExplain =>
      'File yang sudah diterima tetap ada di folder Quickie Anda.';

  @override
  String pausedBy(String name) {
    return 'Dijeda oleh $name';
  }

  @override
  String get paused => 'Dijeda';

  @override
  String waitingForAccept(String name) {
    return 'Menunggu $name menyetujui';
  }

  @override
  String get askThemToTapAccept => 'Minta mereka mengetuk ‘Setujui’.';

  @override
  String checkTheirCode(String code) {
    return 'Pastikan ponsel mereka menampilkan kode $code.';
  }

  @override
  String reconnectingExplain(String size) {
    return 'Quickie sedang menyambung ulang dan akan melanjutkan dari $size. Tidak perlu mulai dari awal.';
  }

  @override
  String filesArrivedOf(int count, int total) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$countString dari $totalString file sampai';
  }

  @override
  String get transferStopped => 'Transfer berhenti';

  @override
  String peerDeclined(String name) {
    return '$name menolak.';
  }

  @override
  String sizeOf(String transferred, String size) {
    return '$transferred dari $size';
  }

  @override
  String pausedPercent(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Dijeda $percentString%';
  }

  @override
  String get size => 'Ukuran';

  @override
  String get speed => 'Kecepatan';

  @override
  String get savedInDownloadQuickie =>
      'Disimpan di Download/Quickie. Ketuk file untuk membukanya.';

  @override
  String get nextTimeConnectInstantly => 'Lain kali langsung tersambung.';

  @override
  String get sendMoreFiles => 'Kirim file lagi';

  @override
  String get backToHome => 'Kembali ke beranda';

  @override
  String get importContacts => 'Impor kontak';

  @override
  String get reinstallApps => 'Pasang ulang aplikasi';

  @override
  String get messageSent => 'Pesan terkirim!';

  @override
  String get messageReceived => 'Pesan diterima!';

  @override
  String get transferComplete => 'Transfer selesai!';

  @override
  String toName(String name) {
    return 'Ke $name';
  }

  @override
  String fromName(String name) {
    return 'Dari $name';
  }

  @override
  String filesSentToIn(int count, String name, String time) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString file dikirim ke $name dalam $time',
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
      other: '$countString file diterima dari $name dalam $time',
    );
    return '$_temp0';
  }

  @override
  String savedAsFriend(String name) {
    return '$name disimpan sebagai teman';
  }

  @override
  String saveAsFriend(String name) {
    return 'Simpan $name sebagai teman';
  }

  @override
  String get sendTo => 'Kirim ke';

  @override
  String get groupShareLower => 'Berbagi grup';

  @override
  String get scanQr => 'Pindai QR';

  @override
  String get messageWord => 'pesan';

  @override
  String get searchingNearbyPhones => 'Mencari ponsel di sekitar…';

  @override
  String get tapAPhoneToSend => 'Ketuk ponsel untuk mengirim';

  @override
  String nearbyPhonesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Ponsel di sekitar ($countString)';
  }

  @override
  String get askFriendOpenReceive =>
      'Minta teman Anda membuka Quickie dan mengetuk ‘Terima’. Ponsel di Wi-Fi yang sama muncul dalam satu-dua detik; yang lain muncul lewat Bluetooth.';

  @override
  String get cantFindFriend => 'Tidak menemukan teman Anda? ';

  @override
  String get getHelp => 'Dapatkan bantuan';

  @override
  String get friendBadge => 'TEMAN';

  @override
  String get orLetThemScan => 'Atau biarkan mereka memindai kode Anda';

  @override
  String get worksWithoutSameWifi => 'Berfungsi meski tanpa Wi-Fi yang sama';

  @override
  String get joiningGroupScan => 'Bergabung ke grup? Pindai kodenya';

  @override
  String get receiveFromIphoneOrPc => 'Terima dari iPhone atau PC';

  @override
  String get waitingForSender => 'Menunggu pengirim…';

  @override
  String askFriendTapSendAndPick(String name) {
    return 'Minta teman Anda mengetuk ‘Kirim’ lalu memilih $name';
  }

  @override
  String get notVisibleTapReceiveAgain =>
      'Tidak terlihat. Kembali dan ketuk ‘Terima’ lagi.';

  @override
  String visibleFor(String time) {
    return 'Terlihat oleh ponsel sekitar selama $time';
  }

  @override
  String couldNotStartReceiving(String error) {
    return 'Tidak bisa mulai menerima: $error';
  }

  @override
  String get scanAQuickieCode => 'Pindai kode Quickie';

  @override
  String get orTypeTheirCode => 'Atau ketik kode mereka';

  @override
  String get connect => 'Sambungkan';

  @override
  String get thatIsGroupCode =>
      'Itu kode grup. Pindai kode ‘Terima’ ponsel baru.';

  @override
  String get cameraOffTypeCode =>
      'Akses kamera mati. Anda tetap bisa mengetik kode di bawah.';

  @override
  String get typeCodeExplain =>
      '6 huruf dan angka di bawah kode QR mereka. Berfungsi jika Anda di Wi-Fi yang sama.';

  @override
  String get decline => 'Tolak';

  @override
  String get accept => 'Setujui';

  @override
  String wantsToSendYou(String name) {
    return '$name ingin mengirimi Anda';
  }

  @override
  String checkPhoneShowsSameCode(String name) {
    return 'Pastikan ponsel $name menampilkan kode yang sama';
  }

  @override
  String alwaysAcceptFrom(String name) {
    return 'Selalu setujui file dari $name';
  }

  @override
  String notEnoughSpace(String size) {
    return 'Ruang tidak cukup: tersisa $size.';
  }

  @override
  String get savesToQuickieFolder => 'Disimpan ke folder Quickie';

  @override
  String savesToQuickieFolderFree(String size) {
    return 'Disimpan ke folder Quickie · tersisa $size';
  }

  @override
  String peerCancelledTransfer(String name) {
    return '$name membatalkan transfer';
  }

  @override
  String get messageTitle => 'Pesan';

  @override
  String get messageCopied => 'Pesan disalin';

  @override
  String get copy => 'Salin';

  @override
  String get noAppForLink => 'Tidak ada aplikasi yang bisa membuka tautan ini';

  @override
  String get openLink => 'Buka tautan';

  @override
  String get computerWord => 'komputer';

  @override
  String get needsNearbyForDirectLink =>
      'Quickie butuh izin Perangkat sekitar untuk memulai koneksi langsung.';

  @override
  String get sendToIphone => 'Kirim ke iPhone';

  @override
  String get sendFilesToAnyIphone => 'Kirim file ke iPhone mana pun';

  @override
  String get sendFilesToAnyComputer => 'Kirim file ke komputer mana pun';

  @override
  String get noAppToInstallIphone =>
      'Tanpa aplikasi tambahan. Berfungsi di Safari pada iPhone atau iPad mana pun.';

  @override
  String get noAppToInstallPc =>
      'Tanpa aplikasi tambahan. Berfungsi di browser apa pun di Windows, Mac, atau iPhone.';

  @override
  String couldNotStart(String error) {
    return 'Tidak bisa memulai: $error';
  }

  @override
  String get browserConnected =>
      'Tersambung · browser kini bisa mengirim dan menyimpan file';

  @override
  String waitingForDeviceToConnect(String device) {
    return 'Menunggu $device tersambung…';
  }

  @override
  String sharingFiles(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Membagikan $countString file',
    );
    return '$_temp0';
  }

  @override
  String nSaved(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString disimpan';
  }

  @override
  String get receivedFromBrowser => 'Diterima dari browser';

  @override
  String get changeFilesToShare => 'Ganti file yang dibagikan';

  @override
  String get chooseFilesToShare => 'Pilih file untuk dibagikan';

  @override
  String connectDeviceToWifi(String device) {
    return 'Sambungkan $device ke Wi-Fi Anda';
  }

  @override
  String get noSharedWifiJoin => 'Tidak ada Wi-Fi yang sama? Gabung ke ';

  @override
  String get passwordInline => ', sandi ';

  @override
  String scanWithCameraToJoin(String device) {
    return 'Pindai dengan kamera $device untuk bergabung';
  }

  @override
  String get noSharedWifiStartDirectLink =>
      'Tidak ada Wi-Fi yang sama? Mulai koneksi langsung';

  @override
  String get connectToWifiFirst => 'Sambungkan ke Wi-Fi dulu';

  @override
  String get addressCopied => 'Alamat disalin';

  @override
  String ifThatDoesNotOpen(String addresses) {
    return 'Jika tidak terbuka, coba $addresses';
  }

  @override
  String orScanWithCameraToOpen(String device) {
    return 'Atau pindai dengan kamera $device untuk membukanya';
  }

  @override
  String get dragAndDropFiles => 'Seret dan lepas file untuk dibagikan';

  @override
  String get openThisAddress => 'Buka alamat ini di browser';

  @override
  String get computerName => 'Komputer';

  @override
  String get transferringFiles => 'Mentransfer file';

  @override
  String couldNotJoinDirectLink(String name, String ssid) {
    return 'Tidak bisa bergabung ke koneksi langsung $name. Coba sambungkan ke $ssid di setelan Wi-Fi.';
  }

  @override
  String get noPhoneWithCode =>
      'Tidak ada ponsel dengan kode itu di sekitar. Kedua ponsel perlu di Wi-Fi yang sama untuk memakai kode; jika tidak, pindai kode QR.';

  @override
  String get pickFileOrMessage => 'Pilih setidaknya satu file atau tulis pesan';

  @override
  String get notAQuickieCode => 'Ini bukan kode Quickie';

  @override
  String get codesHaveSix => 'Kode terdiri dari 6 huruf dan angka';

  @override
  String filesAndAMessage(String files) {
    return '$files dan sebuah pesan';
  }

  @override
  String get quickTools => 'Alat cepat';

  @override
  String notNearbyAskReceive(String name) {
    return '$name tidak ada di sekitar. Minta mereka membuka Quickie dan mengetuk ‘Terima’.';
  }

  @override
  String joinTheirHotspot(String name) {
    return 'Hotspot $name sedang aktif. Sambungkan ke hotspot itu di setelan Wi-Fi Anda, lalu kirim lagi.';
  }

  @override
  String get phoneHotspotOnReceive =>
      'Hotspot Anda aktif. Teman Anda bisa menyambung ke hotspot ini di setelan Wi-Fi-nya, lalu Anda akan muncul di layar ‘Kirim’ mereka.';

  @override
  String get phoneHotspotOnGroup =>
      'Hotspot Anda sudah aktif. Minta semua orang menyambung ke hotspot ini di setelan Wi-Fi; lalu mereka bisa memindai atau mengetik kodenya.';

  @override
  String get phoneHotspotOnWeb =>
      'Hotspot Anda sudah aktif. Sambungkan komputer ke hotspot itu, lalu buka alamat di bawah.';

  @override
  String get errClosed => 'Ponsel lain menutup koneksi';

  @override
  String get errWrongPhone => 'Ini bukan ponsel yang Anda pilih';

  @override
  String get errNoCode =>
      'Kode itu sudah tidak aktif. Minta kode yang terbaru.';

  @override
  String get errNotQuickie => 'Itu bukan ponsel Quickie';

  @override
  String get errOldVersion => 'Ponsel lain perlu memperbarui Quickie';

  @override
  String get errGroupUnreachable => 'Tidak bisa menjangkau grup';

  @override
  String get errSenderCancelled => 'Pengirim membatalkan';

  @override
  String get errConnectionLost => 'Koneksi terputus';

  @override
  String get errYouCancelled => 'Anda membatalkan';

  @override
  String get errNoAddress => 'Ponsel lain tidak ditemukan di jaringan ini';

  @override
  String get errOtherCancelled => 'Ponsel lain membatalkan';

  @override
  String get errNotVisible =>
      'Ponsel lain tidak terlihat. Minta mereka mengetuk ‘Terima’.';

  @override
  String get errNoSpace => 'Ruang di ponsel lain tidak cukup';

  @override
  String get errDeclined => 'Ponsel lain menolak';

  @override
  String get errNotReceiving => 'Ponsel lain sedang tidak menerima';

  @override
  String get errUnreachable => 'Tidak bisa menjangkau ponsel lain';

  @override
  String get errTimeout => 'Ponsel lain tidak menjawab tepat waktu';

  @override
  String errNotVerified(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString file tidak bisa diverifikasi',
    );
    return '$_temp0';
  }

  @override
  String errConnectionProblem(String detail) {
    return 'Masalah koneksi: $detail';
  }

  @override
  String errCouldNotRead(String what) {
    return 'Tidak bisa membaca $what';
  }

  @override
  String errSomethingWrong(String detail) {
    return 'Terjadi kesalahan: $detail';
  }

  @override
  String joinHotspotExplain(String device) {
    return 'Di $device, sambungkan ke Wi-Fi ponsel ini: pindai kode dengan kamera, atau ketik nama dan sandi di bawah di setelan Wi-Fi.';
  }

  @override
  String get wifiNameLabel => 'Nama Wi-Fi';

  @override
  String get wifiPasswordLabel => 'Sandi';

  @override
  String copiedValue(String label) {
    return '$label disalin';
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
  String get hotspotOpening => 'Membuka hotspot…';

  @override
  String get hotspotOn => 'Hotspot aktif';

  @override
  String get hotspotOff => 'Hotspot mati';

  @override
  String get hotspotNeedsLocation =>
      'Android perlu Lokasi aktif untuk membuka hotspot.';

  @override
  String get hotspotNeedsPermission => 'Izinkan Quickie membuka hotspot.';

  @override
  String get hotspotOtherOn =>
      'Hotspot lain sedang aktif. Matikan, lalu coba lagi.';

  @override
  String get hotspotBlocked => 'Hotspot diblokir di ponsel ini.';

  @override
  String get hotspotNoChannel =>
      'Tidak ada kanal Wi-Fi yang kosong saat ini. Coba lagi.';

  @override
  String get hotspotUnsupported =>
      'Ponsel ini tidak bisa membuka hotspot. Gunakan Wi-Fi yang sama.';

  @override
  String get hotspotFailed => 'Hotspot tidak terbuka. Coba lagi.';

  @override
  String get show => 'Lihat';

  @override
  String get turnOnToConnect => 'Aktifkan ini untuk terhubung';

  @override
  String get turnOnReceiveExplain =>
      'Agar ponsel lain bisa menemukan Anda dan bergabung ke hotspot Anda.';

  @override
  String get turnOnSendExplain =>
      'Agar Quickie bisa menemukan ponsel di sekitar dan tersambung.';

  @override
  String get locationAccess => 'Akses lokasi';

  @override
  String get locationForHotspotExplain =>
      'Android memerlukannya untuk membuka hotspot. Quickie tidak pernah membaca lokasi Anda.';

  @override
  String get locationForScanExplain =>
      'Android memerlukannya untuk menemukan ponsel lewat Bluetooth. Quickie tidak pernah membaca lokasi Anda.';

  @override
  String get locationSwitchExplain =>
      'Aktifkan Lokasi. Anda bisa mematikannya lagi nanti.';

  @override
  String get wifiToJoinExplain =>
      'Diperlukan untuk bergabung ke hotspot ponsel lain';

  @override
  String get turnOnAll => 'Aktifkan semua';

  @override
  String get skip => 'Lewati';

  @override
  String get permissionsExplainMany =>
      'Quickie memerlukan izin ini untuk menemukan ponsel di sekitar dan mengirim file Anda.';

  @override
  String get hotspotStopped => 'Hotspot tertutup. Coba lagi.';

  @override
  String get receivedAppsHint =>
      'Ketuk Instal. Android meminta konfirmasi sebelum apa pun diinstal.';

  @override
  String joiningHotspotTitle(String name) {
    return 'Bergabung ke hotspot $name';
  }

  @override
  String get joiningHotspotBody =>
      'Jika Android meminta untuk menyambung, ketuk Sambungkan.';

  @override
  String get hotspotWifiOn =>
      'Ponsel ini tidak bisa menjalankan hotspot saat Wi-Fi aktif. Matikan Wi-Fi untuk menerima.';

  @override
  String get turnOffWifi => 'Matikan Wi-Fi';

  @override
  String get install => 'Instal';

  @override
  String appInstalled(String name) {
    return '$name terinstal';
  }

  @override
  String get allowInstallApps =>
      'Aktifkan \"Izinkan dari sumber ini\" untuk Quickie, lalu ketuk Instal lagi.';

  @override
  String couldNotInstallApp(String name, String reason) {
    return 'Tidak dapat menginstal $name: $reason';
  }

  @override
  String moreAppsInHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aplikasi lagi di Riwayat',
      one: '1 aplikasi lagi di Riwayat',
    );
    return '$_temp0';
  }

  @override
  String get phoneStorage => 'Penyimpanan ponsel';

  @override
  String get phoneStorageHint => 'Jelajahi semua folder';

  @override
  String get internalStorage => 'Penyimpanan internal';

  @override
  String get folderEmpty => 'Folder ini kosong';

  @override
  String addSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tambahkan $count item',
      one: 'Tambahkan 1 item',
    );
    return '$_temp0';
  }

  @override
  String get allowAllFilesTitle => 'Izinkan akses ke semua file';

  @override
  String get allowAllFilesExplain =>
      'Untuk menjelajahi folder ponsel dan mengirim file apa pun, aktifkan \"Izinkan akses untuk mengelola semua file\" untuk Quickie di layar berikutnya. Quickie hanya membaca file yang Anda pilih untuk dikirim.';
}
