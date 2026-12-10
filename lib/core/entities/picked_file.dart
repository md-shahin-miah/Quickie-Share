/// Shared kernel: a file the user picked to send, readable at [path].
enum FileCategory { photo, video, music, document, other }

FileCategory categoryForName(String name) {
  final dot = name.lastIndexOf('.');
  final ext = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  const photo = {'jpg', 'jpeg', 'png', 'gif', 'webp', 'heic', 'heif', 'bmp', 'dng'};
  const video = {'mp4', 'mkv', 'mov', 'avi', 'webm', '3gp', 'm4v'};
  const music = {'mp3', 'm4a', 'aac', 'wav', 'flac', 'ogg', 'opus', 'amr'};
  if (photo.contains(ext)) return FileCategory.photo;
  if (video.contains(ext)) return FileCategory.video;
  if (music.contains(ext)) return FileCategory.music;
  if (ext.isEmpty) return FileCategory.other;
  return FileCategory.document;
}

class PickedFile {
  const PickedFile({
    required this.key,
    required this.name,
    required this.path,
    required this.size,
    required this.category,
    this.modified,
    this.mediaId,
    this.durationSec = 0,
    this.relativePath,
  });

  /// Stable selection key, e.g. "asset:123" or "path:/storage/...".
  final String key;
  final String name;
  final String path;
  final int size;
  final FileCategory category;
  final DateTime? modified;

  /// Gallery id when it came from the media library (for thumbnails).
  final String? mediaId;
  final int durationSec;

  /// Path relative to a sent folder, keeping its structure. Defaults to [name].
  final String? relativePath;
}

/// Short summary like "6 photos" or "12 photos, 2 videos".
String summarizeCategories(Iterable<FileCategory> cats) {
  final counts = <FileCategory, int>{};
  for (final c in cats) {
    counts[c] = (counts[c] ?? 0) + 1;
  }
  String label(FileCategory c, int n) => switch (c) {
    FileCategory.photo => n == 1 ? '1 photo' : '$n photos',
    FileCategory.video => n == 1 ? '1 video' : '$n videos',
    FileCategory.music => n == 1 ? '1 song' : '$n songs',
    FileCategory.document => n == 1 ? '1 file' : '$n files',
    FileCategory.other => n == 1 ? '1 file' : '$n files',
  };
  if (counts.isEmpty) return '0 files';
  if (counts.length > 2) {
    final n = counts.values.fold(0, (a, b) => a + b);
    return '$n files';
  }
  return counts.entries.map((e) => label(e.key, e.value)).join(', ');
}
