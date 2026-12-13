import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/pill_button.dart';
import '../../domain/entities/connection_status.dart';
import '../providers/connectivity_provider.dart';

/// Before Send or Receive, as other sharing apps do: when something the
/// connection needs is off (Wi-Fi, Bluetooth, a permission, or Location on
/// Android 12 and older, which the hotspot needs there), a sheet lists it
/// with a one-tap fix for each. Returns at once when everything is on. The
/// user may skip; Quickie then still works over shared Wi-Fi or QR code.
Future<void> ensureReadyToConnect(
  BuildContext context,
  WidgetRef ref,
  ConnectPurpose purpose,
) async {
  final ConnectionStatus status;
  try {
    status = await ref.read(connectionCheckProvider.notifier).refresh();
  } catch (_) {
    return;
  }
  if (status.missingFor(purpose).isEmpty || !context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => TurnOnSheet(purpose: purpose),
  );
}

class TurnOnSheet extends ConsumerStatefulWidget {
  const TurnOnSheet({super.key, required this.purpose});
  final ConnectPurpose purpose;

  @override
  ConsumerState<TurnOnSheet> createState() => _TurnOnSheetState();
}

class _TurnOnSheetState extends ConsumerState<TurnOnSheet> with WidgetsBindingObserver {
  bool _busy = false;
  bool _closed = false;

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
    // Back from Settings or a system dialog: check again.
    if (state == AppLifecycleState.resumed) unawaited(_recheck());
  }

  ConnectionCheckNotifier get _check => ref.read(connectionCheckProvider.notifier);

  Future<void> _recheck() async {
    final s = await _check.refresh();
    _closeIfReady(s);
  }

  /// Everything on: carry on to Send or Receive by itself.
  void _closeIfReady(ConnectionStatus s) {
    if (_closed || !mounted || s.missingFor(widget.purpose).isNotEmpty) return;
    _closed = true;
    Navigator.of(context).pop();
  }

  Future<void> _fix(ConnectItem item) async {
    setState(() => _busy = true);
    await _check.fix(item);
    if (!mounted) return;
    setState(() => _busy = false);
    final s = ref.read(connectionCheckProvider).value;
    if (s != null) _closeIfReady(s);
  }

  /// Fixes what is missing one after another. A step that is still off
  /// afterwards (declined, or it opened Settings) stops the run; coming back
  /// to the app checks again.
  Future<void> _fixAll() async {
    setState(() => _busy = true);
    final missing = ref.read(connectionCheckProvider).value?.missingFor(widget.purpose) ?? const [];
    for (final item in missing) {
      await _check.fix(item);
      if (!mounted) return;
      final s = ref.read(connectionCheckProvider).value;
      if (s == null || !s.isOk(item)) break;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    final s = ref.read(connectionCheckProvider).value;
    if (s != null) _closeIfReady(s);
  }

  void _skip() {
    if (_closed) return;
    _closed = true;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final s = ref.watch(connectionCheckProvider).value;
    final items = s?.itemsFor(widget.purpose) ?? const <ConnectItem>[];
    final missing = s?.missingFor(widget.purpose) ?? const <ConnectItem>[];
    final receive = widget.purpose == ConnectPurpose.receive;
    final asksLocation = items.contains(ConnectItem.locationAccess);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconTile(
              icon: receive ? Icons.wifi_tethering_rounded : Icons.wifi_find_rounded,
              color: receive ? AppColors.orange : AppColors.primary,
              size: 52,
            ),
            const SizedBox(height: 12),
            Text(tr.turnOnToConnect, textAlign: TextAlign.center, style: AppText.h3),
            const SizedBox(height: 4),
            Text(
              receive ? tr.turnOnReceiveExplain : tr.turnOnSendExplain,
              textAlign: TextAlign.center,
              style: AppText.small.copyWith(color: q.muted),
            ),
            const SizedBox(height: 14),
            Flexible(
              child: QCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final item in items) ...[
                      _ItemRow(
                        item: item,
                        purpose: widget.purpose,
                        ok: s!.isOk(item),
                        onFix: _busy ? null : () => _fix(item),
                      ),
                      if (item != items.last) const Divider(height: 1),
                    ],
                  ],
                ),
              ),
            ),
            if (asksLocation) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.verified_user_outlined, color: Color(0xFF15803D), size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tr.privacyPromise,
                      style: AppText.small.copyWith(color: q.muted, fontSize: 11.5),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            PillButton(
              label: missing.isEmpty ? tr.continueLabel : tr.turnOnAll,
              loading: _busy,
              onPressed: missing.isEmpty ? _skip : _fixAll,
            ),
            TextButton(
              onPressed: _skip,
              child: Text(tr.skip, style: AppText.title.copyWith(color: q.muted)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.item,
    required this.purpose,
    required this.ok,
    required this.onFix,
  });

  final ConnectItem item;
  final ConnectPurpose purpose;
  final bool ok;
  final VoidCallback? onFix;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final (icon, title, subtitle, action) = switch (item) {
      ConnectItem.wifi => (Icons.wifi_rounded, tr.wifi, tr.wifiToJoinExplain, tr.turnOn),
      ConnectItem.bluetooth => (Icons.bluetooth_rounded, tr.bluetooth, tr.helpsPhonesFindEachOther, tr.turnOn),
      ConnectItem.nearby => (Icons.smartphone_rounded, tr.nearbyDevicesAccess, tr.nearbyDevicesExplain, tr.allow),
      ConnectItem.locationAccess => (
        Icons.location_on_outlined,
        tr.locationAccess,
        purpose == ConnectPurpose.receive ? tr.locationForHotspotExplain : tr.locationForScanExplain,
        tr.allow,
      ),
      ConnectItem.locationSwitch => (Icons.my_location_rounded, tr.location, tr.locationSwitchExplain, tr.turnOn),
    };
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
                Text(subtitle, style: AppText.small.copyWith(color: q.muted, fontSize: 11.5)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (ok)
            StatusPill(
              text: action == tr.allow ? tr.allowed : tr.on,
              icon: Icons.check_rounded,
              color: const Color(0xFF15803D),
              background: AppColors.greenTint,
            )
          else
            PillButton(label: action, expand: false, height: 32, onPressed: onFix),
        ],
      ),
    );
  }
}
