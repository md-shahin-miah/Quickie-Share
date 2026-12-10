import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/pill_button.dart';
import '../../domain/entities/clone.dart';
import '../../domain/usecases/clone_usecases.dart';

final _appsProvider = FutureProvider.autoDispose.family<List<(AppEntry, bool)>, String>((ref, path) async {
  final uc = sl<AppsRestore>();
  final apps = await uc.read(path);
  return [for (final a in apps) (a, await uc.isInstalled(a.package))];
});

/// On the new phone after a clone: the old phone's apps as a Play Store
/// install queue. Nothing is installed without the user tapping Get.
class AppsRestoreScreen extends ConsumerWidget {
  const AppsRestoreScreen({super.key, required this.path});
  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = context.q;
    final apps = ref.watch(_appsProvider(path));
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            QTopBar(title: 'Reinstall your apps', onBack: () => context.pop()),
            Expanded(
              child: apps.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Could not read the app list: $e')),
                data: (list) {
                  final missing = list.where((e) => !e.$2).length;
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    children: [
                      Text(
                        missing == 0
                            ? 'Every app from your old phone is already here.'
                            : '$missing of ${list.length} apps are not on this phone yet. Each one opens in the Play Store, so you get the latest, safe version.',
                        style: AppText.body.copyWith(color: q.muted),
                      ),
                      const SizedBox(height: 14),
                      QCard(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        child: Column(
                          children: [
                            for (var i = 0; i < list.length; i++) ...[
                              if (i > 0) const Divider(),
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                child: Row(
                                  children: [
                                    IconTile(
                                      icon: Icons.apps_rounded,
                                      color: AppColors.thumbColors[i % AppColors.thumbColors.length],
                                      size: 40,
                                      solid: true,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(list[i].$1.label, style: AppText.title.copyWith(fontSize: 14)),
                                          Text(
                                            list[i].$1.package,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppText.small.copyWith(color: q.muted, fontSize: 11),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (list[i].$2)
                                      const StatusPill(
                                        text: 'Installed',
                                        icon: Icons.check_rounded,
                                        color: Color(0xFF15803D),
                                        background: AppColors.greenTint,
                                      )
                                    else
                                      PillButton(
                                        label: 'Get',
                                        expand: false,
                                        height: 34,
                                        onPressed: () async {
                                          await sl<AppsRestore>().open(list[i].$1.package);
                                          ref.invalidate(_appsProvider(path));
                                        },
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
