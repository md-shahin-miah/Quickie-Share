import '../entities/hotspot_problem.dart';
import '../platform/platform_bridge.dart';
import 'l10n.dart';

/// Why the hotspot is off, in the app's language.
String hotspotProblemText(HotspotProblem problem) => switch (problem) {
  HotspotProblem.locationOff => tr.hotspotNeedsLocation,
  HotspotProblem.permission => tr.hotspotNeedsPermission,
  HotspotProblem.otherHotspotOn => tr.hotspotOtherOn,
  HotspotProblem.wifiOn => tr.hotspotWifiOn,
  HotspotProblem.blocked => tr.hotspotBlocked,
  HotspotProblem.noChannel => tr.hotspotNoChannel,
  HotspotProblem.unsupported => tr.hotspotUnsupported,
  HotspotProblem.stopped => tr.hotspotStopped,
  HotspotProblem.failed => tr.hotspotFailed,
};

/// For screens that only show a message when their hotspot fails.
String hotspotErrorText(Object error) => hotspotProblemText(hotspotProblemOf(error));
