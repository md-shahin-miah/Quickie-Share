import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/q_avatar.dart';
import '../../../friends/presentation/providers/friends_provider.dart';

/// Saved friends, with "always accept" and remove.
class FriendsScreen extends ConsumerWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = context.q;
    final friends = ref.watch(friendsProvider);
    final notifier = ref.read(friendsProvider.notifier);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            QTopBar(title: 'Friends', onBack: () => context.pop()),
            Expanded(
              child: friends.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(
                        child: Text(
                          'No friends yet. After a transfer, keep "Save as a friend" on and they will appear here.',
                          textAlign: TextAlign.center,
                          style: AppText.body.copyWith(color: q.muted),
                        ),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                      children: [
                        Text(
                          'Friends can see this phone without you opening Receive. Files from them still ask first, unless you choose Always accept.',
                          style: AppText.small.copyWith(color: q.muted),
                        ),
                        const SizedBox(height: 12),
                        QCard(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                          child: Column(
                            children: [
                              for (var i = 0; i < friends.length; i++) ...[
                                if (i > 0) const Divider(),
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  child: Row(
                                    children: [
                                      QAvatar(name: friends[i].name, colorIndex: friends[i].colorIndex, size: 42),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(friends[i].name, style: AppText.title),
                                            Text(
                                              friends[i].model.isEmpty ? 'Phone' : friends[i].model,
                                              style: AppText.small.copyWith(color: q.muted),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        children: [
                                          Switch(
                                            value: friends[i].alwaysAccept,
                                            onChanged: (v) => notifier.save(friends[i].copyWith(alwaysAccept: v)),
                                          ),
                                          Text('Always accept', style: AppText.tiny.copyWith(color: q.muted)),
                                        ],
                                      ),
                                      IconButton(
                                        tooltip: 'Remove',
                                        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.red),
                                        onPressed: () => notifier.remove(friends[i].id),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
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
}
