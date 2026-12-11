import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import '../../../transfer/domain/usecases/transfer_usecases.dart';
import '../providers/profile_provider.dart';
import '../../../../core/l10n/l10n.dart';

final _saveRootProvider = FutureProvider<String>(
  (ref) => sl<GetSaveLocation>()(const NoParams()),
);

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
                    value: tr.quickieFolder,
                    onTap: () => showDialog<void>(
                      context: context,
                      builder: (c) => AlertDialog(
                        title: Text(tr.saveLocation),
                        content: Text(
                          tr.saveLocationExplain(root ?? '…'),
                        ),
                        actions: [TextButton(onPressed: () => Navigator.of(c).pop(), child: Text(tr.ok))],
                      ),
                    ),
                  ),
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
