enum MediaCategory { photos, videos, music, files }

/// An item in the phone's media library, not yet resolved to a file path.
class MediaItem {
  const MediaItem({
    required this.id,
    required this.category,
    required this.createdAt,
    this.title = '',
    this.durationSec = 0,
  });

  final String id;
  final MediaCategory category;
  final DateTime createdAt;
  final String title;
  final int durationSec;

  String get key => 'asset:$id';
}

class MediaCounts {
  const MediaCounts(this.values, {required this.hasAccess});
  final Map<MediaCategory, int> values;
  final bool hasAccess;
  int of(MediaCategory c) => values[c] ?? 0;
}
