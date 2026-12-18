import 'package:material_ui/material_ui.dart';
import 'package:open_filex/open_filex.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/platform/platform_bridge.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/pill_button.dart';

/// An app that arrived as APK files: one file, or a split app's base.apk and
/// split_*.apk files, which the sender puts in a folder named after the app.
class ReceivedApp {
  const ReceivedApp(this.name, this.paths);
  final String name;
  final List<String> paths;
}

/// Groups received files into installable apps. Files that are not APKs are
/// left out.
List<ReceivedApp> groupReceivedApps(Iterable<String> paths) {
  final singles = <ReceivedApp>[];
  final splits = <String, List<String>>{};
  for (final p in paths) {
    final normal = p.replaceAll('\\', '/');
    final slash = normal.lastIndexOf('/');
    final file = normal.substring(slash + 1);
    if (!file.toLowerCase().endsWith('.apk')) continue;
    final isSplitPart = file == 'base.apk' || file.startsWith('split_');
    if (isSplitPart && slash > 0) {
      splits.putIfAbsent(normal.substring(0, slash), () => []).add(p);
    } else {
      singles.add(ReceivedApp(file.substring(0, file.length - 4), [p]));
    }
  }
  return [
    for (final e in splits.entries)
      ReceivedApp(e.key.substring(e.key.lastIndexOf('/') + 1), e.value),
    ...singles,
  ];
}

/// Hands the app to Android's installer and tells the user how it went.
Future<void> installReceivedApp(BuildContext context, ReceivedApp app) async {
  String result;
  try {
    result = await sl<PlatformBridge>().installApks(app.paths);
  } catch (e) {
    result = 'failed:$e';
  }
  if (!context.mounted) return;
  if (result == 'installed') {
    showSnack(context, tr.appInstalled(app.name));
  } else if (result == 'needs_permission') {
    showSnack(context, tr.allowInstallApps);
  } else if (result.startsWith('failed:')) {
    final why = result.substring(7);
    showSnack(context, tr.couldNotInstallApp(app.name, why.isEmpty ? '-' : why));
  }
}

/// Opens a received file; an APK installs instead, together with the other
/// parts of its app found in [all].
Future<void> openReceivedFile(BuildContext context, String path, Iterable<String> all) async {
  if (path.toLowerCase().endsWith('.apk')) {
    final app = groupReceivedApps({path, ...all}).where((a) => a.paths.contains(path)).firstOrNull;
    if (app != null) return installReceivedApp(context, app);
  }
  await OpenFilex.open(path);
}

/// "Received apps" with an Install button for each.
class ReceivedAppsCard extends StatelessWidget {
  const ReceivedAppsCard({super.key, required this.apps});
  final List<ReceivedApp> apps;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: AppColors.blueTint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < apps.length && i < 4; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(Icons.android_rounded, color: AppColors.primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      apps[i].name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.title.copyWith(fontSize: 14, color: AppColors.deep),
                    ),
                  ),
                  PillButton(
                    label: tr.install,
                    expand: false,
                    height: 34,
                    onPressed: () => installReceivedApp(context, apps[i]),
                  ),
                ],
              ),
            ),
          if (apps.length > 4)
            Text(
              tr.moreAppsInHistory(apps.length - 4),
              style: AppText.small.copyWith(color: q.muted),
            ),
          Text(tr.receivedAppsHint, style: AppText.small.copyWith(color: AppColors.deep)),
        ],
      ),
    );
  }
}
