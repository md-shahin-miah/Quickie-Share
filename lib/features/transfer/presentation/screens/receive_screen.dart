import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quickie_core/quickie_core.dart' show formatCode;

import '../../../../core/entities/hotspot_problem.dart';
import '../../../../core/l10n/hotspot_problem_text.dart';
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
import '../../../connectivity/domain/entities/connection_status.dart';
import '../../../connectivity/presentation/providers/connectivity_provider.dart';
import '../../../connectivity/presentation/widgets/turn_on_sheet.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../domain/entities/pairing.dart';
import '../providers/transfer_providers.dart';
import '../../../../core/l10n/l10n.dart';

/// 3.1 Receive: waiting radar, visibility timer, QR code and short code.
/// Like other sharing apps it opens a hotspot straight away and says so:
/// "Hotspot on" with its name and password, or why it is off with a fix.
class ReceiveScreen extends ConsumerStatefulWidget {
  const ReceiveScreen({super.key});

  @override
  ConsumerState<ReceiveScreen> createState() => _ReceiveScreenState();
}

class _ReceiveScreenState extends ConsumerState<ReceiveScreen> with WidgetsBindingObserver {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tick?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from quick settings with Location (or the permission) turned on,
    // or Wi-Fi off: open the hotspot without another tap.
    if (state != AppLifecycleState.resumed) return;
    final problem = ref.read(receiveModeProvider).value?.hotspotProblem;
    if (problem != null && problem.retryOnReturn) {
      unawaited(ref.read(receiveModeProvider.notifier).retryHotspot());
    }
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
              // Shrinks to fit on small phones instead of overflowing; short
              // screens get a compact row instead of the big radar.
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: box.maxWidth,
                        child: _Header(
                          name: profile.displayName,
                          colorIndex: profile.colorIndex,
                          left: left,
                          compact: MediaQuery.sizeOf(context).height < 700,
                        ),
                      ),
                    ),
                  ),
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
                      loading: () => SizedBox(
                        height: 300,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: 14),
                            Text(tr.hotspotOpening, style: AppText.title),
                          ],
                        ),
                      ),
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

/// The top of Receive: who is waiting and for how long. Tall screens show the
/// radar; short ones (720 x 1280 and the like) a compact row, so the code
/// and the hotspot status below keep their room and the radar is not shrunk
/// to a dot.
class _Header extends StatelessWidget {
  const _Header({
    required this.name,
    required this.colorIndex,
    required this.left,
    required this.compact,
  });

  final String name;
  final int colorIndex;
  final Duration left;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final avatar = QAvatar(
      name: name,
      colorIndex: colorIndex,
      size: compact ? 56 : 82,
      ring: true,
      badge: Container(
        width: compact ? 22 : 26,
        height: compact ? 22 : 26,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 6)],
        ),
        child: Icon(Icons.arrow_downward_rounded, color: AppColors.orange, size: compact ? 14 : 16),
      ),
    );
    final waiting = Text(
      tr.waitingForSender,
      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: compact ? 16 : 18),
    );
    final ask = Text.rich(
      TextSpan(
        children: spansWithName(
          tr.askFriendTapSendAndPick(name),
          name,
          const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      textAlign: compact ? TextAlign.start : TextAlign.center,
      maxLines: compact ? 2 : null,
      overflow: compact ? TextOverflow.ellipsis : null,
      style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: compact ? 12.5 : 13),
    );
    final timer = Container(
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
          Flexible(
            child: Text(
              left.isNegative ? tr.notVisibleTapReceiveAgain : tr.visibleFor(Fmt.countdown(left)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
            ),
          ),
        ],
      ),
    );

    if (compact) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
        child: Row(
          children: [
            avatar,
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [waiting, const SizedBox(height: 2), ask, const SizedBox(height: 8), timer],
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Radar(size: 210, child: avatar),
          const SizedBox(height: 14),
          waiting,
          const SizedBox(height: 4),
          ask,
          const SizedBox(height: 10),
          timer,
        ],
      ),
    );
  }
}

/// The hotspot's Wi-Fi name and password, for joining by hand.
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

class _CodePanel extends ConsumerStatefulWidget {
  const _CodePanel({required this.info});
  final ReceiveInfo info;

  @override
  ConsumerState<_CodePanel> createState() => _CodePanelState();
}

class _CodePanelState extends ConsumerState<_CodePanel> {
  bool _busy = false;

  /// Location or a permission: the turn-on sheet first. Then open again.
  /// Wi-Fi in the way: the system Wi-Fi panel; coming back opens it.
  Future<void> _fix(HotspotProblem problem) async {
    if (problem == HotspotProblem.wifiOn) {
      await ref.read(connectionCheckProvider.notifier).openWifiSettings();
      return;
    }
    setState(() => _busy = true);
    if (problem.fixable) await ensureReadyToConnect(context, ref, ConnectPurpose.receive);
    await ref.read(receiveModeProvider.notifier).retryHotspot();
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final info = widget.info;
    // Short phones (720 x 1280 and the like) get a smaller code.
    final small = MediaQuery.sizeOf(context).height < 700;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(tr.orLetThemScan, style: AppText.title),
        SizedBox(height: small ? 8 : 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: q.border),
          ),
          child: QrView(data: info.qrData, size: small ? 116 : (info.phoneHotspotOn ? 136 : 168)),
        ),
        SizedBox(height: small ? 6 : 10),
        Text(
          formatCode(info.code),
          style: TextStyle(fontSize: small ? 24 : 28, fontWeight: FontWeight.w800, letterSpacing: 4, color: q.ink),
        ),
        SizedBox(height: small ? 6 : 10),
        // The phone's own hotspot is on: phones that join it find this one
        // like on any shared Wi-Fi (Android allows no second hotspot).
        if (info.phoneHotspotOn)
          Container(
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
          )
        else if (info.hasDirectLink && info.hotspotPassphrase != null)
          _HotspotOn(ssid: info.hotspotSsid!, passphrase: info.hotspotPassphrase!)
        else
          _HotspotOff(
            problem: info.hotspotProblem ?? HotspotProblem.failed,
            busy: _busy,
            onFix: () => _fix(info.hotspotProblem ?? HotspotProblem.failed),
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

/// "Hotspot on" with its name and password, as other sharing apps show it,
/// for a phone that joins by hand instead of scanning.
class _HotspotOn extends StatelessWidget {
  const _HotspotOn({required this.ssid, required this.passphrase});
  final String ssid;
  final String passphrase;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.greenTint,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _showWifiDetails(context, ssid, passphrase),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          child: Row(
            children: [
              const Icon(Icons.wifi_tethering_rounded, color: Color(0xFF15803D), size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr.hotspotOn, style: AppText.title.copyWith(fontSize: 14, color: const Color(0xFF166534))),
                    Text(
                      '$ssid · ${tr.wifiPasswordLabel}: $passphrase',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.small.copyWith(color: const Color(0xFF166534)),
                    ),
                  ],
                ),
              ),
              Text(
                tr.show,
                style: AppText.small.copyWith(color: AppColors.primary, fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 6),
            ],
          ),
        ),
      ),
    );
  }
}

/// The hotspot did not open: why, and the fix (turn Location on, allow the
/// permission, turn Wi-Fi off) or Try again.
class _HotspotOff extends StatelessWidget {
  const _HotspotOff({required this.problem, required this.busy, required this.onFix});
  final HotspotProblem problem;
  final bool busy;
  final VoidCallback onFix;

  @override
  Widget build(BuildContext context) {
    final reason = hotspotProblemText(problem);
    final canRetry = problem != HotspotProblem.unsupported && problem != HotspotProblem.blocked;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: AppColors.amberTint,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.amberBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.portable_wifi_off_rounded, color: AppColors.amberText, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr.hotspotOff, style: AppText.title.copyWith(fontSize: 14, color: AppColors.amberText)),
                Text(reason, style: AppText.small.copyWith(color: AppColors.amberText)),
              ],
            ),
          ),
          if (canRetry) ...[
            const SizedBox(width: 8),
            PillButton(
              label: switch (problem) {
                HotspotProblem.wifiOn => tr.turnOffWifi,
                _ when problem.fixable => tr.fix,
                _ => tr.tryAgain,
              },
              expand: false,
              height: 34,
              loading: busy,
              onPressed: onFix,
            ),
          ],
        ],
      ),
    );
  }
}
