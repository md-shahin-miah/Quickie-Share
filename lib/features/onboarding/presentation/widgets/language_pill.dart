import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../profile/presentation/providers/profile_provider.dart';

/// Languages the app ships. Only English is translated so far; the others
/// are listed so the picker's shape is final, and marked as coming soon.
const kLanguages = <(String, String, bool)>[
  ('en', 'English', true),
  ('bn', 'বাংলা', false),
  ('hi', 'हिन्दी', false),
  ('id', 'Bahasa Indonesia', false),
  ('ur', 'اردو', false),
  ('pt', 'Português', false),
];

String languageName(String code) =>
    kLanguages.firstWhere((l) => l.$1 == code, orElse: () => kLanguages.first).$2;

Future<void> showLanguagePicker(BuildContext context, WidgetRef ref) async {
  final current = ref.read(profileProvider).language;
  final picked = await showModalBottomSheet<String>(
    context: context,
    builder: (c) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('Language', style: AppText.h3),
          ),
          for (final l in kLanguages)
            ListTile(
              enabled: l.$3,
              title: Text(l.$2, style: AppText.title),
              subtitle: l.$3 ? null : const Text('Coming soon'),
              trailing: l.$1 == current ? const Icon(Icons.check_rounded) : null,
              onTap: () => Navigator.of(c).pop(l.$1),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  if (picked != null) {
    await ref.read(profileProvider.notifier).update((p) => p.copyWith(language: picked));
  }
}

class LanguagePill extends ConsumerWidget {
  const LanguagePill({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(profileProvider.select((p) => p.language));
    return Material(
      color: Colors.black.withValues(alpha: 0.18),
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => showLanguagePicker(context, ref),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.language_rounded, color: Colors.white, size: 16),
              const SizedBox(width: 6),
              Text(
                languageName(lang),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
              const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
