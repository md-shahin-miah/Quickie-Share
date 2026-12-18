import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/connectivity/presentation/screens/connection_help_screen.dart';
import '../../features/files/presentation/screens/storage_browser_screen.dart';
import '../../features/files/presentation/screens/select_files_screen.dart';
import '../../features/group_share/presentation/screens/group_join_screen.dart';
import '../../features/group_share/presentation/screens/group_share_screen.dart';
import '../../features/history/presentation/screens/history_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/home/presentation/screens/home_shell.dart';
import '../../features/onboarding/presentation/screens/permissions_screen.dart';
import '../../features/onboarding/presentation/screens/profile_setup_screen.dart';
import '../../features/onboarding/presentation/screens/welcome_screen.dart';
import '../../features/phone_clone/presentation/screens/apps_restore_screen.dart';
import '../../features/phone_clone/presentation/screens/phone_clone_screen.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/presentation/screens/about_screen.dart';
import '../../features/profile/presentation/screens/friends_screen.dart';
import '../../features/profile/presentation/screens/settings_screen.dart';
import '../../features/transfer/domain/usecases/transfer_usecases.dart';
import '../../features/transfer/presentation/screens/receive_screen.dart';
import '../../features/transfer/presentation/screens/scan_screen.dart';
import '../../features/transfer/presentation/screens/send_to_screen.dart';
import '../../features/transfer/presentation/screens/transfer_complete_screen.dart';
import '../../features/transfer/presentation/screens/transfer_screen.dart';
import '../../features/web_share/presentation/screens/share_to_pc_screen.dart';
import '../di/injection.dart';
import '../widgets/adaptive.dart';

abstract final class Routes {
  static const welcome = '/welcome';
  static const permissions = '/welcome/permissions';
  static const home = '/home';
  static const history = '/history';
  static const settings = '/settings';
  static const editProfile = '/settings/profile';
  static const friends = '/settings/friends';
  static const about = '/settings/about';
  static const select = '/select';
  static const sendTo = '/send-to';
  static const receive = '/receive';
  static const scan = '/scan';
  static const help = '/connection-help';
  static const phoneClone = '/phone-clone';
  static const sharePc = '/share-pc';
  static const group = '/group';
  static const groupJoin = '/group-join';
  static const appsRestore = '/apps-restore';
  static const storage = '/storage';

  static String transfer(String id) => '/transfer/$id';
  static String transferDone(String id) => '/transfer/$id/done';
}

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Pages are built explicitly so transitions do not depend on go_router
/// recognising the app type.
Page<void> _page(GoRouterState state, Widget child) =>
    MaterialPage<void>(key: state.pageKey, child: child);

/// A full-screen page: phone-width and centred on a tablet.
Page<void> _framed(GoRouterState state, Widget child) => _page(state, PageFrame(child: child));

GoRoute _route(String path, Widget Function(GoRouterState s) build) => GoRoute(
  path: path,
  parentNavigatorKey: rootNavigatorKey,
  pageBuilder: (context, state) => _framed(state, build(state)),
);

class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<Object?> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }
  late final StreamSubscription<Object?> _sub;
  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final profiles = sl<ProfileRepository>();
  final refresh = _StreamListenable(profiles.watch());
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Routes.home,
    refreshListenable: refresh,
    redirect: (context, state) {
      final onboarded = profiles.current.onboarded;
      final inOnboarding = state.matchedLocation.startsWith(Routes.welcome);
      if (!onboarded && !inOnboarding) return Routes.welcome;
      if (onboarded && inOnboarding) return Routes.home;
      return null;
    },
    errorPageBuilder: (context, state) =>
        _page(state, const HomeScreen()),
    routes: [
      GoRoute(
        path: Routes.welcome,
        pageBuilder: (c, s) => _framed(s, const WelcomeScreen()),
        routes: [
          GoRoute(
            path: 'permissions',
            pageBuilder: (c, s) => _framed(s, const PermissionsScreen()),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        pageBuilder: (context, state, shell) =>
            _page(state, HomeShell(shell: shell)),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                pageBuilder: (c, s) => _page(s, const HomeScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.history,
                pageBuilder: (c, s) => _page(s, const HistoryScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.settings,
                pageBuilder: (c, s) => _page(s, const SettingsScreen()),
              ),
            ],
          ),
        ],
      ),
      _route(Routes.editProfile, (_) => const ProfileSetupScreen(editing: true)),
      _route(Routes.friends, (_) => const FriendsScreen()),
      _route(Routes.about, (_) => const AboutScreen()),
      _route(Routes.select, (_) => const SelectFilesScreen()),
      _route(Routes.storage, (_) => const StorageBrowserScreen()),
      _route(Routes.sendTo, (_) => const SendToScreen()),
      _route(Routes.receive, (_) => const ReceiveScreen()),
      _route(Routes.scan, (s) => ScanScreen(pickOnly: s.uri.queryParameters['pick'] == '1')),
      _route(Routes.appsRestore, (s) => AppsRestoreScreen(path: s.uri.queryParameters['path'] ?? '')),
      _route(Routes.help, (_) => const ConnectionHelpScreen()),
      _route(Routes.phoneClone, (_) => const PhoneCloneScreen()),
      _route(
        Routes.sharePc,
        (s) => ShareToPcScreen(
          iphone: s.uri.queryParameters['to'] == 'iphone',
          invite: s.uri.queryParameters['to'] == 'quickie',
        ),
      ),
      _route(Routes.group, (_) => const GroupShareScreen()),
      _route(
        Routes.groupJoin,
        (s) => GroupJoinScreen(scan: s.extra as ScannedGroup?),
      ),
      _route(
        '/transfer/:id',
        (s) => TransferScreen(id: s.pathParameters['id']!),
      ),
      _route(
        '/transfer/:id/done',
        (s) => TransferCompleteScreen(id: s.pathParameters['id']!),
      ),
    ],
  );
});
