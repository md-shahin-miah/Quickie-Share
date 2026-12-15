import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_filex/open_filex.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/pill_button.dart';
import '../../../../core/widgets/q_avatar.dart';
import '../../../files/presentation/widgets/file_thumb.dart';
import '../../../friends/domain/entities/friend.dart';
import '../../../friends/presentation/providers/friends_provider.dart';
import '../../../phone_clone/domain/entities/clone.dart';
import '../../domain/entities/pairing.dart';
import '../../domain/entities/transfer_view.dart';
import '../providers/transfer_providers.dart';
import '../widgets/message_card.dart';
import '../../../../core/l10n/l10n.dart';

/// 2.5 Transfer complete: stats, every file checked, save as a friend.
class TransferCompleteScreen extends ConsumerStatefulWidget {
  const TransferCompleteScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<TransferCompleteScreen> createState() =>
      _TransferCompleteScreenState();
}

class _TransferCompleteScreenState
    extends ConsumerState<TransferCompleteScreen> {
  @override
  void initState() {
    super.initState();
    // Save the other phone as a friend by default; the switch undoes it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final t = ref.read(transferByIdProvider(widget.id));
      if (t?.peerId == null || t!.groupId != null) return;
      final friends = ref.read(friendsProvider.notifier);
      if (friends.byId(t.peerId!) == null) {
        friends.save(
          Friend(
            id: t.peerId!,
            name: t.peerName,
            model: t.peerModel,
            colorIndex: t.peerColor,
            addedAt: DateTime.now(),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(transferByIdProvider(widget.id));
    final q = context.q;
    if (t == null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.go(Routes.home),
      );
      return const Scaffold();
    }
    final friend = t.peerId == null
        ? null
        : ref.watch(
            friendsProvider.select(
              (list) => list.where((f) => f.id == t.peerId).firstOrNull,
            ),
          );
    final files = t.files.where((f) => f.state == TFileState.done).toList();
    final textOnly = t.files.isEmpty && t.hasText;

    return Scaffold(
      backgroundColor: q.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            children: [
              const SizedBox(height: 12),
              const _Celebration(),
              const SizedBox(height: 18),
              Text(
                textOnly
                    ? (t.isSend ? tr.messageSent : tr.messageReceived)
                    : tr.transferComplete,
                style: AppText.h2,
              ),
              const SizedBox(height: 6),
              Text.rich(
                TextSpan(
                  children: spansWithName(
                    textOnly
                        ? (t.isSend ? tr.toName(t.peerName) : tr.fromName(t.peerName))
                        : t.isSend
                        ? tr.filesSentToIn(files.length, t.peerName, Fmt.duration(t.elapsed))
                        : tr.filesReceivedFromIn(files.length, t.peerName, Fmt.duration(t.elapsed)),
                    t.peerName,
                    TextStyle(fontWeight: FontWeight.w800, color: q.ink),
                  ),
                ),
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(color: q.muted),
              ),
              const SizedBox(height: 18),
              if (textOnly) MessageCard(text: t.text!, maxHeight: 260),
              if (!textOnly)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: q.surfaceAlt,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      _stat(context, '${files.length}', tr.tabFiles),
                      _divider(context),
                      _stat(context, Fmt.bytes(t.totalBytes), tr.size),
                      _divider(context),
                      _stat(
                        context,
                        Fmt.speed(t.averageSpeed).replaceAll('.0 ', ' '),
                        tr.speed,
                      ),
                    ],
                  ),
                ),
              if (!textOnly) const SizedBox(height: 14),
              if (!textOnly)
                SizedBox(
                  height: 56,
                  child: Row(
                    children: [
                      for (var i = 0; i < files.length && i < 6; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: GestureDetector(
                            onTap: !t.isSend && files[i].localPath != null
                                ? () => OpenFilex.open(files[i].localPath!)
                                : null,
                            child: LayoutBuilder(
                              builder: (c, b) => FileThumb(
                                category: files[i].category,
                                path: files[i].localPath,
                                seed: i,
                                size: math.min(b.maxWidth, 56),
                                radius: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              if (!t.isSend && files.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    tr.savedInDownloadQuickie,
                    style: AppText.small.copyWith(color: q.muted),
                  ),
                ),
              // Quickie never asks to install apps (no "install unknown apps"
              // permission), so say where received ones can be installed.
              if (!t.isSend && files.any((f) => f.name.toLowerCase().endsWith('.apk')))
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.blueTint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.android_rounded, color: AppColors.primary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          tr.receivedAppsHint,
                          style: AppText.small.copyWith(color: AppColors.deep),
                        ),
                      ),
                    ],
                  ),
                ),
              if (!t.isSend) _CloneActions(files: files),
              if (t.hasText && !textOnly) ...[
                const SizedBox(height: 12),
                MessageCard(text: t.text!, maxHeight: 120),
              ],
              const SizedBox(height: 14),
              if (t.peerId != null && t.groupId == null)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: q.border),
                  ),
                  child: Row(
                    children: [
                      QAvatar(
                        name: t.peerName,
                        colorIndex: t.peerColor,
                        size: 40,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              friend != null
                                  ? tr.savedAsFriend(t.peerName)
                                  : tr.saveAsFriend(t.peerName),
                              style: AppText.title.copyWith(fontSize: 14),
                            ),
                            Text(
                              tr.nextTimeConnectInstantly,
                              style: AppText.small.copyWith(color: q.muted),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: friend != null,
                        onChanged: (v) {
                          final n = ref.read(friendsProvider.notifier);
                          if (v) {
                            n.save(
                              Friend(
                                id: t.peerId!,
                                name: t.peerName,
                                model: t.peerModel,
                                colorIndex: t.peerColor,
                                addedAt: DateTime.now(),
                              ),
                            );
                          } else {
                            n.remove(t.peerId!);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              const Spacer(),
              PillButton(
                label: t.isSend ? tr.sendMoreFiles : tr.done,
                onPressed: () {
                  if (!t.isSend) {
                    context.go(Routes.home);
                    return;
                  }
                  final f = friend;
                  ref
                      .read(sendFlowProvider.notifier)
                      .set(
                        f != null
                            ? SendFlow(
                                purpose: SendPurpose.target,
                                target: FriendTarget(f),
                              )
                            : const SendFlow(),
                      );
                  context.go(Routes.home);
                  context.push(Routes.select);
                },
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => context.go(Routes.home),
                child: Text(
                  tr.backToHome,
                  style: AppText.title.copyWith(color: q.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stat(BuildContext context, String value, String label) => Expanded(
    child: Column(
      children: [
        Text(value, style: AppText.h3.copyWith(fontSize: 16)),
        const SizedBox(height: 2),
        Text(label, style: AppText.small.copyWith(color: context.q.muted)),
      ],
    ),
  );

  Widget _divider(BuildContext context) =>
      Container(width: 1, height: 30, color: context.q.border);
}

class _Celebration extends StatefulWidget {
  const _Celebration();
  @override
  State<_Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends State<_Celebration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const dots = [
      (-100.0, -40.0, AppColors.primary, 9.0),
      (-70.0, -84.0, AppColors.green, 6.0),
      (80.0, -90.0, AppColors.primary, 6.0),
      (104.0, -44.0, Color(0xFFFFB547), 10.0),
      (-106.0, 26.0, Color(0xFFFFB547), 7.0),
      (-74.0, 64.0, AppColors.purple, 9.0),
      (118.0, 20.0, AppColors.green, 7.0),
      (90.0, 64.0, Color(0xFFEF4565), 8.0),
    ];
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final v = Curves.easeOutBack.transform(_c.value);
        return SizedBox(
          width: 260,
          height: 160,
          child: Stack(
            alignment: Alignment.center,
            children: [
              for (final d in dots)
                Transform.translate(
                  offset: Offset(d.$1 * v, d.$2 * v),
                  child: Opacity(
                    opacity: _c.value,
                    child: Transform.rotate(
                      angle: d.$1 / 40,
                      child: Container(
                        width: d.$4,
                        height: d.$4,
                        decoration: BoxDecoration(
                          color: d.$3,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                ),
              Transform.scale(
                scale: v,
                child: Container(
                  width: 128,
                  height: 128,
                  decoration: const BoxDecoration(
                    color: AppColors.greenTint,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    width: 92,
                    height: 92,
                    decoration: const BoxDecoration(
                      color: AppColors.green,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 54,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// After a Phone Clone, the new phone offers to import contacts and to
/// reinstall the old phone's apps from the Play Store.
class _CloneActions extends StatelessWidget {
  const _CloneActions({required this.files});
  final List<TransferFileView> files;

  @override
  Widget build(BuildContext context) {
    String? find(String name) {
      for (final f in files) {
        if (f.name == name && f.localPath != null) return f.localPath;
      }
      return null;
    }

    final contacts = find(CloneFiles.contacts);
    final apps = find(CloneFiles.apps);
    if (contacts == null && apps == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          if (contacts != null)
            Expanded(
              child: PillButton(
                label: tr.importContacts,
                icon: Icons.person_add_alt_1_rounded,
                style: PillStyle.soft,
                height: 44,
                onPressed: () => OpenFilex.open(contacts, type: 'text/x-vcard'),
              ),
            ),
          if (contacts != null && apps != null) const SizedBox(width: 10),
          if (apps != null)
            Expanded(
              child: PillButton(
                label: tr.reinstallApps,
                icon: Icons.apps_rounded,
                style: PillStyle.soft,
                height: 44,
                onPressed: () => context.push(
                  '${Routes.appsRestore}?path=${Uri.encodeQueryComponent(apps)}',
                ),
              ),
            ),
        ],
      ),
    );
  }
}
