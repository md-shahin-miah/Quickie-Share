import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/entities/picked_file.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/pill_button.dart';
import '../../../files/presentation/providers/media_providers.dart';
import '../../../files/presentation/widgets/file_thumb.dart';
import '../../../friends/presentation/providers/friends_provider.dart';
import '../../../transfer/domain/entities/pairing.dart';
import '../../../transfer/presentation/providers/transfer_providers.dart';
import '../../domain/entities/transfer_record.dart';
import '../providers/history_provider.dart';
import '../../../transfer/presentation/widgets/received_apps.dart';
import '../widgets/history_row.dart';
import '../../../../core/l10n/l10n.dart';

/// 4.4 History: All, Sent and Received, totals and the status of each
/// transfer. Stored on this phone only.
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = context.q;
    final filter = ref.watch(historyFilterProvider);
    final records = ref.watch(filteredHistoryProvider);
    final totals = ref.watch(historyTotalsProvider);
    final today = records.where((r) => Fmt.isToday(r.at)).toList();
    final earlier = records.where((r) => !Fmt.isToday(r.at)).toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          children: [
            Row(
              children: [
                Expanded(child: Text(tr.history, style: AppText.h2)),
                Material(
                  color: q.surface,
                  shape: const StadiumBorder(),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: records.isEmpty ? null : () => _confirmClear(context, ref),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      child: Text(tr.clearAll, style: AppText.small),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: q.surface, borderRadius: BorderRadius.circular(99)),
              child: Row(
                children: [
                  for (final f in HistoryFilter.values)
                    Expanded(
                      child: GestureDetector(
                        onTap: () => ref.read(historyFilterProvider.notifier).set(f),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: f == filter ? AppColors.primary : Colors.transparent,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            switch (f) {
                              HistoryFilter.all => tr.all,
                              HistoryFilter.sent => tr.sent,
                              HistoryFilter.received => tr.received,
                            },
                            style: AppText.title.copyWith(
                              fontSize: 13.5,
                              color: f == filter ? Colors.white : q.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _Total(
                    icon: Icons.arrow_upward_rounded,
                    color: AppColors.primary,
                    tint: AppColors.blueTint,
                    value: Fmt.bytes(totals.sentBytes),
                    label: tr.sent,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _Total(
                    icon: Icons.arrow_downward_rounded,
                    color: AppColors.orange,
                    tint: AppColors.orangeTint,
                    value: Fmt.bytes(totals.receivedBytes),
                    label: tr.received,
                  ),
                ),
              ],
            ),
            if (records.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 48),
                child: Column(
                  children: [
                    const IconTile(icon: Icons.schedule_rounded, color: AppColors.primary, size: 56),
                    const SizedBox(height: 12),
                    Text(tr.nothingHereYet, style: AppText.h3),
                    const SizedBox(height: 4),
                    Text(
                      tr.historyEmptyExplain,
                      textAlign: TextAlign.center,
                      style: AppText.body.copyWith(color: q.muted),
                    ),
                  ],
                ),
              ),
            for (final (label, list) in [(tr.today, today), (tr.earlier, earlier)])
              if (list.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
                  child: Text(label, style: AppText.title.copyWith(color: q.muted, fontSize: 13)),
                ),
                QCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  child: Column(
                    children: [
                      for (var i = 0; i < list.length; i++) ...[
                        if (i > 0) const Divider(),
                        HistoryRow(
                          record: list[i],
                          clockTime: true,
                          onTap: () => _showDetails(context, ref, list[i]),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
          ],
        ),
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr.clearHistoryQ),
        content: Text(tr.clearHistoryExplain),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(tr.keep)),
          TextButton(onPressed: () => Navigator.of(c).pop(true), child: Text(tr.clearAll)),
        ],
      ),
    );
    if (ok == true) await ref.read(historyProvider.notifier).clear();
  }

  void _showDetails(BuildContext context, WidgetRef ref, TransferRecord r) {
    final existing = r.localPaths.where((p) => File(p).existsSync()).toList();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                r.direction == RecordDirection.sent ? tr.sentToName(r.peerName) : tr.receivedFromName(r.peerName),
                style: AppText.h3,
              ),
              const SizedBox(height: 4),
              Text(
                '${r.summary} · ${Fmt.bytes(r.totalBytes)} · ${Fmt.ago(r.at)}',
                style: AppText.small.copyWith(color: c.q.muted),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280),
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final p in existing)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: FileThumb(
                          category: categoryForName(p),
                          seed: p.length,
                          size: 38,
                        ),
                        title: Text(
                          p.split(Platform.pathSeparator).last,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.title.copyWith(fontSize: 14),
                        ),
                        onTap: () => openReceivedFile(c, p, existing),
                      ),
                    if (existing.isEmpty)
                      Text(
                        tr.filesNoLongerOnPhone,
                        style: AppText.body.copyWith(color: c.q.muted),
                      ),
                  ],
                ),
              ),
              if (r.direction == RecordDirection.sent && existing.isNotEmpty) ...[
                const SizedBox(height: 12),
                PillButton(
                  label: tr.sendAgain,
                  icon: Icons.replay_rounded,
                  onPressed: () {
                    Navigator.of(c).pop();
                    _sendAgain(context, ref, r, existing);
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _sendAgain(BuildContext context, WidgetRef ref, TransferRecord r, List<String> paths) {
    final files = [
      for (final p in paths)
        () {
          final f = File(p);
          final name = p.split(Platform.pathSeparator).last;
          return PickedFile(
            key: 'path:$p',
            name: name,
            path: p,
            size: f.lengthSync(),
            modified: f.lastModifiedSync(),
            category: categoryForName(name),
          );
        }(),
    ];
    ref.read(selectionProvider.notifier).setFiles(files);
    final friend = r.peerId == null ? null : ref.read(friendsProvider.notifier).byId(r.peerId!);
    ref.read(sendFlowProvider.notifier).set(
      friend != null
          ? SendFlow(purpose: SendPurpose.target, target: FriendTarget(friend))
          : const SendFlow(),
    );
    context.push(Routes.select);
  }
}

class _Total extends StatelessWidget {
  const _Total({
    required this.icon,
    required this.color,
    required this.tint,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final Color tint;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return QCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          IconTile(icon: icon, color: color, tint: tint, size: 38),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: AppText.h3.copyWith(fontSize: 16)),
              Text(label, style: AppText.small.copyWith(color: context.q.muted)),
            ],
          ),
        ],
      ),
    );
  }
}
