import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quickie_core/quickie_core.dart' show formatCode;

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/pill_button.dart';
import '../../../../core/widgets/q_avatar.dart';
import '../../../../core/widgets/qr_view.dart';
import '../../../connectivity/domain/entities/connection_status.dart';
import '../../../connectivity/domain/usecases/connectivity_usecases.dart';
import '../../../connectivity/presentation/providers/connectivity_provider.dart';
import '../../../files/presentation/providers/media_providers.dart';
import '../../../transfer/domain/entities/transfer_view.dart';
import '../../../transfer/presentation/providers/transfer_providers.dart';
import '../../domain/entities/group_state.dart';
import '../providers/group_providers.dart';
import '../../../../core/l10n/l10n.dart';

/// 4.3 Group Share: join by QR or code, up to 8 people, one send for all.
class GroupShareScreen extends ConsumerStatefulWidget {
  const GroupShareScreen({super.key});

  @override
  ConsumerState<GroupShareScreen> createState() => _GroupShareScreenState();
}

class _GroupShareScreenState extends ConsumerState<GroupShareScreen> {
  bool _sending = false;

  Future<void> _pickFiles() async {
    ref.read(sendFlowProvider.notifier).set(const SendFlow(purpose: SendPurpose.group));
    await context.push(Routes.select);
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    final r = await ref.read(groupHostProvider.notifier).send(ref.read(selectionProvider).list);
    if (!mounted) return;
    setState(() => _sending = false);
    r.fold((_) {
      ref.read(selectionProvider.notifier).clear();
      ref.read(sendFlowProvider.notifier).reset();
    }, (f) => showSnack(context, f.message));
  }

  Future<void> _directLink() async {
    final perm = await ref.read(requestPermissionProvider)(AppPermission.hotspot);
    if (!perm.ok) return;
    final problem = await ref.read(groupHostProvider.notifier).startDirectLink();
    if (problem != null && mounted) showSnack(context, problem);
  }

  void _invite(GroupHostState s) {
    showModalBottomSheet<void>(
      context: context,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(tr.inviteToYourGroup, style: AppText.h3),
              const SizedBox(height: 8),
              Text(
                tr.inviteToGroupExplain,
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(color: c.q.muted),
              ),
              const SizedBox(height: 14),
              Text(formatCode(s.code), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: 4, color: AppColors.purple)),
              if (s.hotspotSsid == null) ...[
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () {
                    Navigator.of(c).pop();
                    _directLink();
                  },
                  child: Text(tr.differentWifiStartDirectLink),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final state = ref.watch(groupHostProvider);
    final s = state.value;
    final selection = ref.watch(selectionProvider);
    final transfers = s == null
        ? const <TransferView>[]
        : [
            for (final id in s.transferIds)
              ?ref.watch(transferByIdProvider(id)),
          ];

    return Scaffold(
      body: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.purpleGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  QTopBar(
                    title: tr.groupShare,
                    onDark: true,
                    onBack: () => context.pop(),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        tr.nFiles(selection.files.length),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: q.surface, borderRadius: BorderRadius.circular(20)),
                      child: s == null
                          ? const SizedBox(height: 96, child: Center(child: CircularProgressIndicator()))
                          : Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: q.border),
                                  ),
                                  child: QrView(data: s.qrData, size: 92, badgeColor: AppColors.purple),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(tr.friendsTapReceiveAndScan, style: AppText.small.copyWith(color: q.muted)),
                                      const SizedBox(height: 4),
                                      Text(
                                        formatCode(s.code),
                                        style: const TextStyle(
                                          color: AppColors.purple,
                                          fontSize: 24,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 2,
                                        ),
                                      ),
                                      if (s.hotspotSsid != null)
                                        Text(
                                          tr.directLinkName(s.hotspotSsid!),
                                          style: AppText.tiny.copyWith(color: q.muted),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              children: [
                if (s != null && !s.sending) ...[
                  SectionHeader(
                    title: tr.joinedCount(s.members.length),
                    trailing: Text(tr.upTo8People, style: AppText.small.copyWith(color: q.muted)),
                  ),
                  const SizedBox(height: 10),
                  QCard(
                    child: Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      children: [
                        for (final m in s.members)
                          _Member(
                            label: m.name,
                            child: QAvatar(name: m.name, colorIndex: m.colorIndex, size: 52, online: true),
                          ),
                        for (var i = 0; i < s.joining; i++)
                          _Member(
                            label: tr.joining,
                            child: SizedBox(
                              width: 52,
                              height: 52,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.purple),
                            ),
                          ),
                        if (s.members.length < 8)
                          _Member(
                            label: tr.invite,
                            color: AppColors.purple,
                            onTap: () => _invite(s),
                            child: Container(
                              width: 52,
                              height: 52,
                              decoration: const BoxDecoration(color: AppColors.purpleTint, shape: BoxShape.circle),
                              child: const Icon(Icons.add_rounded, color: AppColors.purple),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  QCard(
                    child: Row(
                      children: [
                        const IconTile(icon: Icons.bolt_rounded, color: AppColors.purple, size: 34),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            tr.everyoneGetsFilesAtOnce,
                            style: AppText.small.copyWith(color: q.muted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (s != null && s.sending) ...[
                  SectionHeader(title: tr.sendingToEveryone),
                  const SizedBox(height: 10),
                  QCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Column(
                      children: [
                        for (final t in transfers)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                QAvatar(name: t.peerName, colorIndex: t.peerColor, size: 40),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(t.peerName, style: AppText.title.copyWith(fontSize: 14)),
                                      const SizedBox(height: 6),
                                      QProgressBar(
                                        value: t.fraction,
                                        color: t.status == TStatus.failed ? AppColors.red : AppColors.purple,
                                        height: 5,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  switch (t.status) {
                                    TStatus.completed => tr.done,
                                    TStatus.failed => tr.failed,
                                    TStatus.declined => tr.declined,
                                    TStatus.cancelled => tr.cancelled,
                                    _ => '${(t.fraction * 100).floor()}%',
                                  },
                                  style: AppText.tiny.copyWith(
                                    fontSize: 12,
                                    color: t.status == TStatus.completed ? AppColors.green : AppColors.purple,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: s != null && s.sending
                  ? PillButton(
                      label: transfers.every((t) => t.status.isFinished) ? tr.done : tr.sending,
                      style: PillStyle.purple,
                      onPressed: transfers.every((t) => t.status.isFinished) ? () => context.pop() : null,
                    )
                  : selection.files.isEmpty
                  ? PillButton(
                      label: tr.chooseFiles,
                      style: PillStyle.purple,
                      onPressed: s == null ? null : _pickFiles,
                    )
                  : PillButton(
                      label: s == null || s.members.isEmpty
                          ? tr.waitingForPeopleToJoin
                          : tr.sendToNPeople(s.members.length),
                      style: PillStyle.purple,
                      loading: _sending,
                      trailingIcon: Icons.arrow_forward_rounded,
                      onPressed: s == null || s.members.isEmpty ? null : _send,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Member extends StatelessWidget {
  const _Member({required this.child, required this.label, this.color, this.onTap});
  final Widget child;
  final String label;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: SizedBox(
      width: 60,
      child: Column(
        children: [
          child,
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.small.copyWith(fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    ),
  );
}
