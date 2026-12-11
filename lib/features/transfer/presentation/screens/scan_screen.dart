import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/pill_button.dart';
import '../../../connectivity/domain/entities/connection_status.dart';
import '../../../connectivity/domain/usecases/connectivity_usecases.dart';
import '../../../connectivity/presentation/providers/connectivity_provider.dart';
import '../../../files/presentation/providers/media_providers.dart';
import '../../domain/usecases/transfer_usecases.dart';
import '../providers/transfer_providers.dart';

/// Scan a Quickie QR code, or type a six-character code.
class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key, this.pickOnly = false});

  /// Return the scanned phone to the caller instead of starting a send.
  final bool pickOnly;

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  final _code = TextEditingController();
  MobileScannerController? _scanner;
  bool _cameraAllowed = false;
  bool _busy = false;
  String? _lastRaw;

  @override
  void initState() {
    super.initState();
    _askCamera();
  }

  Future<void> _askCamera() async {
    final s = await ref.read(requestPermissionProvider)(AppPermission.camera);
    if (!mounted) return;
    setState(() {
      _cameraAllowed = s.ok;
      if (s.ok) {
        _scanner = MobileScannerController(formats: const [BarcodeFormat.qrCode]);
      }
    });
  }

  @override
  void dispose() {
    _scanner?.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _handle(ScanOutcome outcome) async {
    switch (outcome) {
      case ScanNotRecognised(:final message):
        showSnack(context, message);
      case ScannedGroup() when widget.pickOnly:
        showSnack(context, "That is a group code. Scan the new phone's Receive code.");
        _lastRaw = null;
      case ScannedGroup():
        context.pushReplacement(Routes.groupJoin, extra: outcome);
      case ScannedReceiver(:final target) when widget.pickOnly:
        context.pop(target);
      case ScannedReceiver(:final target):
        final selection = ref.read(selectionProvider);
        if (!selection.isEmpty) {
          setState(() => _busy = true);
          final r = await ref.read(sendFilesProvider)(target, selection.list, text: selection.text);
          if (!mounted) return;
          setState(() => _busy = false);
          r.fold((id) {
            ref.read(selectionProvider.notifier).clear();
            ref.read(sendFlowProvider.notifier).reset();
            context.go(Routes.home);
            context.push(Routes.transfer(id));
          }, (f) => showSnack(context, f.message));
        } else {
          ref.read(sendFlowProvider.notifier).set(
            SendFlow(purpose: SendPurpose.target, target: target),
          );
          context.pushReplacement(Routes.select);
        }
    }
  }

  void _onDetect(BarcodeCapture capture) {
    if (_busy) return;
    final raw = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
    if (raw == null || raw == _lastRaw) return;
    _lastRaw = raw;
    _handle(ref.read(resolveScanProvider).fromQr(raw));
  }

  Future<void> _submitCode() async {
    if (_busy) return;
    setState(() => _busy = true);
    final outcome = await ref.read(resolveScanProvider).fromCode(_code.text);
    if (!mounted) return;
    setState(() => _busy = false);
    await _handle(outcome);
  }

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final scanner = _scanner;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (scanner != null)
            Positioned.fill(child: MobileScanner(controller: scanner, onDetect: _onDetect))
          else
            Positioned.fill(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    _cameraAllowed ? '' : 'Camera access is off. You can still type the code below.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
              ),
            ),
          if (scanner != null)
            Center(
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: Colors.white, width: 3),
                ),
              ),
            ),
          SafeArea(
            child: QTopBar(
              title: 'Scan a Quickie code',
              onDark: true,
              onBack: () => context.pop(),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              decoration: BoxDecoration(
                color: q.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 18, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Or type their code', style: AppText.title),
                      const SizedBox(height: 4),
                      Text(
                        'The 6 letters and numbers under their QR code. Works when you are on the same Wi-Fi.',
                        style: AppText.small.copyWith(color: q.muted),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _code,
                              textCapitalization: TextCapitalization.characters,
                              maxLength: 7,
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 3),
                              decoration: const InputDecoration(counterText: '', hintText: 'K7P 4XN'),
                              onSubmitted: (_) => _submitCode(),
                            ),
                          ),
                          const SizedBox(width: 10),
                          PillButton(
                            label: 'Connect',
                            expand: false,
                            loading: _busy,
                            onPressed: _submitCode,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
