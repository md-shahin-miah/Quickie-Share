/// Human-readable sizes, speeds and times.
abstract final class Fmt {
  static String bytes(num n) {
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
      '${(bytesPerSecond / (1024 * 1024)).toStringAsFixed(1)} MB/s';

  static String remaining(Duration? d) {
    if (d == null) return 'Calculating…';
    if (d.inSeconds < 1) return 'Almost done';
    if (d.inSeconds < 60) {
      return 'About ${d.inSeconds} sec left';
    }
    if (d.inMinutes < 60) return 'About ${d.inMinutes} min left';
    return 'About ${d.inHours} h ${d.inMinutes % 60} min left';
  }

  static String duration(Duration d) {
    if (d.inSeconds < 60) {
      final s = d.inSeconds < 1 ? 1 : d.inSeconds;
      return '$s second${s == 1 ? '' : 's'}';
    }
    if (d.inMinutes < 60) {
      return '${d.inMinutes} min ${d.inSeconds % 60} s';
    }
    return '${d.inHours} h ${d.inMinutes % 60} min';
  }

  static String countdown(Duration d) {
    final m = d.inMinutes;
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  static String clock(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.hour < 12 ? 'AM' : 'PM'}';
  }

  static String ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return 'Just now';
    if (d.inMinutes < 60) return '${d.inMinutes} min ago';
    if (d.inHours < 24 && DateTime.now().day == t.day) return clock(t);
    if (d.inDays < 2) return 'Yesterday';
    if (d.inDays < 7) {
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[t.weekday - 1];
    }
    return '${t.day}/${t.month}/${t.year}';
  }

  static bool isToday(DateTime t) {
    final n = DateTime.now();
    return n.year == t.year && n.month == t.month && n.day == t.day;
  }

  static String plural(int n, String one, [String? many]) =>
      '$n ${n == 1 ? one : (many ?? '${one}s')}';

  static String initial(String name) {
    final t = name.trim();
    return t.isEmpty ? '?' : t.characters.first.toUpperCase();
  }
}

extension _Chars on String {
  Iterable<String> get characters => runes.map(String.fromCharCode);
}
