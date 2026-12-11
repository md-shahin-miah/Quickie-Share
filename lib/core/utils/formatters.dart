import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import '../l10n/l10n.dart';

/// Human-readable sizes, speeds and times.
abstract final class Fmt {
  static var _dates = false;

  /// Date patterns in the app's language. The bundled date data loads
  /// synchronously, so this works outside widgets and in tests too.
  static DateFormat _date(DateFormat Function(String locale) make) {
    if (!_dates) {
      initializeDateFormatting();
      _dates = true;
    }
    return make(tr.localeName);
  }

  /// In right-to-left languages a number and its unit ("2.5 GB") must stay
  /// one left-to-right run, or they show reversed ("GB 2.5").
  static String _ltr(String v) => _rtl.contains(tr.localeName) ? '\u2066$v\u2069' : v;
  static const _rtl = {'ur', 'ar', 'fa', 'he'};

  static String bytes(num n) => _ltr(_bytes(n));

  static String _bytes(num n) {
    if (n < 1024) return '${n.toInt()} B';
    const units = ['KB', 'MB', 'GB', 'TB'];
    var v = n / 1024;
    var i = 0;
    while (v >= 1024 && i < units.length - 1) {
      v /= 1024;
      i++;
    }
    final digits = v >= 100 || i == 0 ? 0 : 1;
    return '${v.toStringAsFixed(digits)} ${units[i]}';
  }

  static String speed(double bytesPerSecond) =>
      _ltr('${(bytesPerSecond / (1024 * 1024)).toStringAsFixed(1)} MB/s');

  static String remaining(Duration? d) {
    if (d == null) return tr.calculating;
    if (d.inSeconds < 1) return tr.almostDone;
    if (d.inSeconds < 60) return tr.aboutSecondsLeft(d.inSeconds);
    if (d.inMinutes < 60) return tr.aboutMinutesLeft(d.inMinutes);
    return tr.aboutHoursMinutesLeft(d.inHours, d.inMinutes % 60);
  }

  static String duration(Duration d) {
    if (d.inSeconds < 60) return tr.durationSeconds(d.inSeconds < 1 ? 1 : d.inSeconds);
    if (d.inMinutes < 60) return tr.durationMinutesSeconds(d.inMinutes, d.inSeconds % 60);
    return tr.durationHoursMinutes(d.inHours, d.inMinutes % 60);
  }

  static String countdown(Duration d) {
    final m = d.inMinutes;
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  static String clock(DateTime t) => _date(DateFormat.jm).format(t);

  static String ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return tr.justNow;
    if (d.inMinutes < 60) return tr.minutesAgo(d.inMinutes);
    if (d.inHours < 24 && DateTime.now().day == t.day) return clock(t);
    if (d.inDays < 2) return tr.yesterday;
    if (d.inDays < 7) return _date(DateFormat.E).format(t);
    return _date(DateFormat.yMd).format(t);
  }

  static bool isToday(DateTime t) {
    final n = DateTime.now();
    return n.year == t.year && n.month == t.month && n.day == t.day;
  }

  /// A day heading: Today, Yesterday, or the date ("4 Dec", "4 Dec 2025").
  static String day(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(DateTime(d.year, d.month, d.day)).inDays;
    if (diff == 0) return tr.today;
    if (diff == 1) return tr.yesterday;
    return _date(d.year == now.year ? DateFormat.MMMd : DateFormat.yMMMd).format(d);
  }

  static String initial(String name) {
    final t = name.trim();
    return t.isEmpty ? '?' : t.characters.first.toUpperCase();
  }
}

extension _Chars on String {
  Iterable<String> get characters => runes.map(String.fromCharCode);
}
