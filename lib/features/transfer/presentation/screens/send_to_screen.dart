import 'dart:math' as math;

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
import '../../../../core/widgets/radar.dart';
import '../../../files/presentation/providers/media_providers.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../domain/entities/nearby_device.dart';
import '../../domain/entities/pairing.dart';
import '../providers/transfer_providers.dart';
import '../../../../core/l10n/l10n.dart';

/// 2.3 Send to: radar search, nearby phones, QR or browser fallback.
class SendToScreen extends ConsumerStatefulWidget {
  const SendToScreen({super.key});

  @override
  ConsumerState<SendToScreen> createState() => _SendToScreenState();
}

class _SendToScreenState extends ConsumerState<SendToScreen> {
  String? _sendingTo;

  Future<void> _send(SendTarget target, String key) async {
    final selection = ref.read(selectionProvider);
    setState(() => _sendingTo = key);
    final result = await ref.read(sendFilesProvider)(target, selection.list, text: selection.text);
    if (!mounted) return;
    setState(() => _sendingTo = null);
    result.fold((id) {
      ref.read(selectionProvider.notifier).clear();
      ref.read(sendFlowProvider.notifier).reset();
      context.go(Routes.home);
      context.push(Routes.transfer(id));
    }, (f) => showSnack(context, f.message));
  }

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final profile = ref.watch(profileProvider);
    final selection = ref.watch(selectionProvider);
    final devices = ref
        .watch(nearbyProvider)
        .where((d) => d.canReceive && d.mode != DeviceMode.group)
        .toList();
    final size = MediaQuery.sizeOf(context);
    final radarSize = math.min(size.width - 48, 300.0);

    return Scaffold(
      backgroundColor: AppColors.deep,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              QTopBar(
                title: tr.sendTo,
                onDark: true,
                onBack: () => context.pop(),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.description_outlined, color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        selection.files.isEmpty
                            ? tr.aMessage
                            : '${tr.nFiles(selection.files.length)} · ${Fmt.bytes(selection.totalBytes)}'
                                  '${selection.hasText ? ' + ${tr.messageWord}' : ''}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: radarSize + 40,
                child: Center(
                  child: SizedBox(
                    width: radarSize,
                    height: radarSize,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Radar(
                          size: radarSize,
                          sweep: true,
                          child: QAvatar(
                            name: profile.displayName,
                            colorIndex: profile.colorIndex,
                            size: 76,
                            ring: true,
                          ),
                        ),
                        for (var i = 0; i < devices.length && i < 6; i++)
                          _RadarPeer(
                            device: devices[i],
                            index: i,
                            radius: radarSize / 2,
                            onTap: () => _send(NearbyTarget(devices[i]), devices[i].id),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Text(
                devices.isEmpty ? tr.searchingNearbyPhones : tr.tapAPhoneToSend,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: q.surface,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(color: q.border, borderRadius: BorderRadius.circular(2)),
                          ),
                        ),
                        const SizedBox(height: 14),
                        SectionHeader(
                          title: tr.nearbyPhonesCount(devices.length),
                          action: tr.groupShareLower,
                          onAction: () {
                            ref.read(sendFlowProvider.notifier).set(const SendFlow(purpose: SendPurpose.group));
                            context.push(Routes.group);
                          },
                        ),
                        const SizedBox(height: 6),
                        if (devices.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Text(
                              tr.askFriendOpenReceive,
                              style: AppText.body.copyWith(color: q.muted),
                            ),
                          ),
                        for (final d in devices) ...[
                          _DeviceRow(
                            device: d,
                            sending: _sendingTo == d.id,
                            onSend: _sendingTo == null ? () => _send(NearbyTarget(d), d.id) : null,
                          ),
                          if (d != devices.last) const Divider(),
                        ],
                        const SizedBox(height: 14),
                        Center(
                          child: GestureDetector(
                            onTap: () => context.push(Routes.help),
                            child: Text.rich(
                              TextSpan(
                                text: tr.cantFindFriend,
                                children: [
                                  TextSpan(
                                    text: tr.getHelp,
                                    style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800),
                                  ),
                                ],
                              ),
                              style: AppText.small.copyWith(color: q.muted, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Center(
                          child: GestureDetector(
                            onTap: () => context.push('${Routes.sharePc}?to=quickie'),
                            child: Text(
                              tr.shareQuickieHint,
                              style: AppText.small.copyWith(color: AppColors.primary, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: PillButton(
                                label: tr.scanQr,
                                icon: Icons.qr_code_scanner_rounded,
                                style: PillStyle.soft,
                                height: 48,
                                onPressed: () => context.push(Routes.scan),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: PillButton(
                                label: 'iPhone or PC',
                                icon: Icons.desktop_windows_outlined,
                                style: PillStyle.grey,
                                height: 48,
                                onPressed: () {
                                  ref.read(sendFlowProvider.notifier).set(const SendFlow(purpose: SendPurpose.web));
                                  context.push(Routes.sharePc);
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RadarPeer extends StatelessWidget {
  const _RadarPeer({
    required this.device,
    required this.index,
    required this.radius,
    required this.onTap,
  });

  final NearbyDevice device;
  final int index;
  final double radius;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const angles = [-0.9, 2.6, 0.7, -2.4, 1.7, -0.1];
    final a = angles[index % angles.length];
    final r = radius * (index.isEven ? 0.72 : 0.62);
    const s = 56.0;
    return Positioned(
      left: radius + r * math.cos(a) - s / 2,
      top: radius + r * math.sin(a) - s / 2,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            QAvatar(name: device.name, colorIndex: device.colorIndex, size: s, ring: true),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(99)),
              child: Text(
                device.name,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11, color: AppColors.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({required this.device, required this.onSend, required this.sending});
  final NearbyDevice device;
  final VoidCallback? onSend;
  final bool sending;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          QAvatar(name: device.name, colorIndex: device.colorIndex, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(child: Text(device.name, style: AppText.title, overflow: TextOverflow.ellipsis)),
                    if (device.isFriend) ...[
                      const SizedBox(width: 6),
                      StatusPill(text: tr.friendBadge, color: Color(0xFF15803D), background: AppColors.greenTint),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    if (device.model.isNotEmpty) device.model,
                    device.sameNetwork ? tr.sameWifiFastest : tr.directLink,
                  ].join(' · '),
                  style: AppText.small.copyWith(color: q.muted),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          PillButton(label: tr.send, expand: false, height: 38, loading: sending, onPressed: onSend),
        ],
      ),
    );
  }
}
