import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quickie_core/quickie_core.dart' show formatCode;

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/credential_tile.dart';
import '../../../../core/widgets/pill_button.dart';
import '../../../../core/widgets/q_avatar.dart';
import '../../../../core/widgets/qr_view.dart';
import '../../../../core/widgets/radar.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../domain/entities/pairing.dart';
import '../providers/transfer_providers.dart';
import '../../../../core/l10n/l10n.dart';

/// 3.1 Receive: waiting radar, visibility timer, QR code and short code.
class ReceiveScreen extends ConsumerStatefulWidget {
  const ReceiveScreen({super.key});

  @override
  ConsumerState<ReceiveScreen> createState() => _ReceiveScreenState();
}

class _ReceiveScreenState extends ConsumerState<ReceiveScreen> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final profile = ref.watch(profileProvider);
    final info = ref.watch(receiveModeProvider);
    final data = info.value;
    final left = data == null
        ? const Duration(minutes: 10)
        : data.visibleUntil.difference(DateTime.now());

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              QTopBar(
                title: tr.receive,
                onDark: true,
                onBack: () => context.pop(),
                trailing: CircleIconButton(
                  icon: Icons.help_outline_rounded,
                  onDark: true,
                  onTap: () => context.push(Routes.help),
                ),
              ),
              Expanded(
                flex: 5,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Radar(
                      size: 210,
                      child: QAvatar(
                        name: profile.displayName,
                        colorIndex: profile.colorIndex,
                        size: 82,
                        ring: true,
                        badge: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 6)],
                          ),
                          child: const Icon(Icons.arrow_downward_rounded, color: AppColors.orange, size: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      tr.waitingForSender,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
                    ),
                    const SizedBox(height: 4),
                    Text.rich(
                      TextSpan(
                        children: spansWithName(
                          tr.askFriendTapSendAndPick(profile.displayName),
                          profile.displayName,
                          const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.schedule_rounded, color: Colors.white, size: 14),
                          const SizedBox(width: 6),
                          Text(
                            left.isNegative
                                ? tr.notVisibleTapReceiveAgain
                                : tr.visibleFor(Fmt.countdown(left)),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: q.surface,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
                    child: info.when(
                      loading: () => const SizedBox(height: 300, child: Center(child: CircularProgressIndicator())),
                      error: (e, _) => SizedBox(
                        height: 200,
                        child: Center(child: Text(tr.couldNotStartReceiving('$e'), textAlign: TextAlign.center)),
                      ),
                      data: (d) => _CodePanel(info: d),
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

/// The direct link's Wi-Fi name and password, for joining by hand.
void _showWifiDetails(BuildContext context, String ssid, String passphrase) {
  showModalBottomSheet<void>(
    context: context,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr.joinByHandTitle, style: AppText.h3),
            const SizedBox(height: 6),
            Text(tr.joinByHandExplain, style: AppText.small.copyWith(color: c.q.muted)),
            const SizedBox(height: 12),
            CredentialTile(label: tr.wifiNameLabel, value: ssid),
            const SizedBox(height: 8),
            CredentialTile(label: tr.wifiPasswordLabel, value: passphrase),
          ],
        ),
      ),
    ),
  );
}

class _CodePanel extends StatelessWidget {
  const _CodePanel({required this.info});
  final ReceiveInfo info;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(tr.orLetThemScan, style: AppText.title),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: q.border),
          ),
          child: QrView(data: info.qrData, size: info.phoneHotspotOn ? 136 : 168),
        ),
        const SizedBox(height: 12),
        Text(
          formatCode(info.code),
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: 4, color: q.ink),
        ),
        const SizedBox(height: 4),
        // Off a shared network the QR carries this phone's direct link, and
        // a phone that scans it can also ask over Bluetooth to open one.
        if (!info.phoneHotspotOn && info.hotspotSsid != null && info.hotspotPassphrase != null)
          // For a phone that cannot scan: join the direct link by hand.
          GestureDetector(
            onTap: () => _showWifiDetails(context, info.hotspotSsid!, info.hotspotPassphrase!),
            child: Text(
              tr.showWifiNameAndPassword,
              style: AppText.small.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
            ),
          )
        else if (!info.phoneHotspotOn)
          Text(
            tr.worksWithoutSameWifi,
            style: AppText.small.copyWith(color: q.muted),
          )
        // The phone's own hotspot is on: phones that join it find this one
        // like on any shared Wi-Fi (Android allows no direct link beside it).
        else
          Container(
            margin: const EdgeInsets.only(top: 6),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: AppColors.blueTint, borderRadius: BorderRadius.circular(14)),
            child: Row(
              children: [
                const Icon(Icons.wifi_tethering_rounded, color: AppColors.primary, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(tr.phoneHotspotOnReceive, style: AppText.small.copyWith(color: AppColors.deep)),
                ),
              ],
            ),
          ),
        TextButton(
          onPressed: () => context.push(Routes.scan),
          child: Text(tr.joiningGroupScan),
        ),
        PillButton(
          label: tr.receiveFromIphoneOrPc,
          icon: Icons.phone_iphone_rounded,
          style: PillStyle.grey,
          height: 48,
          onPressed: () => context.push(Routes.sharePc),
        ),
      ],
    );
  }
}
