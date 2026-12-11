class WebUploadView {
  const WebUploadView({
    required this.name,
    required this.size,
    required this.received,
    required this.done,
    required this.failed,
  });
  final String name;
  final int size;
  final int received;
  final bool done;
  final bool failed;
}

class WebShareState {
  const WebShareState({
    required this.urls,
    required this.clients,
    required this.uploads,
    required this.offeredCount,
    required this.offeredBytes,
    required this.downloads,
    this.hotspotSsid,
    this.hotspotPassphrase,
    this.hotspotSecurity,
  });

  /// Addresses to type into a browser, best first.
  final List<String> urls;
  final int clients;
  final List<WebUploadView> uploads;
  final int offeredCount;
  final int offeredBytes;
  final int downloads;
  final String? hotspotSsid;
  final String? hotspotPassphrase;

  /// 'wpa2', 'wpa3' or 'wpa3-transition' (decides the Wi-Fi QR's T: field).
  final String? hotspotSecurity;

  String? get primaryUrl => urls.isEmpty ? null : urls.first;
  bool get connected => clients > 0;
}
