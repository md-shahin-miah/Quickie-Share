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
import '../../../../core/l10n/l10n.dart';

/// 4.1 Phone Clone: old phone to new, pick categories, size and time, apps
/// from Play. Apps are reinstalled from the Play Store, never copied.
class PhoneCloneScreen extends ConsumerWidget {
  const PhoneCloneScreen({super.key});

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

    String media(MediaTotals t, String Function(int) unit) =>
        s.loading ? '…' : '${unit(t.count)} · ${Fmt.bytes(t.bytes)}';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            QTopBar(title: tr.phoneClone, onBack: () => context.pop()),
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
                          _Phone(label: tr.oldPhone, name: profile.deviceModel, filled: false),
                          Expanded(
                            child: Column(
                              children: [
                                const _DashedArrow(),
                                const SizedBox(height: 8),
                                s.target != null
                                    ? StatusPill(
                                        text: tr.connected,
                                        color: Color(0xFF15803D),
                                        background: AppColors.greenTint,
                                        dot: true,
                                      )
                                    : StatusPill(
                                        text: tr.chooseNewPhone,
                                        color: AppColors.primary,
                                        background: Colors.white,
                                      ),
                              ],
                            ),
                          ),
                          _Phone(
                            label: tr.newPhone,
                            name: s.target?.displayName ?? tr.tapToPick,
                            filled: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SectionHeader(
                    title: tr.chooseWhatToCopy,
                    action: tr.clearAll,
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
                          title: tr.tabPhotos,
                          subtitle: media(inv.photos, tr.nItems),
                          checked: cats.contains(CloneCategory.photos),
                          onTap: () => n.toggle(CloneCategory.photos),
                        ),
                        const Divider(),
                        _Row(
                          icon: Icons.videocam_rounded,
                          color: const Color(0xFFEF4565),
                          title: tr.tabVideos,
                          subtitle: media(inv.videos, tr.nItems),
                          checked: cats.contains(CloneCategory.videos),
                          onTap: () => n.toggle(CloneCategory.videos),
                        ),
                        const Divider(),
                        _Row(
                          icon: Icons.music_note_rounded,
                          color: AppColors.purple,
                          title: tr.tabMusic,
                          subtitle: media(inv.music, tr.nSongs),
                          checked: cats.contains(CloneCategory.music),
                          onTap: () => n.toggle(CloneCategory.music),
                        ),
                        const Divider(),
                        _Row(
                          icon: Icons.person_rounded,
                          color: const Color(0xFF06B6D4),
                          title: tr.tabContacts,
                          subtitle: inv.contacts == null
                              ? tr.tapToAllowAccess
                              : tr.nPeople(inv.contacts!),
                          checked: inv.contacts != null && cats.contains(CloneCategory.contacts),
                          onTap: inv.contacts == null ? n.allowContacts : () => n.toggle(CloneCategory.contacts),
                        ),
                        const Divider(),
                        _Row(
                          icon: Icons.chat_bubble_rounded,
                          color: AppColors.primary,
                          title: tr.messages,
                          subtitle: tr.comingSoon,
                          checked: false,
                        ),
                        const Divider(),
                        _Row(
                          icon: Icons.description_rounded,
                          color: const Color(0xFFF59E0B),
                          title: tr.kindDocuments,
                          subtitle: s.documents.isEmpty
                              ? tr.tapToPickFiles
                              : '${tr.nFiles(s.documents.length)} · ${Fmt.bytes(s.documentBytes)}',
                          checked: s.documents.isNotEmpty && cats.contains(CloneCategory.documents),
                          onTap: s.documents.isEmpty
                              ? n.pickDocuments
                              : () => n.toggle(CloneCategory.documents),
                        ),
                        const Divider(),
                        _Row(
                          icon: Icons.grid_view_rounded,
                          color: const Color(0xFF64748B),
                          title: tr.tabApps,
                          subtitle: s.loading ? '…' : tr.nAppsFromPlay(inv.apps),
                          checked: cats.contains(CloneCategory.apps),
                          onTap: () => n.toggle(CloneCategory.apps),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tr.appsReinstalledFromPlay,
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
                              s.preparing ? tr.gettingFilesReady : tr.sizeToCopy(Fmt.bytes(bytes)),
                              style: AppText.h3.copyWith(fontSize: 16),
                            ),
                            Text(
                              tr.aboutMinutesNothingUploaded(time.inMinutes < 1 ? 1 : time.inMinutes),
                              style: AppText.small.copyWith(color: q.muted),
                            ),
                          ],
                        ),
                      ),
                      PillButton(
                        label: s.target == null ? tr.choosePhone : tr.startClone,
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
            Text(tr.connectYourNewPhone, style: AppText.h3),
            const SizedBox(height: 4),
            Text(
              tr.connectNewPhoneExplain,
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
                subtitle: Text(d.sameNetwork ? tr.sameWifiFastest : tr.directLink),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).pop(NearbyTarget(d)),
              ),
            const SizedBox(height: 8),
            PillButton(
              label: tr.scanNewPhonesCode,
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
