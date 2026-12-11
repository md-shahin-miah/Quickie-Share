import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../transfer/presentation/widgets/message_card.dart' show messageFontFeatures;
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/pill_button.dart';
import '../../../../core/widgets/qr_view.dart';
import '../../../connectivity/domain/entities/connection_status.dart';
import '../../../connectivity/domain/usecases/connectivity_usecases.dart';
import '../../../connectivity/presentation/providers/connectivity_provider.dart';
import '../../../files/presentation/providers/media_providers.dart';
import '../../../transfer/presentation/providers/transfer_providers.dart';
import '../../domain/entities/web_share_state.dart';
import '../providers/web_share_provider.dart';

/// 4.2 Share to PC (and To iPhone): three steps in any browser, nothing to
/// install on the other side.
class ShareToPcScreen extends ConsumerStatefulWidget {
  const ShareToPcScreen({super.key, this.iphone = false});
  final bool iphone;

  @override
  ConsumerState<ShareToPcScreen> createState() => _ShareToPcScreenState();
}

class _ShareToPcScreenState extends ConsumerState<ShareToPcScreen> {
  @override
  void initState() {
    super.initState();
    // Files picked before arriving here (Send to → iPhone or PC) are offered.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(webShareProvider.future);
      final files = ref.read(selectionProvider).list;
      if (files.isNotEmpty && mounted) {
        ref.read(webShareProvider.notifier).offer(files);
      }
    });
  }

  Future<void> _chooseFiles() async {
    ref.read(sendFlowProvider.notifier).set(const SendFlow(purpose: SendPurpose.web));
    await context.push(Routes.select);
    if (!mounted) return;
    ref.read(webShareProvider.notifier).offer(ref.read(selectionProvider).list);
    ref.read(sendFlowProvider.notifier).reset();
  }

  Future<void> _directLink() async {
    final perm = await ref.read(requestPermissionProvider)(AppPermission.hotspot);
    if (!perm.ok) {
      if (mounted) showSnack(context, 'Quickie needs the Nearby devices permission to start a direct link.');
      return;
    }
    await ref.read(webShareProvider.notifier).startDirectLink();
  }

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final state = ref.watch(webShareProvider);
    final s = state.value;
    final device = widget.iphone ? 'iPhone' : 'computer';

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) ref.read(selectionProvider.notifier).clear();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              QTopBar(title: widget.iphone ? 'Send to iPhone' : 'Share to PC', onBack: () => context.pop()),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  children: [
                    Center(child: _Illustration(iphone: widget.iphone)),
                    const SizedBox(height: 14),
                    Text(
                      widget.iphone ? 'Send files to any iPhone' : 'Send files to any computer',
                      textAlign: TextAlign.center,
                      style: AppText.h3.copyWith(fontSize: 20),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.iphone
                          ? 'No app to install. Works in Safari on any iPhone or iPad.'
                          : 'No app to install. Works in any browser on Windows, Mac or iPhone.',
                      textAlign: TextAlign.center,
                      style: AppText.small.copyWith(color: q.muted),
                    ),
                    const SizedBox(height: 16),
                    if (state.isLoading && s == null)
                      const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
                    else if (s == null)
                      Text('Could not start: ${state.error}', textAlign: TextAlign.center)
                    else
                      _Steps(state: s, device: device, onDirectLink: _directLink),
                    const SizedBox(height: 14),
                    if (s != null)
                      Center(
                        child: s.connected
                            ? const StatusPill(
                                text: 'Connected · the browser can now send and save files',
                                icon: Icons.check_rounded,
                                color: Color(0xFF15803D),
                                background: AppColors.greenTint,
                              )
                            : Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                decoration: BoxDecoration(
                                  color: AppColors.amberTint,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const SizedBox(
                                      width: 12,
                                      height: 12,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.orange),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Waiting for the $device to connect…',
                                      style: AppText.tiny.copyWith(color: AppColors.amberText, fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    if (s != null && s.offeredCount > 0) ...[
                      const SizedBox(height: 14),
                      QCard(
                        child: Row(
                          children: [
                            const IconTile(icon: Icons.upload_rounded, color: AppColors.primary, size: 38),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Sharing ${Fmt.plural(s.offeredCount, 'file')} · ${Fmt.bytes(s.offeredBytes)}${s.downloads > 0 ? ' · ${s.downloads} saved' : ''}',
                                style: AppText.title.copyWith(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (s != null && s.uploads.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      const Text('Received from the browser', style: AppText.title),
                      const SizedBox(height: 8),
                      QCard(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        child: Column(
                          children: [
                            for (final u in s.uploads.reversed)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(u.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.title.copyWith(fontSize: 14)),
                                          const SizedBox(height: 4),
                                          if (!u.done && !u.failed)
                                            QProgressBar(value: u.size == 0 ? 0 : u.received / u.size, height: 4)
                                          else
                                            Text(Fmt.bytes(u.received), style: AppText.small.copyWith(color: q.muted)),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    if (u.done)
                                      const Icon(Icons.check_circle_rounded, color: AppColors.green)
                                    else if (u.failed)
                                      const Icon(Icons.error_rounded, color: AppColors.red),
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
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: PillButton(
                  label: s != null && s.offeredCount > 0 ? 'Change files to share' : 'Choose files to share',
                  onPressed: s == null ? null : _chooseFiles,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps({required this.state, required this.device, required this.onDirectLink});
  final WebShareState state;
  final String device;
  final VoidCallback onDirectLink;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final url = state.primaryUrl;
    Widget step(int n, Widget child) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text('$n', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
        ),
        const SizedBox(width: 12),
        Expanded(child: child),
      ],
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: q.surfaceAlt, borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          step(
            1,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Connect the $device to your Wi-Fi', style: AppText.title.copyWith(fontSize: 14)),
                const SizedBox(height: 2),
                if (state.hotspotSsid != null)
                  Text.rich(
                    TextSpan(
                      text: 'No shared Wi-Fi? Join ',
                      children: [
                        // Typed by hand: no font alternates ("2x" must not become "2×").
                        TextSpan(
                          text: state.hotspotSsid,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontFeatures: messageFontFeatures),
                        ),
                        const TextSpan(text: ', password '),
                        TextSpan(
                          text: state.hotspotPassphrase,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontFeatures: messageFontFeatures),
                        ),
                      ],
                    ),
                    style: AppText.small.copyWith(color: q.muted),
                  ),
                if (state.hotspotSsid != null && state.hotspotPassphrase != null) ...[
                  const SizedBox(height: 10),
                  _QrCard(
                    data: _wifiQr(state.hotspotSsid!, state.hotspotPassphrase!),
                    caption: 'Scan with the $device camera to join',
                    size: 130,
                  ),
                ],
                if (state.hotspotSsid == null)
                  GestureDetector(
                    onTap: onDirectLink,
                    child: Text(
                      'No shared Wi-Fi? Start a direct link',
                      style: AppText.small.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          step(
            2,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Open this address in the browser', style: AppText.title.copyWith(fontSize: 14)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
                  decoration: BoxDecoration(
                    color: q.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.primary, width: 1.6),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SelectableText(
                          url ?? 'Connect to Wi-Fi first',
                          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                      ),
                      PillButton(
                        label: 'Copy',
                        expand: false,
                        height: 36,
                        onPressed: url == null
                            ? null
                            : () {
                                Clipboard.setData(ClipboardData(text: 'http://$url'));
                                showSnack(context, 'Address copied');
                              },
                      ),
                    ],
                  ),
                ),
                if (state.urls.length > 1)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'If that does not open, try ${state.urls.skip(1).join(' or ')}',
                      style: AppText.small.copyWith(color: q.muted, fontSize: 11.5),
                    ),
                  ),
                if (url != null) ...[
                  const SizedBox(height: 12),
                  _QrCard(
                    data: 'http://$url',
                    caption: 'Or scan with the $device camera to open it',
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          step(3, Text('Drag and drop files to share', style: AppText.title.copyWith(fontSize: 14))),
        ],
      ),
    );
  }
}

/// The standard Wi-Fi QR format that the iPhone and Android cameras join.
String _wifiQr(String ssid, String passphrase) {
  String esc(String s) => s.replaceAllMapped(RegExp(r'[\\;,:"]'), (m) => '\\${m[0]}');
  return 'WIFI:T:WPA;S:${esc(ssid)};P:${esc(passphrase)};;';
}

/// A QR code on a white tile (so it scans in dark mode too) with a caption.
class _QrCard extends StatelessWidget {
  const _QrCard({required this.data, required this.caption, this.size = 170});
  final String data;
  final String caption;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: QrView(data: data, size: size),
          ),
          const SizedBox(height: 6),
          Text(
            caption,
            textAlign: TextAlign.center,
            style: AppText.small.copyWith(color: context.q.muted, fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration({required this.iphone});
  final bool iphone;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      height: 120,
      child: Stack(
        children: [
          Positioned(
            left: 10,
            top: 4,
            child: Column(
              children: [
                Container(
                  width: 150,
                  height: 96,
                  decoration: BoxDecoration(
                    color: AppColors.blueTint,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.primary, width: 3),
                  ),
                  child: Column(
                    children: [
                      Container(
                        height: 14,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          children: [
                            for (final c in [const Color(0xFFEF4444), const Color(0xFFF59E0B), AppColors.green])
                              Container(
                                width: 5,
                                height: 5,
                                margin: const EdgeInsets.only(right: 3),
                                decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(9)),
                            child: const Icon(Icons.bolt_rounded, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 170,
                  height: 6,
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(3)),
                ),
              ],
            ),
          ),
          Positioned(
            right: 6,
            bottom: 4,
            child: Container(
              width: 40,
              height: 66,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: AppColors.ink, width: 2.5),
              ),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: 12,
                  height: 3,
                  margin: const EdgeInsets.only(bottom: 5),
                  decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(2)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
