import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/pill_button.dart';
import '../../../connectivity/domain/entities/connection_status.dart';
import '../../../connectivity/domain/usecases/connectivity_usecases.dart';
import '../../../connectivity/presentation/providers/connectivity_provider.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../widgets/step_header.dart';
import '../../../../core/l10n/l10n.dart';

/// 1.3 Allow access: the permissions, explained before Android asks. Location
/// only on Android 12 and older, where the hotspot cannot open without it
/// (other sharing apps ask for it there too); never on 13+.
class PermissionsScreen extends ConsumerStatefulWidget {
  const PermissionsScreen({super.key});

  @override
  ConsumerState<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends ConsumerState<PermissionsScreen> {
  bool _busy = false;

  Future<void> _finish({required bool ask}) async {
    setState(() => _busy = true);
    if (ask) {
      final request = ref.read(requestPermissionProvider);
      await request(AppPermission.nearby);
      await request(AppPermission.location);
      await request(AppPermission.media);
    }
    await ref.read(profileProvider.notifier).completeOnboarding();
    // The router redirect takes the user home.
  }

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final status = ref.watch(connectionCheckProvider).value;
    // "Nearby devices" exists from Android 12; location matters on 12 and
    // older. On 11 and older Location takes the Nearby card's place.
    final showLocation = status != null && status.locationNeeded;
    final showNearby = !showLocation || status.nearby != PermissionStatusX.notNeeded;
    return Scaffold(
      backgroundColor: q.surface,
      body: SafeArea(
        child: Column(
          children: [
            StepHeader(step: 1, of: 1, onBack: () => context.pop(), showProgress: false),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                children: [
                  const Center(child: _Illustration()),
                  const SizedBox(height: 24),
                  Text(
                    tr.allowAccessToShare,
                    textAlign: TextAlign.center,
                    style: AppText.h2,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    showNearby && showLocation ? tr.permissionsExplainMany : tr.permissionsExplain,
                    textAlign: TextAlign.center,
                    style: AppText.body.copyWith(color: q.muted),
                  ),
                  const SizedBox(height: 22),
                  if (showNearby) ...[
                    _PermissionCard(
                      icon: Icons.wifi_rounded,
                      color: AppColors.primary,
                      title: tr.nearbyDevices,
                      subtitle: tr.nearbyDevicesExplain,
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (showLocation) ...[
                    _PermissionCard(
                      icon: Icons.location_on_outlined,
                      color: AppColors.orange,
                      title: tr.locationAccess,
                      subtitle: status.locationForHotspot ? tr.locationForHotspotExplain : tr.locationForScanExplain,
                    ),
                    const SizedBox(height: 10),
                  ],
                  _PermissionCard(
                    icon: Icons.image_outlined,
                    color: AppColors.green,
                    title: tr.photosAndFiles,
                    subtitle: tr.photosAndFilesExplain,
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.greenTint,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.verified_user_outlined, color: Color(0xFF15803D), size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            tr.privacyPromise,
                            style: AppText.small.copyWith(
                              color: const Color(0xFF166534),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: PillButton(
                label: tr.allowAndContinue,
                loading: _busy,
                onPressed: () => _finish(ask: true),
              ),
            ),
            TextButton(
              onPressed: _busy ? null : () => _finish(ask: false),
              child: Text(
                tr.maybeLater,
                style: AppText.title.copyWith(color: q.muted),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.q.border),
      ),
      child: Row(
        children: [
          IconTile(icon: icon, color: color, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.title),
                const SizedBox(height: 2),
                Text(subtitle, style: AppText.small.copyWith(color: context.q.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration();
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      height: 150,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: const BoxDecoration(color: AppColors.blueTint, shape: BoxShape.circle),
          ),
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: 52,
            height: 84,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary, width: 3),
            ),
            child: const Icon(Icons.wifi_rounded, color: AppColors.primary, size: 26),
          ),
          Positioned(
            right: 14,
            top: 10,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: AppColors.green,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: const Icon(Icons.check_rounded, color: Colors.white, size: 16),
            ),
          ),
          Positioned(
            left: 16,
            bottom: 26,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: const Color(0xFFFFB547),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
              ),
              child: const Icon(Icons.show_chart_rounded, color: Colors.white, size: 12),
            ),
          ),
        ],
      ),
    );
  }
}
