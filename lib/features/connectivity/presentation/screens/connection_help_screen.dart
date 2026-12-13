import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/pill_button.dart';
import '../../domain/entities/connection_status.dart';
import '../../domain/usecases/connectivity_usecases.dart';
import '../providers/connectivity_provider.dart';
import '../../../../core/l10n/l10n.dart';

/// 3.4 Connection help: checks Wi-Fi, network and permission, and fixes
/// what is off. Location shows as not needed on Android 13+, where it is not;
/// on 12 and older the hotspot needs it, so it is checked like the rest.
class ConnectionHelpScreen extends ConsumerStatefulWidget {
  const ConnectionHelpScreen({super.key});

  @override
  ConsumerState<ConnectionHelpScreen> createState() => _ConnectionHelpScreenState();
}

class _ConnectionHelpScreenState extends ConsumerState<ConnectionHelpScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Coming back from Settings: check again.
    if (state == AppLifecycleState.resumed) {
      ref.read(connectionCheckProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final check = ref.watch(connectionCheckProvider);
    final notifier = ref.read(connectionCheckProvider.notifier);
    final s = check.value;
    final problems = s?.problems ?? 0;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            QTopBar(title: tr.connectionHelp, onBack: () => context.pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                children: [
                  const Center(child: IconTile(icon: Icons.wifi_rounded, color: AppColors.primary, size: 56)),
                  const SizedBox(height: 14),
                  Text(tr.letsGetYouConnected, textAlign: TextAlign.center, style: AppText.h3),
                  const SizedBox(height: 4),
                  Text(
                    s == null
                        ? tr.checkingYourPhone
                        : problems == 0
                        ? tr.checkedAllGood
                        : tr.checkedProblems(problems),
                    textAlign: TextAlign.center,
                    style: AppText.small.copyWith(color: q.muted),
                  ),
                  const SizedBox(height: 18),
                  if (s != null)
                    QCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      child: Column(
                        children: [
                          _CheckRow(
                            icon: Icons.wifi_rounded,
                            title: tr.wifi,
                            ok: s.wifiEnabled,
                            okLabel: tr.on,
                            fixLabel: tr.turnOn,
                            onFix: () => notifier.fix(ConnectItem.wifi),
                          ),
                          const Divider(),
                          if (s.bluetoothSupported) ...[
                            _CheckRow(
                              icon: Icons.bluetooth_rounded,
                              title: tr.bluetooth,
                              subtitle: tr.helpsPhonesFindEachOther,
                              ok: s.bluetoothEnabled,
                              okLabel: tr.on,
                              fixLabel: tr.turnOn,
                              onFix: () => notifier.fix(ConnectItem.bluetooth),
                            ),
                            const Divider(),
                          ],
                          _CheckRow(
                            icon: Icons.smartphone_rounded,
                            title: tr.nearbyDevicesAccess,
                            ok: s.nearby.ok,
                            okLabel: s.nearby == PermissionStatusX.notNeeded ? tr.notNeeded : tr.allowed,
                            fixLabel: tr.allow,
                            onFix: () async {
                              if (s.nearby == PermissionStatusX.permanentlyDenied) {
                                await notifier.openAppSettings();
                              } else {
                                await notifier.request(AppPermission.nearby);
                              }
                            },
                          ),
                          const Divider(),
                          // Android 13+: never needed. 12 and older: the
                          // hotspot (and, on 11 and older, Bluetooth search)
                          // need location access and the Location switch on.
                          if (!s.locationNeeded)
                            _CheckRow(
                              icon: Icons.location_on_outlined,
                              title: tr.location,
                              ok: true,
                              neutral: true,
                              okLabel: tr.notNeeded,
                            )
                          else
                            _CheckRow(
                              icon: Icons.location_on_outlined,
                              title: tr.location,
                              subtitle: s.locationForHotspot ? tr.locationForHotspotExplain : tr.locationForScanExplain,
                              ok: s.location.ok && s.locationOn,
                              okLabel: tr.on,
                              fixLabel: s.location.ok ? tr.turnOn : tr.allow,
                              onFix: () => notifier.fix(
                                s.location.ok ? ConnectItem.locationSwitch : ConnectItem.locationAccess,
                              ),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 14),
                  QCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tr.quickTips, style: AppText.title),
                        const SizedBox(height: 10),
                        _tip(context, 1, tr.tipFriendTapsReceive),
                        _tip(context, 2, tr.tipKeepClose),
                        _tip(context, 3, tr.tipNotSameWifi),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: PillButton(
                label: tr.searchAgain,
                onPressed: () {
                  notifier.refresh();
                  context.pop();
                },
              ),
            ),
            TextButton(
              onPressed: () => context.push(Routes.scan),
              child: Text(
                tr.connectWithQrInstead,
                style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary),
              ),
            ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }

  Widget _tip(BuildContext context, int n, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(color: AppColors.blueTint, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text('$n', style: AppText.tiny.copyWith(color: AppColors.primary)),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: AppText.small.copyWith(color: context.q.muted))),
      ],
    ),
  );
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.icon,
    required this.title,
    required this.ok,
    required this.okLabel,
    this.subtitle,
    this.fixLabel,
    this.onFix,
    this.neutral = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool ok;
  final String okLabel;
  final String? fixLabel;
  final VoidCallback? onFix;
  final bool neutral;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: q.surfaceAlt, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 18, color: q.ink),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.title.copyWith(fontSize: 14)),
                if (subtitle != null) Text(subtitle!, style: AppText.small.copyWith(color: q.muted, fontSize: 11.5)),
              ],
            ),
          ),
          if (ok)
            StatusPill(
              text: okLabel,
              icon: neutral ? null : Icons.check_rounded,
              color: neutral ? q.muted : const Color(0xFF15803D),
              background: neutral ? q.surfaceAlt : AppColors.greenTint,
            )
          else
            PillButton(label: fixLabel ?? tr.fix, expand: false, height: 32, onPressed: onFix),
        ],
      ),
    );
  }
}
