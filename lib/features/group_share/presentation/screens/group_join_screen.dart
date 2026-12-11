import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/pill_button.dart';
import '../../../../core/widgets/radar.dart';
import '../../../transfer/domain/usecases/transfer_usecases.dart';
import '../providers/group_providers.dart';
import '../../../../core/l10n/l10n.dart';

/// Shown on a phone that joined someone's group, until the files arrive.
class GroupJoinScreen extends ConsumerStatefulWidget {
  const GroupJoinScreen({super.key, required this.scan});
  final ScannedGroup? scan;

  @override
  ConsumerState<GroupJoinScreen> createState() => _GroupJoinScreenState();
}

class _GroupJoinScreenState extends ConsumerState<GroupJoinScreen> {
  @override
  void initState() {
    super.initState();
    final scan = widget.scan;
    if (scan != null) {
      Future.microtask(() => ref.read(groupJoinProvider.notifier).join(scan));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(groupJoinProvider);
    ref.listen<JoinState>(groupJoinProvider, (_, next) {
      if (next.phase == JoinPhase.receiving && next.transferId != null) {
        context.pushReplacement(Routes.transfer(next.transferId!));
      }
    });
    final (String title, String body) = switch (s.phase) {
      JoinPhase.joining => (tr.joiningTheGroup, tr.connectingSecurely),
      JoinPhase.waiting => (tr.youAreInGroup(s.hostName ?? ''), tr.keepQuickieOpenGroup(s.hostName ?? '')),
      JoinPhase.receiving => (tr.receiving, ''),
      JoinPhase.failed => (tr.couldNotJoin, s.error ?? tr.somethingWentWrong),
      JoinPhase.closed => (tr.groupWasClosed, tr.hostStoppedGroup(s.hostName ?? tr.theHost)),
    };
    final waiting = s.phase == JoinPhase.joining || s.phase == JoinPhase.waiting;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.purpleGradient),
        child: SafeArea(
          child: Column(
            children: [
              QTopBar(title: tr.groupShare, onDark: true, onBack: () => context.pop()),
              const Spacer(),
              Radar(
                size: 220,
                animate: waiting,
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: Icon(
                    waiting ? Icons.groups_rounded : Icons.error_outline_rounded,
                    color: AppColors.purple,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  children: [
                    Text(title, textAlign: TextAlign.center, style: AppText.h2.copyWith(color: Colors.white)),
                    const SizedBox(height: 8),
                    Text(
                      body,
                      textAlign: TextAlign.center,
                      style: AppText.body.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: PillButton(
                  label: waiting ? tr.leaveGroup : tr.back,
                  style: PillStyle.white,
                  onPressed: () async {
                    if (waiting) await ref.read(groupJoinProvider.notifier).leave();
                    if (context.mounted) context.pop();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
