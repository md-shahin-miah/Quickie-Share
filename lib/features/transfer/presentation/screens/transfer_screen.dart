import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/platform/platform_bridge.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/pill_button.dart';
import '../../../../core/widgets/q_avatar.dart';
import '../../../files/presentation/widgets/file_thumb.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../domain/entities/pairing.dart';
import '../../domain/entities/transfer_view.dart';
import '../../domain/usecases/transfer_usecases.dart';
import '../providers/transfer_providers.dart';
import '../../../../core/l10n/l10n.dart';

/// 2.4 Sending and 3.3 Receiving / Reconnecting: both people, overall and
/// per-file progress, speed, pause, and automatic resume after a drop.
class TransferScreen extends ConsumerStatefulWidget {
  const TransferScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends ConsumerState<TransferScreen> {
  bool _left = false;

  void _control(TransferCommand c) =>
      ref.read(transfersProvider.notifier).control(widget.id, c);

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(transferByIdProvider(widget.id));
    ref.listen<TransferView?>(transferByIdProvider(widget.id), (prev, next) {
      if (!_left && next != null && next.status == TStatus.completed) {
        _left = true;
        context.pushReplacement(Routes.transferDone(widget.id));
      }
    });
    final q = context.q;
    if (t == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              QTopBar(title: tr.transfer, onBack: () => context.pop()),
              const Expanded(child: Center(child: CircularProgressIndicator())),
            ],
          ),
        ),
      );
    }
    final profile = ref.watch(profileProvider);
    final send = t.isSend;
    final finished = t.status.isFinished;
    final canPause = t.status == TStatus.transferring;
    final canResume = t.status == TStatus.paused;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            QTopBar(
              title: send ? tr.sendingTitle : tr.receivingTitle,
              center: true,
              backIcon: Icons.keyboard_arrow_down_rounded,
              onBack: () =>
                  context.canPop() ? context.pop() : context.go(Routes.home),
              trailing: (canPause || canResume)
                  ? CircleIconButton(
                      icon: canPause
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: AppColors.primary,
                      tooltip: canPause ? tr.pause : tr.resume,
                      onTap: () => _control(
                        canPause
                            ? TransferCommand.pause
                            : TransferCommand.resume,
                      ),
                    )
                  : null,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  _ProgressCard(
                    t: t,
                    meName: profile.displayName,
                    meColor: profile.colorIndex,
                  ),
                  const SizedBox(height: 14),
                  _Banner(t: t),
                  _BluetoothTip(t: t),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 6, 4, 10),
                    child: SectionHeader(
                      title: tr.filesCount(t.files.length),
                      trailing: Text(
                        send ? tr.nDone(t.doneCount) : tr.nReceived(t.doneCount),
                        style: AppText.small.copyWith(
                          color: AppColors.green,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  QCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < t.files.length; i++) ...[
                          if (i > 0) const Divider(),
                          _FileRow(
                            file: t.files[i],
                            seed: i,
                            paused: t.status == TStatus.paused,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              color: q.surface,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  if (t.status == TStatus.reconnecting ||
                      (finished && t.status != TStatus.completed && send)) ...[
                    Expanded(
                      child: PillButton(
                        label: finished ? tr.tryAgain : tr.retryNow,
                        style: PillStyle.outline,
                        height: 50,
                        onPressed:
                            t.status == TStatus.declined ||
                                t.status == TStatus.cancelled
                            ? null
                            : () => _control(TransferCommand.retry),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ] else if (send && !finished) ...[
                    Expanded(
                      child: PillButton(
                        label: tr.addMore,
                        style: PillStyle.outline,
                        height: 50,
                        onPressed: t.peerId == null ? null : () => _addMore(t),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: finished
                        ? PillButton(
                            label: tr.close,
                            style: PillStyle.grey,
                            height: 50,
                            onPressed: () => context.go(Routes.home),
                          )
                        : PillButton(
                            label: tr.cancel,
                            style: PillStyle.danger,
                            height: 50,
                            onPressed: () => _confirmCancel(t),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Sends more files to the same phone as a new transfer.
  void _addMore(TransferView t) {
    final device = ref
        .read(nearbyProvider)
        .where((d) => d.id == t.peerId)
        .firstOrNull;
    if (device == null) {
      showSnack(
        context,
        tr.notVisibleSendFromHome(t.peerName),
      );
      return;
    }
    ref
        .read(sendFlowProvider.notifier)
        .set(
          SendFlow(purpose: SendPurpose.target, target: NearbyTarget(device)),
        );
    context.push(Routes.select);
  }

  Future<void> _confirmCancel(TransferView t) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr.cancelTransferQ),
        content: Text(
          t.isSend
              ? tr.cancelSendExplain(t.peerName)
              : tr.cancelReceiveExplain,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: Text(tr.keepGoing),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(tr.cancelTransfer),
          ),
        ],
      ),
    );
    if (ok == true) _control(TransferCommand.cancel);
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.t,
    required this.meName,
    required this.meColor,
  });
  final TransferView t;
  final String meName;
  final int meColor;

  @override
  Widget build(BuildContext context) {
    final me = _Person(name: meName, color: meColor, label: tr.you);
    final peer = _Person(
      name: t.peerName,
      color: t.peerColor,
      label: t.peerName,
    );
    final left = t.isSend ? me : peer;
    final right = t.isSend ? peer : me;
    final reconnecting = t.status == TStatus.reconnecting;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        gradient: AppColors.headerGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 24,
            spreadRadius: -6,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              left,
              Expanded(
                child: Center(
                  child:
                      reconnecting ||
                          t.status == TStatus.waitingForAccept ||
                          t.status == TStatus.connecting
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(
                                width: 11,
                                height: 11,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.orange,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                switch (t.status) {
                                  TStatus.reconnecting => tr.reconnecting,
                                  TStatus.waitingForAccept => tr.waiting,
                                  _ => tr.connecting,
                                },
                                style: AppText.tiny.copyWith(
                                  color: AppColors.amberText,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Row(
                          children: [
                            Expanded(child: _dots()),
                            Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.show_chart_rounded,
                                color: AppColors.green,
                                size: 16,
                              ),
                            ),
                            Expanded(child: _dots()),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ],
                        ),
                ),
              ),
              right,
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${(t.fraction * 100).floor()}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
              const Spacer(),
              Text(
                tr.sizeOf(Fmt.bytes(t.transferredBytes), Fmt.bytes(t.totalBytes)),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          QProgressBar(
            value: t.fraction,
            color: Colors.white,
            background: Colors.white.withValues(alpha: 0.25),
            height: 7,
          ),
          if (!reconnecting) const SizedBox(height: 12),
          if (!reconnecting)
            Row(
              children: [
                _pill(
                  Icons.bolt_rounded,
                  t.status == TStatus.transferring
                      ? Fmt.speed(t.speed)
                      : '— MB/s',
                ),
                const SizedBox(width: 8),
                _pill(null, switch (t.status) {
                  TStatus.transferring => Fmt.remaining(t.remaining),
                  TStatus.paused =>
                    t.pausedByPeer ? tr.pausedBy(t.peerName) : tr.paused,
                  TStatus.waitingForAccept =>
                    tr.waitingForAccept(t.peerName),
                  TStatus.connecting => tr.connectingEllipsis,
                  TStatus.reconnecting => tr.reconnectingEllipsis,
                  TStatus.completed => tr.done,
                  TStatus.failed => tr.stopped,
                  TStatus.cancelled => tr.cancelled,
                  TStatus.declined => tr.declined,
                }),
              ],
            ),
        ],
      ),
    );
  }

  static Widget _dots() => LayoutBuilder(
    builder: (c, b) => Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(
        (b.maxWidth / 7).floor().clamp(0, 12),
        (_) => Container(
          width: 3,
          height: 3,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.6),
            shape: BoxShape.circle,
          ),
        ),
      ),
    ),
  );

  static Widget _pill(IconData? icon, String text) => Flexible(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: Colors.white, size: 13),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Person extends StatelessWidget {
  const _Person({required this.name, required this.color, required this.label});
  final String name;
  final int color;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      QAvatar(name: name, colorIndex: color, size: 50, ring: true),
      const SizedBox(height: 6),
      SizedBox(
        width: 72,
        child: Text(
          label,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ),
    ],
  );
}

class _Banner extends StatelessWidget {
  const _Banner({required this.t});
  final TransferView t;

  @override
  Widget build(BuildContext context) {
    final (
      IconData icon,
      Color fg,
      Color bg,
      Color border,
      String title,
      String body,
    )?
    b = t.joiningHotspot
        // Android 10+ asks before joining another phone's hotspot; say so,
        // as a first-time user may not expect the prompt.
        ? (
            Icons.wifi_tethering_rounded,
            AppColors.deep,
            AppColors.blueTint,
            const Color(0xFFCFE0FF),
            tr.joiningHotspotTitle(t.peerName),
            tr.joiningHotspotBody,
          )
        : switch (t.status) {
      TStatus.waitingForAccept => (
        Icons.verified_user_outlined,
        AppColors.deep,
        AppColors.blueTint,
        const Color(0xFFCFE0FF),
        tr.waitingForAccept(t.peerName),
        t.verificationCode == null
            ? tr.askThemToTapAccept
            : tr.checkTheirCode(t.verificationCode!),
      ),
      TStatus.reconnecting => (
        Icons.shield_outlined,
        AppColors.amberText,
        AppColors.amberTint,
        AppColors.amberBorder,
        tr.connectionLostSafe,
        tr.reconnectingExplain(Fmt.bytes(t.transferredBytes)),
      ),
      TStatus.failed => (
        Icons.error_outline_rounded,
        AppColors.red,
        AppColors.redTint,
        const Color(0xFFF9C9C9),
        t.doneCount > 0
            ? tr.filesArrivedOf(t.doneCount, t.files.length)
            : tr.transferStopped,
        t.error ?? tr.somethingWentWrong,
      ),
      TStatus.declined => (
        Icons.block_rounded,
        AppColors.red,
        AppColors.redTint,
        const Color(0xFFF9C9C9),
        tr.notSent,
        t.error ?? tr.peerDeclined(t.peerName),
      ),
      TStatus.cancelled => (
        Icons.close_rounded,
        context.q.muted,
        context.q.surfaceAlt,
        context.q.border,
        tr.cancelled,
        t.error ?? tr.transferWasCancelled,
      ),
      _ => null,
    };
    if (b == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: b.$3,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: b.$4),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              shape: BoxShape.circle,
            ),
            child: Icon(b.$1, color: b.$2, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(b.$5, style: AppText.title.copyWith(color: b.$2)),
                const SizedBox(height: 2),
                Text(b.$6, style: AppText.small.copyWith(color: b.$2)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({
    required this.file,
    required this.seed,
    required this.paused,
  });
  final TransferFileView file;
  final int seed;
  final bool paused;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final active =
        file.state == TFileState.transferring ||
        file.state == TFileState.verifying;
    final partial = file.transferred > 0 && file.state == TFileState.waiting;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          FileThumb(
            category: file.category,
            seed: seed,
            size: 40,
            path: file.localPath,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
                  style: AppText.title.copyWith(fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                if (active || partial)
                  QProgressBar(
                    value: file.fraction,
                    color: paused || partial
                        ? AppColors.orange
                        : AppColors.primary,
                    height: 4,
                  )
                else
                  Text(
                    Fmt.bytes(file.size),
                    style: AppText.small.copyWith(color: q.muted),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          switch (file.state) {
            TFileState.done => Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: AppColors.green,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 15,
              ),
            ),
            TFileState.failed => const Icon(
              Icons.error_rounded,
              color: AppColors.red,
            ),
            TFileState.verifying => Text(
              tr.checking,
              style: AppText.tiny.copyWith(color: AppColors.primary),
            ),
            TFileState.transferring => Text(
              paused
                  ? tr.pausedPercent((file.fraction * 100).floor())
                  : '${(file.fraction * 100).floor()}%',
              style: AppText.tiny.copyWith(
                color: paused ? AppColors.orange : AppColors.primary,
                fontSize: 12,
              ),
            ),
            TFileState.waiting => Text(
              partial ? tr.pausedPercent((file.fraction * 100).floor()) : tr.waiting,
              style: AppText.tiny.copyWith(
                color: partial ? AppColors.orange : q.muted,
                fontSize: 12,
              ),
            ),
          },
        ],
      ),
    );
  }
}

/// Is Bluetooth on? (Read once per transfer screen.)
final _bluetoothOnProvider = FutureProvider.autoDispose<bool>(
  (ref) async => (await sl<PlatformBridge>().bleState()).enabled,
);

/// A slow transfer with Bluetooth on: Bluetooth shares the 2.4 GHz radio
/// with Wi-Fi and can slow it down (Xender asks to turn it off before
/// every send). Shown only when it may help.
class _BluetoothTip extends ConsumerWidget {
  const _BluetoothTip({required this.t});
  final TransferView t;

  static const _slow = 8 * 1024 * 1024; // bytes per second

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(_bluetoothOnProvider).value ?? false;
    final show = on &&
        t.status == TStatus.transferring &&
        t.elapsed > const Duration(seconds: 5) &&
        t.speed > 0 &&
        t.speed < _slow;
    if (!show) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(Icons.bluetooth_disabled_rounded, size: 18, color: context.q.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(tr.bluetoothSpeedTip, style: AppText.small.copyWith(color: context.q.muted)),
          ),
          TextButton(
            onPressed: () => sl<PlatformBridge>().openBluetoothSettings(),
            child: Text(tr.turnOff),
          ),
        ],
      ),
    );
  }
}
