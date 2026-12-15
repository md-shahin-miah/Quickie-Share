/// Why this phone could not open its hotspot, so a screen can say so and
/// offer the right fix instead of quietly falling back to shared Wi-Fi.
enum HotspotProblem {
  /// Android 8 to 12 open a hotspot only while the Location switch is on.
  locationOff,

  /// Nearby devices (Android 13+) or location access (12 and older) declined.
  permission,

  /// The phone's own hotspot, or another app's, is already on.
  otherHotspotOn,

  /// The Wi-Fi chip cannot run a hotspot beside Wi-Fi, and Wi-Fi Direct did
  /// not open either: with Wi-Fi off the hotspot opens.
  wifiOn,

  /// Hotspots are blocked on this phone (carrier or work profile).
  blocked,

  /// No free Wi-Fi channel right now.
  noChannel,

  /// Android 7 and older cannot open one for an app.
  unsupported,

  /// It opened, then Android closed it.
  stopped,

  /// Anything else.
  failed;

  /// Problems the turn-on sheet (Location, permissions) can fix.
  bool get fixable => this == locationOff || this == permission;

  /// Problems the user fixes in system settings, after which coming back to
  /// the app should open the hotspot without another tap.
  bool get retryOnReturn => fixable || this == wifiOn;
}
