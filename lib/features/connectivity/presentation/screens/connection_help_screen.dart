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

/// 3.4 Connection help: checks Wi-Fi, network and permission, and fixes
/// what is off. Location is shown as not needed, because it is not.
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
            QTopBar(title: 'Connection help', onBack: () => context.pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                children: [
                  const Center(child: IconTile(icon: Icons.wifi_rounded, color: AppColors.primary, size: 56)),
                  const SizedBox(height: 14),
                  const Text("Let's get you connected", textAlign: TextAlign.center, style: AppText.h3),
                  const SizedBox(height: 4),
                  Text(
                    s == null
                        ? 'Checking your phone…'
                        : problems == 0
                        ? 'We checked your phone. Everything looks right.'
                        : 'We checked your phone. ${problems == 1 ? 'One thing needs' : '$problems things need'} fixing.',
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
                            title: 'Wi-Fi',
                            ok: s.wifiEnabled,
                            okLabel: 'On',
                            fixLabel: 'Turn on',
                            onFix: notifier.openWifiSettings,
                          ),
                          const Divider(),
                          if (s.bluetoothSupported) ...[
                            _CheckRow(
                              icon: Icons.bluetooth_rounded,
                              title: 'Bluetooth',
                              subtitle: 'Helps phones find each other',
                              ok: s.bluetoothEnabled,
                              okLabel: 'On',
                              fixLabel: 'Turn on',
                              onFix: notifier.openBluetoothSettings,
                            ),
                            const Divider(),
                          ],
                          _CheckRow(
                            icon: Icons.smartphone_rounded,
                            title: 'Nearby devices access',
                            ok: s.nearby.ok,
                            okLabel: s.nearby == PermissionStatusX.notNeeded ? 'Not needed' : 'Allowed',
                            fixLabel: 'Allow',
                            onFix: () async {
                              if (s.nearby == PermissionStatusX.permanentlyDenied) {
                                await notifier.openAppSettings();
                              } else {
                                await notifier.request(AppPermission.nearby);
                              }
                            },
                          ),
                          const Divider(),
                          const _CheckRow(
                            icon: Icons.location_on_outlined,
                            title: 'Location',
                            ok: true,
                            neutral: true,
                            okLabel: 'Not needed',
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 14),
                  QCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Quick tips', style: AppText.title),
                        const SizedBox(height: 10),
                        _tip(context, 1, 'Your friend should open Quickie and tap Receive.'),
                        _tip(context, 2, 'Keep both phones within about 10 metres.'),
                        _tip(context, 3, 'Not on the same Wi-Fi? Keep Bluetooth on, or scan the code on their Receive screen.'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: PillButton(
                label: 'Search again',
                onPressed: () {
                  notifier.refresh();
                  context.pop();
                },
              ),
            ),
            TextButton(
              onPressed: () => context.push(Routes.scan),
              child: const Text(
                'Connect with a QR code instead',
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
            PillButton(label: fixLabel ?? 'Fix', expand: false, height: 32, onPressed: onFix),
        ],
      ),
    );
  }
}
