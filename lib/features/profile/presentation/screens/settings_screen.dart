import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/links.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/platform/platform_bridge.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/q_avatar.dart';
import '../../../friends/presentation/providers/friends_provider.dart';
import '../../../history/presentation/providers/history_provider.dart';
import '../../../onboarding/presentation/widgets/language_pill.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../transfer/data/datasources/save_location_data_source.dart';
import '../../../transfer/domain/usecases/transfer_usecases.dart';
import '../providers/profile_provider.dart';
import '../../../../core/l10n/l10n.dart';

final _fastLinkSupportedProvider = FutureProvider<bool>((ref) => sl<PlatformBridge>().fastLinkSupported());

/// High-speed mode switch state (kept in the bridge and preferences).
class _HighSpeedNotifier extends Notifier<bool> {
  @override
  bool build() => sl<PlatformBridge>().highSpeed;

  Future<void> set(bool on) async {
    sl<PlatformBridge>().highSpeed = on;
    await sl<SharedPreferences>().setBool(highSpeedPrefKey, on);
    state = on;
  }
}

final _highSpeedProvider = NotifierProvider<_HighSpeedNotifier, bool>(_HighSpeedNotifier.new);

class _DoneSoundNotifier extends Notifier<bool> {
  @override
  bool build() => sl<PlatformBridge>().doneSound;

  Future<void> set(bool on) async {
    sl<PlatformBridge>().doneSound = on;
    await sl<SharedPreferences>().setBool(doneSoundPrefKey, on);
    state = on;
  }
}

final _doneSoundProvider = NotifierProvider<_DoneSoundNotifier, bool>(_DoneSoundNotifier.new);

final _saveRootProvider = FutureProvider<String>(
  (ref) => sl<GetSaveLocation>()(const NoParams()),
);

String _saveLabel(SaveLocation c) => switch (c) {
  SaveLocation.download => tr.saveDownload,
  SaveLocation.documents => tr.saveDocuments,
  SaveLocation.sdcard => tr.saveSdCard,
};

/// Settings → Save location: the folders this phone offers, with paths.
Future<void> _pickSaveLocation(BuildContext context, String? root) async {
  final source = sl<SaveLocationDataSource>();
  final options = await source.options();
  if (!context.mounted) return;
  final picked = await showModalBottomSheet<SaveLocation>(
    context: context,
    isScrollControlled: true,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: Text(tr.saveLocation, style: AppText.h3),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(tr.saveLocationSubfolders, style: AppText.small.copyWith(color: c.q.muted)),
            ),
            for (final e in options.entries)
              ListTile(
                leading: Icon(
                  e.key == source.choice ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                  color: e.key == source.choice ? AppColors.primary : c.q.muted,
                ),
                title: Text(_saveLabel(e.key), style: AppText.title),
                subtitle: Text(
                  e.key == SaveLocation.sdcard ? '${e.value}\n${tr.sdCardNote}' : e.value,
                  style: AppText.small.copyWith(color: c.q.muted),
                ),
                onTap: () => Navigator.of(c).pop(e.key),
              ),
            if (root != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(tr.savingNowIn(root), style: AppText.tiny.copyWith(color: c.q.muted)),
              ),
          ],
        ),
      ),
    ),
  );
  if (picked != null) await source.setChoice(picked);
}

/// 4.5 Settings: profile, data saved, friends, dark mode, language and privacy.
/// This is the entire settings screen.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = context.q;
    final profile = ref.watch(profileProvider);
    final friends = ref.watch(friendsProvider);
    final totals = ref.watch(historyTotalsProvider);
    final root = ref.watch(_saveRootProvider).value;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          children: [
            Text(tr.settings, style: AppText.h2),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppColors.headerGradient,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.28),
                    blurRadius: 20,
                    spreadRadius: -6,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: [
                  QAvatar(name: profile.displayName, colorIndex: profile.colorIndex, size: 56, ring: true),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(profile.displayName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
                        Text(profile.deviceModel, style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12.5)),
                      ],
                    ),
                  ),
                  Material(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: const StadiumBorder(),
                    child: InkWell(
                      customBorder: const StadiumBorder(),
                      onTap: () => context.push(Routes.editProfile),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        child: Text(tr.edit, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.check_circle_outline_rounded,
                    color: AppColors.green,
                    value: Fmt.bytes(totals.sentBytes + totals.receivedBytes),
                    label: tr.mobileDataSaved,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    icon: Icons.description_outlined,
                    color: AppColors.primary,
                    value: '${totals.files}',
                    label: tr.filesShared,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            QCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Column(
                children: [
                  _SettingRow(
                    icon: Icons.folder_rounded,
                    color: const Color(0xFFF59E0B),
                    title: tr.saveLocation,
                    value: _saveLabel(sl<SaveLocationDataSource>().choice),
                    onTap: () async {
                      await _pickSaveLocation(context, root);
                      ref.invalidate(_saveRootProvider);
                    },
                  ),
                  const Divider(),
                  _SettingRow(
                    icon: Icons.notifications_active_outlined,
                    color: AppColors.green,
                    title: tr.soundWhenDone,
                    trailing: Switch(
                      value: ref.watch(_doneSoundProvider),
                      onChanged: (v) => ref.read(_doneSoundProvider.notifier).set(v),
                    ),
                  ),
                  if (ref.watch(_fastLinkSupportedProvider).value ?? false) ...[
                    const Divider(),
                    _SettingRow(
                      icon: Icons.bolt_rounded,
                      color: AppColors.orange,
                      title: tr.highSpeedMode,
                      value: tr.highSpeedModeHint,
                      trailing: Switch(
                        value: ref.watch(_highSpeedProvider),
                        onChanged: (v) => ref.read(_highSpeedProvider.notifier).set(v),
                      ),
                    ),
                  ],
                  const Divider(),
                  _SettingRow(
                    icon: Icons.group_add_rounded,
                    color: AppColors.purple,
                    title: tr.friends,
                    value: '${friends.length}',
                    onTap: () => context.push(Routes.friends),
                  ),
                  const Divider(),
                  _SettingRow(
                    icon: Icons.dark_mode_rounded,
                    color: const Color(0xFF334155),
                    title: tr.darkMode,
                    trailing: Switch(
                      value: profile.darkMode,
                      onChanged: (v) => ref.read(profileProvider.notifier).update((p) => p.copyWith(darkMode: v)),
                    ),
                  ),
                  const Divider(),
                  _SettingRow(
                    icon: Icons.language_rounded,
                    color: AppColors.primary,
                    title: tr.language,
                    value: languageName(profile.language),
                    onTap: () => showLanguagePicker(context, ref),
                  ),
                  const Divider(),
                  _SettingRow(
                    icon: Icons.shield_outlined,
                    color: AppColors.green,
                    title: tr.privacyAndSecurity,
                    onTap: () => context.push('${Routes.about}?section=privacy'),
                  ),
                  const Divider(),
                  _SettingRow(
                    icon: Icons.policy_outlined,
                    color: AppColors.primary,
                    title: tr.privacyPolicy,
                    onTap: () async {
                      final opened = await sl<PlatformBridge>().openUrl(Links.privacyPolicy);
                      if (!opened && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(tr.openInBrowser(Links.privacyPolicy))),
                        );
                      }
                    },
                  ),
                  const Divider(),
                  // Quickie spreads phone to phone: send the app itself to a
                  // friend who does not have it, with no internet.
                  _SettingRow(
                    icon: Icons.ios_share_rounded,
                    color: AppColors.primary,
                    title: tr.shareQuickie,
                    onTap: () => context.push('${Routes.sharePc}?to=quickie'),
                  ),
                  const Divider(),
                  _SettingRow(
                    icon: Icons.info_outline_rounded,
                    color: q.muted,
                    title: tr.aboutQuickie,
                    value: 'v1.0',
                    onTap: () => context.push(Routes.about),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.icon, required this.color, required this.value, required this.label});
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => QCard(
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconTile(icon: icon, color: color, size: 32),
        const SizedBox(height: 10),
        Text(value, style: AppText.h3.copyWith(fontSize: 17)),
        Text(label, style: AppText.small.copyWith(color: context.q.muted)),
      ],
    ),
  );
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.color,
    required this.title,
    this.value,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            IconTile(icon: icon, color: color, size: 34, solid: true),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: AppText.title.copyWith(fontSize: 14))),
            if (value != null) Text(value!, style: AppText.small.copyWith(color: q.muted)),
            if (trailing != null) trailing! else if (onTap != null) Icon(Icons.chevron_right_rounded, color: q.muted),
          ],
        ),
      ),
    );
  }
}
