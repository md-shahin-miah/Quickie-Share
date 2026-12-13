import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/q_avatar.dart';
import '../../../connectivity/domain/entities/connection_status.dart';
import '../../../connectivity/presentation/widgets/turn_on_sheet.dart';
import '../../../friends/domain/entities/friend.dart';
import '../../../friends/presentation/providers/friends_provider.dart';
import '../../../history/presentation/providers/history_provider.dart';
import '../../../history/presentation/widgets/history_row.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../../transfer/domain/entities/pairing.dart';
import '../../../transfer/presentation/providers/transfer_providers.dart';
import '../../../../core/l10n/l10n.dart';

/// 2.1 Home: big Send and Receive, quick tools, one-tap friends, recent
/// transfers. No banner, no card, no promo slot.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _startSend(BuildContext context, WidgetRef ref, [SendFlow flow = const SendFlow()]) {
    ref.read(sendFlowProvider.notifier).set(flow);
    context.push(Routes.select);
  }

  /// Like other sharing apps: what the hotspot needs (Location on Android 12
  /// and older, permissions, Bluetooth) is turned on first.
  Future<void> _openReceive(BuildContext context, WidgetRef ref) async {
    await ensureReadyToConnect(context, ref, ConnectPurpose.receive);
    if (context.mounted) context.push(Routes.receive);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final friends = ref.watch(friendsProvider);
    final nearby = ref.watch(nearbyProvider);
    final history = ref.watch(historyProvider);
    final online = {for (final d in nearby) d.id};
    final q = context.q;

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Stack(
            // The Quick tools card sits on the header's bottom edge; let its
            // shadow fall below instead of being cut off flat.
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 352,
                decoration: const BoxDecoration(
                  gradient: AppColors.headerGradient,
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
                ),
              ),
              Positioned(
                top: -60,
                right: -60,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
              ),
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Quickie',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 22,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF4ADE80),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        tr.deviceReadyToShare(profile.deviceModel),
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.white.withValues(alpha: 0.85),
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Material(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => context.push(Routes.scan),
                              child: const SizedBox(
                                width: 44,
                                height: 44,
                                child: Icon(Icons.qr_code_scanner_rounded, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _BigAction(
                            icon: Icons.arrow_upward_rounded,
                            color: AppColors.primary,
                            label: tr.send,
                            onTap: () => _startSend(context, ref),
                          ),
                          _BigAction(
                            icon: Icons.arrow_downward_rounded,
                            color: AppColors.orange,
                            label: tr.receive,
                            onTap: () => _openReceive(context, ref),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _QuickTools(
                        onClone: () => context.push(Routes.phoneClone),
                        onPc: () => context.push(Routes.sharePc),
                        onGroup: () => context.push(Routes.group),
                        onIphone: () => context.push('${Routes.sharePc}?to=iphone'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
            child: SectionHeader(
              title: tr.friends,
              trailing: Text(
                friends.isEmpty ? '' : tr.tapToSendInOneStep,
                style: AppText.small.copyWith(color: q.muted),
              ),
            ),
          ),
          SizedBox(
            height: 92,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              children: [
                for (final f in friends)
                  _FriendChip(
                    friend: f,
                    online: online.contains(f.id),
                    onTap: () => _startSend(
                      context,
                      ref,
                      SendFlow(purpose: SendPurpose.target, target: FriendTarget(f)),
                    ),
                  ),
                _AddChip(
                  hint: friends.isEmpty,
                  onTap: () => _showAddFriend(context),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
            child: SectionHeader(
              title: tr.recentTransfers,
              action: history.isEmpty ? null : tr.seeAll,
              onAction: () => context.go(Routes.history),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: history.isEmpty
                ? QCard(
                    child: Row(
                      children: [
                        IconTile(icon: Icons.swap_vert_rounded, color: AppColors.primary, size: 40),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            tr.yourTransfersShowHere,
                            style: AppText.body.copyWith(color: q.muted),
                          ),
                        ),
                      ],
                    ),
                  )
                : QCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    child: Column(
                      children: [
                        for (var i = 0; i < history.length && i < 3; i++) ...[
                          if (i > 0) const Divider(),
                          HistoryRow(record: history[i]),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _showAddFriend(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr.addAFriend, style: AppText.h3),
              const SizedBox(height: 8),
              Text(
                tr.addFriendExplain,
                style: AppText.body.copyWith(color: context.q.muted),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(c).pop();
                        context.push(Routes.scan);
                      },
                      icon: const Icon(Icons.qr_code_scanner_rounded),
                      label: Text(tr.scanTheirCode),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(c).pop();
                        context.push(Routes.receive);
                      },
                      icon: const Icon(Icons.qr_code_rounded),
                      label: Text(tr.showMyCode),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BigAction extends StatelessWidget {
  const _BigAction({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 104,
            height: 104,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.18),
            ),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(icon, color: color, size: 38),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}

class _QuickTools extends StatelessWidget {
  const _QuickTools({
    required this.onClone,
    required this.onPc,
    required this.onGroup,
    required this.onIphone,
  });

  final VoidCallback onClone;
  final VoidCallback onPc;
  final VoidCallback onGroup;
  final VoidCallback onIphone;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    Widget tool(IconData icon, Color color, String label, VoidCallback onTap) => Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              IconTile(icon: icon, color: color, size: 46),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: AppText.tiny.copyWith(color: q.ink, fontSize: 11.5),
              ),
            ],
          ),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
      decoration: BoxDecoration(
        color: q.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          // A soft, blue-tinted shadow that fades out under the card.
          BoxShadow(
            color: const Color(0xFF1E3A8A).withValues(alpha: 0.12),
            blurRadius: 28,
            spreadRadius: -6,
            offset: const Offset(0, 14),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 6, bottom: 10),
            child: Text(tr.quickTools, style: AppText.title),
          ),
          Row(
            children: [
              tool(Icons.phonelink_rounded, AppColors.green, tr.phoneClone, onClone),
              tool(Icons.desktop_windows_outlined, AppColors.primary, tr.shareToPc, onPc),
              tool(Icons.groups_rounded, AppColors.purple, tr.groupShare, onGroup),
              tool(Icons.phone_iphone_rounded, AppColors.ink, tr.toIphone, onIphone),
            ],
          ),
        ],
      ),
    );
  }
}

class _FriendChip extends StatelessWidget {
  const _FriendChip({required this.friend, required this.online, required this.onTap});
  final Friend friend;
  final bool online;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          children: [
            QAvatar(name: friend.name, colorIndex: friend.colorIndex, size: 54, online: online),
            const SizedBox(height: 6),
            SizedBox(
              width: 64,
              child: Text(
                friend.name,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: AppText.small.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddChip extends StatelessWidget {
  const _AddChip({required this.onTap, required this.hint});
  final VoidCallback onTap;
  final bool hint;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: q.muted.withValues(alpha: 0.5), width: 1.5),
                  ),
                  child: Icon(Icons.add_rounded, color: q.muted),
                ),
                const SizedBox(height: 6),
                Text(tr.add, style: AppText.small.copyWith(color: q.muted, fontWeight: FontWeight.w700)),
              ],
            ),
            if (hint)
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 8),
                child: SizedBox(
                  width: 200,
                  child: Text(
                    tr.friendsYouSaveAppearHere,
                    style: AppText.small.copyWith(color: q.muted),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
