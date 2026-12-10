import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/entities/picked_file.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/media_providers.dart';

IconData iconFor(FileCategory c) => switch (c) {
  FileCategory.photo => Icons.image_rounded,
  FileCategory.video => Icons.play_arrow_rounded,
  FileCategory.music => Icons.music_note_rounded,
  FileCategory.document => Icons.description_rounded,
  FileCategory.other => Icons.insert_drive_file_rounded,
};

Color colorFor(FileCategory c) => switch (c) {
  FileCategory.photo => AppColors.green,
  FileCategory.video => const Color(0xFFEF4565),
  FileCategory.music => AppColors.purple,
  FileCategory.document => const Color(0xFFF59E0B),
  FileCategory.other => AppColors.muted,
};

/// Thumbnail for a file: the real image when it is in the gallery, otherwise
/// a soft coloured tile with a type icon, as in the design.
class FileThumb extends ConsumerWidget {
  const FileThumb({
    super.key,
    required this.category,
    this.seed = 0,
    this.mediaId,
    this.path,
    this.size = 40,
    this.radius = 10,
  });

  final FileCategory category;
  final int seed;
  final String? mediaId;

  /// A photo on this phone (sent or received) to show as the thumbnail.
  final String? path;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placeholder = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.thumbColors[seed.abs() % AppColors.thumbColors.length],
        borderRadius: BorderRadius.circular(radius),
      ),
      child: size >= 32 && mediaId == null
          ? Icon(iconFor(category), color: Colors.white, size: size * 0.45)
          : null,
    );
    final p = path;
    if (mediaId == null && p != null && category == FileCategory.photo && !p.startsWith('content://')) {
      final dpr = MediaQuery.devicePixelRatioOf(context);
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.file(
          File(p),
          width: size,
          height: size,
          fit: BoxFit.cover,
          cacheWidth: (size * dpr).round(),
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => placeholder,
        ),
      );
    }
    final id = mediaId;
    if (id == null) return placeholder;
    final thumb = ref.watch(thumbnailProvider(id));
    final bytes = thumb.value;
    if (bytes == null) return placeholder;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.memory(
        bytes,
        width: size,
        height: size,
        fit: BoxFit.cover,
        gaplessPlayback: true,
      ),
    );
  }
}
