import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/adaptive.dart';
import '../../../history/presentation/screens/history_screen.dart';

/// Home, History, Settings: a bottom bar on phones; on tablets a side rail,
/// pages at phone width, and on wide screens History beside Home.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  static List<(IconData, IconData, String)> get _items => [
    (Icons.home_outlined, Icons.home_rounded, tr.home),
    (Icons.schedule_outlined, Icons.watch_later_rounded, tr.history),
    (Icons.settings_outlined, Icons.settings_rounded, tr.settings),
  ];

  void _go(int i) => shell.goBranch(i, initialLocation: i == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= kTabletWidth) return _tablet(context, twoPane: width >= kTwoPaneWidth);
    return _phone(context);
  }

  Widget _tablet(BuildContext context, {required bool twoPane}) {
    final q = context.q;
    final items = _items;
    // Home and History side by side; History alone has nothing to add.
    final withHistory = twoPane && shell.currentIndex == 0;
    return Scaffold(
      backgroundColor: q.surfaceAlt,
      body: Row(
        children: [
          SafeArea(
            right: false,
            child: NavigationRail(
              backgroundColor: q.surface,
              selectedIndex: shell.currentIndex,
              onDestinationSelected: _go,
              labelType: NavigationRailLabelType.all,
              indicatorColor: AppColors.blueTint,
              selectedIconTheme: const IconThemeData(color: AppColors.primary),
              unselectedIconTheme: IconThemeData(color: q.muted),
              // The rail replaces the default text style rather than merging
              // it, so the app font is named here.
              selectedLabelTextStyle: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
              unselectedLabelTextStyle: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: q.muted,
              ),
              destinations: [
                for (final (icon, selected, label) in items)
                  NavigationRailDestination(
                    icon: Icon(icon),
                    selectedIcon: Icon(selected),
                    label: Text(label),
                  ),
              ],
            ),
          ),
          VerticalDivider(width: 1, color: q.border),
          Expanded(child: PageFrame(child: shell)),
          if (withHistory) ...[
            VerticalDivider(width: 1, color: q.border),
            const SizedBox(width: 400, child: HistoryScreen()),
          ],
        ],
      ),
    );
  }

  Widget _phone(BuildContext context) {
    final q = context.q;
    final items = _items;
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
                      onTap: () => _go(i),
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
