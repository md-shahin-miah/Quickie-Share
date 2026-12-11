import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/q_avatar.dart';
import '../../domain/entities/transfer_record.dart';
import '../../../../core/l10n/l10n.dart';

/// One transfer in a list: who, what, status pill and when.
class HistoryRow extends StatelessWidget {
  const HistoryRow({super.key, required this.record, this.onTap, this.clockTime = false});

  final TransferRecord record;
  final VoidCallback? onTap;

  /// Show "2:13 PM" instead of "2 min ago".
  final bool clockTime;

  @override
  Widget build(BuildContext context) {
    final r = record;
    final q = context.q;
    final (String label, Color color, Color bg) = switch (r.outcome) {
      RecordOutcome.completed => r.direction == RecordDirection.sent
          ? (tr.sent, AppColors.primary, AppColors.blueTint)
          : (tr.received, AppColors.orange, AppColors.orangeTint),
      RecordOutcome.partial => (tr.nFailed(r.failedCount), AppColors.red, AppColors.redTint),
      RecordOutcome.failed => (tr.failed, AppColors.red, AppColors.redTint),
      RecordOutcome.cancelled => (tr.cancelled, q.muted, q.surfaceAlt),
      RecordOutcome.declined => (tr.declined, q.muted, q.surfaceAlt),
    };
    final when = clockTime && Fmt.isToday(r.at) ? Fmt.clock(r.at) : Fmt.ago(r.at);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            r.isComputer
                ? Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(color: AppColors.blueTint, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: const Text(
                      'PC',
                      style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                  )
                : QAvatar(name: r.peerName, colorIndex: r.peerColor, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.peerName, style: AppText.title, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(
                    '${r.summary} · ${Fmt.bytes(r.totalBytes)}',
                    style: AppText.small.copyWith(color: q.muted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                StatusPill(text: label, color: color, background: bg),
                const SizedBox(height: 6),
                Text(when, style: AppText.small.copyWith(color: q.muted, fontSize: 11.5)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
