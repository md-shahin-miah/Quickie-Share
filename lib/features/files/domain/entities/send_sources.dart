/// An installed app that can be sent as its APK files.
class AppEntry {
  const AppEntry({
    required this.package,
    required this.label,
    required this.apks,
    required this.size,
    this.version,
  });

  final String package;
  final String label;
  final String? version;

  /// base.apk first, then any split APKs (apps from Play are often split).
  final List<String> apks;
  final int size;

  bool get isSplit => apks.length > 1;
  String get key => 'app:$package';
}

/// A contact that can be sent as part of a vCard file.
class ContactEntry {
  const ContactEntry({required this.key, required this.name, this.phone});
  final String key;
  final String name;
  final String? phone;
}

/// A group of file types the Files tab opens the system picker for.
enum FileKind {
  documents('Documents', 'PDF, Word, Excel, PowerPoint', [
    'application/pdf',
    'application/msword',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'application/vnd.ms-excel',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'application/vnd.ms-powerpoint',
    'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    'application/vnd.oasis.opendocument.text',
    'application/vnd.oasis.opendocument.spreadsheet',
    'application/vnd.oasis.opendocument.presentation',
    'application/rtf',
    'text/csv',
  ]),
  ebooks('eBooks', 'EPUB, TXT, MOBI, PDF', [
    'application/epub+zip',
    'text/plain',
    'application/x-mobipocket-ebook',
    'application/vnd.amazon.ebook',
    'application/x-fictionbook+xml',
    'application/pdf',
  ]),
  archives('Archives', 'ZIP, RAR, 7Z', [
    'application/zip',
    'application/x-zip-compressed',
    'application/vnd.rar',
    'application/x-rar-compressed',
    'application/x-7z-compressed',
    'application/x-tar',
    'application/gzip',
  ]),
  apks('APK files', 'Install files you downloaded', [
    'application/vnd.android.package-archive',
  ]),
  any('All files', 'Anything in your phone\'s storage', []);

  const FileKind(this.label, this.hint, this.mimes);
  final String label;
  final String hint;

  /// Empty means any type.
  final List<String> mimes;
}
