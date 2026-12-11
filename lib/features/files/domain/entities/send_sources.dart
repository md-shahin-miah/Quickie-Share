import '../../../../core/l10n/l10n.dart';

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
  documents([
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
  ebooks([
    'application/epub+zip',
    'text/plain',
    'application/x-mobipocket-ebook',
    'application/vnd.amazon.ebook',
    'application/x-fictionbook+xml',
    'application/pdf',
  ]),
  archives([
    'application/zip',
    'application/x-zip-compressed',
    'application/vnd.rar',
    'application/x-rar-compressed',
    'application/x-7z-compressed',
    'application/x-tar',
    'application/gzip',
  ]),
  apks([
    'application/vnd.android.package-archive',
  ]),
  any([]);

  const FileKind(this.mimes);

  String get label => switch (this) {
    documents => tr.kindDocuments,
    ebooks => tr.kindEbooks,
    archives => tr.kindArchives,
    apks => tr.kindApks,
    any => tr.kindAll,
  };

  String get hint => switch (this) {
    documents => 'PDF, Word, Excel, PowerPoint',
    ebooks => 'EPUB, TXT, MOBI, PDF',
    archives => 'ZIP, RAR, 7Z',
    apks => tr.kindApksHint,
    any => tr.kindAllHint,
  };

  /// Empty means any type.
  final List<String> mimes;
}
