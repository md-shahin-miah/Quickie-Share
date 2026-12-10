enum CloneCategory { photos, videos, music, contacts, messages, documents, apps }

class MediaTotals {
  const MediaTotals(this.count, this.bytes);
  final int count;
  final int bytes;
  static const zero = MediaTotals(0, 0);
}

/// What is on this phone, for the Phone Clone checklist.
class CloneInventory {
  const CloneInventory({
    required this.photos,
    required this.videos,
    required this.music,
    required this.contacts,
    required this.apps,
  });

  final MediaTotals photos;
  final MediaTotals videos;
  final MediaTotals music;

  /// Number of contacts, or null until the user allows contacts access.
  final int? contacts;
  final int apps;

  static const empty = CloneInventory(
    photos: MediaTotals.zero,
    videos: MediaTotals.zero,
    music: MediaTotals.zero,
    contacts: null,
    apps: 0,
  );
}

/// An app to reinstall from the Play Store on the new phone.
class AppEntry {
  const AppEntry({required this.package, required this.label});
  final String package;
  final String label;
}

/// File names the receiving phone recognises after a clone.
abstract final class CloneFiles {
  static const contacts = 'Contacts.vcf';
  static const apps = 'Quickie-Apps.json';
}

/// Average speed used for the "About 11 min" estimate before a link exists.
const kEstimateBytesPerSecond = 20 * 1024 * 1024;
