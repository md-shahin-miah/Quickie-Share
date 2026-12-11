import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/l10n/l10n.dart';

/// Bottom navigation: Home, History, Settings.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final items = [
      (Icons.home_outlined, Icons.home_rounded, tr.home),
      (Icons.schedule_outlined, Icons.watch_later_rounded, tr.history),
      (Icons.settings_outlined, Icons.settings_rounded, tr.settings),
    ];
    return Scaffold(
      body: shell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: q.surface,
          border: Border(top: BorderSide(color: q.border)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: InkWell(
                      onTap: () => shell.goBranch(i, initialLocation: i == shell.currentIndex),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            i == shell.currentIndex ? items[i].$2 : items[i].$1,
                            color: i == shell.currentIndex ? AppColors.primary : q.muted,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            items[i].$3,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: i == shell.currentIndex ? AppColors.primary : q.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
