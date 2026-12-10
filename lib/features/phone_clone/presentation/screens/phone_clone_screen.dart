import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/pill_button.dart';
import '../../../../core/widgets/q_avatar.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../../transfer/domain/entities/nearby_device.dart';
import '../../../transfer/domain/entities/pairing.dart';
import '../../../transfer/presentation/providers/transfer_providers.dart';
import '../../domain/entities/clone.dart';
import '../providers/phone_clone_provider.dart';

/// 4.1 Phone Clone: old phone to new, pick categories, size and time, apps
/// from Play. Apps are reinstalled from the Play Store, never copied.
class PhoneCloneScreen extends ConsumerWidget {
  const PhoneCloneScreen({super.key});

  String _count(int n) {
    final s = n.toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
      b.write(s[i]);
    }
    return b.toString();
  }

  Future<void> _chooseTarget(BuildContext context, WidgetRef ref) async {
    final target = await showModalBottomSheet<SendTarget>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _NewPhonePicker(),
    );
    if (target != null) ref.read(phoneCloneProvider.notifier).setTarget(target);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = context.q;
    final profile = ref.watch(profileProvider);
    final s = ref.watch(phoneCloneProvider);
    final n = ref.read(phoneCloneProvider.notifier);
    final (bytes, time) = ref.watch(cloneEstimateProvider);
    final inv = s.inventory;
    final cats = s.categories;

    Future<void> start() async {
      if (s.target == null) {
        await _chooseTarget(context, ref);
        return;
      }
      final r = await n.start();
      if (!context.mounted) return;
      r.fold((id) {
        context.go(Routes.home);
        context.push(Routes.transfer(id));
      }, (f) => showSnack(context, f.message));
    }

    String media(MediaTotals t, String unit) =>
        s.loading ? '…' : '${_count(t.count)} $unit · ${Fmt.bytes(t.bytes)}';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            QTopBar(title: 'Phone Clone', onBack: () => context.pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                children: [
                  GestureDetector(
                    onTap: () => _chooseTarget(context, ref),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.blueTint,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        children: [
                          _Phone(label: 'Old phone', name: profile.deviceModel, filled: false),
                          Expanded(
                            child: Column(
                              children: [
                                const _DashedArrow(),
                                const SizedBox(height: 8),
                                s.target != null
                                    ? const StatusPill(
                                        text: 'Connected',
                                        color: Color(0xFF15803D),
                                        background: AppColors.greenTint,
                                        dot: true,
                                      )
                                    : const StatusPill(
                                        text: 'Choose new phone',
                                        color: AppColors.primary,
                                        background: Colors.white,
                                      ),
                              ],
                            ),
                          ),
                          _Phone(
                            label: 'New phone',
                            name: s.target?.displayName ?? 'Tap to pick',
                            filled: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SectionHeader(
                    title: 'Choose what to copy',
                    action: 'Clear all',
                    onAction: cats.isEmpty ? null : n.clearAll,
                  ),
                  const SizedBox(height: 8),
                  QCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    child: Column(
                      children: [
                        _Row(
                          icon: Icons.image_rounded,
                          color: AppColors.green,
                          title: 'Photos',
                          subtitle: media(inv.photos, 'items'),
                          checked: cats.contains(CloneCategory.photos),
                          onTap: () => n.toggle(CloneCategory.photos),
                        ),
                        const Divider(),
                        _Row(
                          icon: Icons.videocam_rounded,
                          color: const Color(0xFFEF4565),
                          title: 'Videos',
                          subtitle: media(inv.videos, 'items'),
                          checked: cats.contains(CloneCategory.videos),
                          onTap: () => n.toggle(CloneCategory.videos),
                        ),
                        const Divider(),
                        _Row(
                          icon: Icons.music_note_rounded,
                          color: AppColors.purple,
                          title: 'Music',
                          subtitle: media(inv.music, 'songs'),
                          checked: cats.contains(CloneCategory.music),
                          onTap: () => n.toggle(CloneCategory.music),
                        ),
                        const Divider(),
                        _Row(
                          icon: Icons.person_rounded,
                          color: const Color(0xFF06B6D4),
                          title: 'Contacts',
                          subtitle: inv.contacts == null
                              ? 'Tap to allow access'
                              : '${_count(inv.contacts!)} people',
                          checked: inv.contacts != null && cats.contains(CloneCategory.contacts),
                          onTap: inv.contacts == null ? n.allowContacts : () => n.toggle(CloneCategory.contacts),
                        ),
                        const Divider(),
                        const _Row(
                          icon: Icons.chat_bubble_rounded,
                          color: AppColors.primary,
                          title: 'Messages',
                          subtitle: 'Coming soon',
                          checked: false,
                        ),
                        const Divider(),
                        _Row(
                          icon: Icons.description_rounded,
                          color: const Color(0xFFF59E0B),
                          title: 'Documents',
                          subtitle: s.documents.isEmpty
                              ? 'Tap to pick files'
                              : '${_count(s.documents.length)} files · ${Fmt.bytes(s.documentBytes)}',
                          checked: s.documents.isNotEmpty && cats.contains(CloneCategory.documents),
                          onTap: s.documents.isEmpty
                              ? n.pickDocuments
                              : () => n.toggle(CloneCategory.documents),
                        ),
                        const Divider(),
                        _Row(
                          icon: Icons.grid_view_rounded,
                          color: const Color(0xFF64748B),
                          title: 'Apps',
                          subtitle: s.loading ? '…' : '${inv.apps} apps · from Play Store',
                          checked: cats.contains(CloneCategory.apps),
                          onTap: () => n.toggle(CloneCategory.apps),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Apps are reinstalled fresh from the Play Store.',
                    style: AppText.small.copyWith(color: q.muted),
                  ),
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: q.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 20, offset: const Offset(0, -6)),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              s.preparing ? 'Getting files ready…' : '${Fmt.bytes(bytes)} to copy',
                              style: AppText.h3.copyWith(fontSize: 16),
                            ),
                            Text(
                              'About ${time.inMinutes < 1 ? 1 : time.inMinutes} min · nothing uploaded',
                              style: AppText.small.copyWith(color: q.muted),
                            ),
                          ],
                        ),
                      ),
                      PillButton(
                        label: s.target == null ? 'Choose phone' : 'Start Clone',
                        expand: false,
                        height: 50,
                        loading: s.preparing,
                        onPressed: cats.isEmpty ? null : start,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lists phones with Receive open, or scans the new phone's code.
class _NewPhonePicker extends ConsumerWidget {
  const _NewPhonePicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = context.q;
    final devices = ref.watch(nearbyProvider).where((d) => d.canReceive && d.mode != DeviceMode.group).toList();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Connect your new phone', style: AppText.h3),
            const SizedBox(height: 4),
            Text(
              'On the new phone, install Quickie, open it and tap Receive.',
              style: AppText.small.copyWith(color: q.muted),
            ),
            const SizedBox(height: 12),
            if (devices.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 18),
                child: Center(child: CircularProgressIndicator()),
              ),
            for (final d in devices)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: QAvatar(name: d.name, colorIndex: d.colorIndex, size: 42),
                title: Text(d.name, style: AppText.title),
                subtitle: Text(d.sameNetwork ? 'Same Wi-Fi, fastest' : 'Direct link'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).pop(NearbyTarget(d)),
              ),
            const SizedBox(height: 8),
            PillButton(
              label: 'Scan the new phone\'s code',
              icon: Icons.qr_code_scanner_rounded,
              style: PillStyle.soft,
              height: 48,
              onPressed: () async {
                final target = await context.push<SendTarget>('${Routes.scan}?pick=1');
                if (target != null && context.mounted) Navigator.of(context).pop(target);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedArrow extends StatelessWidget {
  const _DashedArrow();
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var i = 0; i < 7; i++)
        Container(
          width: 6,
          height: 2,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          color: AppColors.primary,
        ),
      const Icon(Icons.chevron_right_rounded, color: AppColors.primary, size: 18),
    ],
  );
}

class _Phone extends StatelessWidget {
  const _Phone({required this.label, required this.name, required this.filled});
  final String label;
  final String name;
  final bool filled;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 92,
    child: Column(
      children: [
        Container(
          width: 34,
          height: 56,
          decoration: BoxDecoration(
            color: filled ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: filled ? AppColors.primary : const Color(0xFF94A3B8), width: 2),
          ),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: 10,
              height: 2,
              margin: const EdgeInsets.only(bottom: 5),
              color: filled ? Colors.white : const Color(0xFF94A3B8),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: AppText.tiny.copyWith(color: context.q.muted)),
        Text(
          name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppText.tiny.copyWith(color: context.q.ink, fontSize: 12, fontWeight: FontWeight.w800),
        ),
      ],
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.checked,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool checked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              IconTile(icon: icon, color: color, size: 38, solid: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.title.copyWith(fontSize: 14)),
                    Text(subtitle, style: AppText.small.copyWith(color: context.q.muted)),
                  ],
                ),
              ),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: checked ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: checked ? AppColors.primary : context.q.border, width: 2),
                ),
                child: checked ? const Icon(Icons.check_rounded, color: Colors.white, size: 16) : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
