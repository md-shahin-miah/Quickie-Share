import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

import '../entities/hotspot_problem.dart';

/// What went wrong when [PlatformBridge.startHotspot] failed.
HotspotProblem hotspotProblemOf(Object error) {
  if (error is! PlatformException2) return HotspotProblem.failed;
  return switch (error.code) {
    'location_off' => HotspotProblem.locationOff,
    'permission' => HotspotProblem.permission,
    'incompatible_mode' => HotspotProblem.otherHotspotOn,
    'wifi_on' => HotspotProblem.wifiOn,
    'tethering_disallowed' => HotspotProblem.blocked,
    'no_channel' => HotspotProblem.noChannel,
    'unsupported' => HotspotProblem.unsupported,
    _ => HotspotProblem.failed,
  };
}

/// Credentials of a local-only hotspot this phone is hosting.
class HotspotInfo {
  const HotspotInfo({required this.ssid, required this.passphrase, this.security});
  final String ssid;
  final String passphrase;

  /// 'wpa2', 'wpa3' or 'wpa3-transition'.
  final String? security;
}

class WifiState {
  const WifiState({required this.enabled, required this.connected});
  final bool enabled;

  /// Connected to a Wi-Fi network (with or without internet).
  final bool connected;
}

class JoinResult {
  const JoinResult({required this.ok, this.gateway});
  final bool ok;

  /// The hotspot owner's address on the joined network.
  final String? gateway;
}

/// A file behind a content:// URI (document picker, share sheet, folder).
class DocumentMeta {
  const DocumentMeta({
    required this.uri,
    required this.name,
    required this.size,
    required this.modifiedMs,
    this.relativePath,
  });
  final String uri;
  final String name;
  final int size;
  final int modifiedMs;

  /// "Holiday/IMG_1.jpg" for files inside a picked folder.
  final String? relativePath;

  static DocumentMeta fromMap(Map<Object?, Object?> m) => DocumentMeta(
    uri: m['uri'] as String,
    name: m['name'] as String? ?? 'file',
    size: (m['size'] as num?)?.toInt() ?? 0,
    modifiedMs: (m['modified'] as num?)?.toInt() ?? 0,
    relativePath: m['rel'] as String?,
  );
}

class MediaStat {
  const MediaStat(this.count, this.bytes);
  final int count;
  final int bytes;
}

class BlePeerEvent {
  const BlePeerEvent(this.address, this.data, this.rssi);
  final String address;
  final Uint8List data;
  final int rssi;
}

class BleState {
  const BleState({required this.supported, required this.enabled, required this.canScan});
  final bool supported;
  final bool enabled;
  final bool canScan;
}

class PlatformException2 implements Exception {
  PlatformException2(this.code, this.message);
  final String code;
  final String message;
  @override
  String toString() => message;
}

/// Thin wrapper over the Android side (PlatformChannel.kt). Every call
/// degrades gracefully on platforms where the channel does not exist.
class PlatformBridge {
  /// [android] lets tests talk to a mocked channel off Android.
  PlatformBridge([MethodChannel? channel, bool? android])
    : _channel = channel ?? const MethodChannel('quickie/platform'),
      _isAndroid = android ?? Platform.isAndroid {
    if (_android) _channel.setMethodCallHandler(_onNativeCall);
  }

  final MethodChannel _channel;
  final _blePeers = StreamController<BlePeerEvent>.broadcast();
  final _linkRequests = StreamController<String>.broadcast();
  final _shared = StreamController<void>.broadcast();
  final _hotspotStopped = StreamController<void>.broadcast();

  /// Android closed the hotspot after it had started.
  Stream<void> get hotspotStopped => _hotspotStopped.stream;

  final bool _isAndroid;
  bool get _android => _isAndroid;

  /// Quickie advertisements heard over Bluetooth.
  Stream<BlePeerEvent> get blePeers => _blePeers.stream;

  /// Bluetooth addresses of phones asking this one for a direct link.
  Stream<String> get linkRequests => _linkRequests.stream;

  /// Fires when files were shared to Quickie from another app.
  Stream<void> get sharedFilesArrived => _shared.stream;

  Future<Object?> _onNativeCall(MethodCall call) async {
    final args = call.arguments;
    switch (call.method) {
      case 'onBlePeer':
        final m = args as Map<Object?, Object?>;
        _blePeers.add(
          BlePeerEvent(m['address'] as String, m['data'] as Uint8List, (m['rssi'] as num).toInt()),
        );
      case 'onLinkRequested':
        _linkRequests.add((args as Map<Object?, Object?>)['address'] as String);
      case 'onShared':
        _shared.add(null);
      case 'onHotspotStopped':
        _hotspotStopped.add(null);
    }
    return null;
  }

  Future<T?> _call<T>(String method, [Map<String, Object?>? args]) async {
    if (!_android) return null;
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on PlatformException catch (e) {
      throw PlatformException2(e.code, e.message ?? e.code);
    } on MissingPluginException {
      return null;
    }
  }

  Future<int> sdkInt() async => await _call<int>('sdkInt') ?? 0;

  Future<String> deviceModel() async =>
      await _call<String>('deviceModel') ?? Platform.localHostname;

  Future<void> setMulticastLock(bool on) =>
      _call<void>('multicastLock', {'on': on});

  // Hotspot -------------------------------------------------------------------

  /// High-speed mode (Settings): the direct link uses Wi-Fi Direct on 5 GHz
  /// where the phone can, falling back to the ordinary hotspot.
  bool highSpeed = true;

  /// Settings → Sound when done: the notification sound when a transfer ends.
  bool doneSound = true;

  Future<void> playDone() => _call<void>('playDone');

  /// Whether this phone can run high-speed mode (Android 10+, 5 GHz).
  Future<bool> fastLinkSupported() async => await _call<bool>('fastLinkSupported') ?? false;

  Future<HotspotInfo?> startHotspot() async {
    final m = await _call<Map<Object?, Object?>>('startHotspot', {'fast': highSpeed});
    if (m == null) return null;
    return HotspotInfo(
      ssid: m['ssid'] as String,
      passphrase: m['passphrase'] as String,
      security: m['security'] as String?,
    );
  }

  Future<void> stopHotspot() => _call<void>('stopHotspot');

  /// Asks the system to join [ssid]; the user confirms in a system dialog.
  Future<JoinResult> joinWifi(String ssid, String passphrase, {String? security}) async {
    final m = await _call<Map<Object?, Object?>>('joinWifi', {
      'ssid': ssid,
      'passphrase': passphrase,
      'security': security,
    });
    if (m == null) return const JoinResult(ok: false);
    return JoinResult(ok: m['ok'] == true, gateway: m['gateway'] as String?);
  }

  Future<void> leaveWifi() => _call<void>('leaveWifi');

  Future<WifiState> wifiState() async {
    final m = await _call<Map<Object?, Object?>>('wifiState');
    if (m == null) return const WifiState(enabled: true, connected: true);
    return WifiState(enabled: m['enabled'] == true, connected: m['connected'] == true);
  }

  Future<void> openWifiSettings() => _call<void>('openWifiSettings');
  Future<void> openBluetoothSettings() => _call<void>('openBluetoothSettings');

  /// The phone's Location switch. Android 12 and older need it on to open a
  /// hotspot (8 to 12) or scan for Bluetooth (11 and older).
  Future<bool> locationOn() async => await _call<bool>('locationOn') ?? true;
  Future<void> openLocationSettings() => _call<void>('openLocationSettings');

  /// Turns Wi-Fi on in place (Android 9 and older) or opens the Wi-Fi panel;
  /// true when it is on now.
  Future<bool> enableWifi() async => await _call<bool>('enableWifi') ?? true;

  /// The system "turn on Bluetooth?" dialog; true when Bluetooth is on now.
  Future<bool> enableBluetooth() async => await _call<bool>('enableBluetooth') ?? false;

  // Storage -------------------------------------------------------------------

  Future<void> scanFile(String path) => _call<void>('scanFile', {'path': path});

  Future<int?> freeSpace(String path) async =>
      (await _call<num>('freeSpace', {'path': path}))?.toInt();

  /// Public Download/Quickie folder, or null where it does not apply.
  Future<String?> publicSaveDir() => _call<String>('publicSaveDir');

  /// Android 11+: whether "All files access" is on. Null on Android 10 and
  /// older, where the ordinary storage permission covers browsing.
  Future<bool?> allFilesAccess() => _call<bool>('allFilesAccess');

  /// Opens Settings → All files access for Quickie.
  Future<void> requestAllFilesAccess() => _call<void>('requestAllFilesAccess');

  /// Internal storage first, then any SD card or USB drive.
  Future<List<({String path, bool removable})>> storageRoots() async {
    final list = await _call<List<Object?>>('storageRoots') ?? const [];
    return [
      for (final e in list.cast<Map<Object?, Object?>>())
        (path: e['path'] as String, removable: e['removable'] as bool? ?? false),
    ];
  }

  // Installing received apps --------------------------------------------------

  /// Whether Quickie may install apps (Settings → Install unknown apps).
  Future<bool> canInstallApps() async => await _call<bool>('canInstallApps') ?? false;

  /// Installs one app from its APK files (a split app's files go together).
  /// Returns 'installed', 'cancelled', 'needs_permission' or `failed:` plus
  /// the reason.
  Future<String> installApks(List<String> paths) async =>
      await _call<String>('installApks', {'paths': paths}) ?? 'failed:';

  /// Folders received files may go to: 'download', 'documents' and, with an
  /// SD card in, 'sdcard' (Quickie's own folder there).
  Future<Map<String, String?>> saveDirs() async {
    final m = await _call<Map<Object?, Object?>>('saveDirs') ?? const {};
    return {for (final e in m.entries) e.key as String: e.value as String?};
  }

  Future<List<DocumentMeta>> _docs(String method, [Map<String, Object?>? args]) async {
    final list = await _call<List<Object?>>(method, args);
    return [
      for (final e in list ?? const [])
        DocumentMeta.fromMap(e as Map<Object?, Object?>),
    ];
  }

  /// The system document picker; [mimes] narrows it to those types.
  Future<List<DocumentMeta>> pickDocuments({List<String>? mimes}) =>
      _docs('pickDocuments', {'mimes': mimes});
  Future<List<DocumentMeta>> pickFolder() => _docs('pickFolder');
  Future<List<DocumentMeta>> takeSharedFiles() => _docs('takeSharedFiles');

  /// Quickie's own installed APK: (path, size, number of split parts).
  Future<({String path, int size, int splits})?> ownApk() async {
    final m = await _call<Map<Object?, Object?>>('ownApk');
    if (m == null) return null;
    return (
      path: m['path'] as String,
      size: (m['size'] as num).toInt(),
      splits: (m['splits'] as num).toInt(),
    );
  }

  /// Text (a link, a note) shared to Quickie from another app, once.
  Future<String?> takeSharedText() => _call<String>('takeSharedText');

  /// A detached file descriptor for [uri]; open `/proc/self/fd/<fd>` and
  /// then call [closeFd].
  Future<int> openFd(String uri) async {
    final fd = await _call<int>('openFd', {'uri': uri});
    if (fd == null) throw const FileSystemException('Cannot open document');
    return fd;
  }

  Future<void> closeFd(int fd) => _call<void>('closeFd', {'fd': fd});

  // Transfer service ----------------------------------------------------------

  Future<void> startTransferService(String title, String text) =>
      _call<void>('startTransferService', {'title': title, 'text': text});

  Future<void> stopTransferService() => _call<void>('stopTransferService');

  // Phone Clone ---------------------------------------------------------------

  Future<Map<String, MediaStat>> mediaStats() async {
    final m = await _call<Map<Object?, Object?>>('mediaStats') ?? const {};
    return {
      for (final e in m.entries)
        e.key as String: MediaStat(
          ((e.value as Map)['count'] as num).toInt(),
          ((e.value as Map)['bytes'] as num).toInt(),
        ),
    };
  }

  /// Every item of [kind] ('images', 'video', 'audio') as content URIs.
  Future<List<DocumentMeta>> mediaFiles(String kind) async {
    final list = await _call<List<Object?>>('mediaFiles', {'kind': kind});
    return [
      for (final e in list ?? const [])
        DocumentMeta.fromMap(e as Map<Object?, Object?>),
    ];
  }

  /// -1 when contacts permission is missing.
  Future<int> contactCount() async => await _call<int>('contactCount') ?? 0;

  /// Contacts as one .vcf file; [keys] limits it to those lookup keys.
  Future<(String path, int count)?> exportContacts({List<String>? keys}) async {
    final m = await _call<Map<Object?, Object?>>('exportContacts', {'keys': keys});
    if (m == null) return null;
    return (m['path'] as String, (m['count'] as num).toInt());
  }

  /// Contacts by name: lookup key, name and first phone number. Throws
  /// [PlatformException2] without contacts permission.
  Future<List<({String key, String name, String? phone})>> contactList() async {
    final list = await _call<List<Object?>>('contactList') ?? const [];
    return [
      for (final e in list)
        (key: (e as Map)['key'] as String, name: e['name'] as String? ?? '', phone: e['phone'] as String?),
    ];
  }

  /// Installed apps with their APK files, for sending.
  Future<List<({String package, String label, String? version, List<String> apks, int size})>>
  appPackages() async {
    final list = await _call<List<Object?>>('appPackages') ?? const [];
    return [
      for (final e in list)
        (
          package: (e as Map)['package'] as String,
          label: e['label'] as String? ?? e['package'] as String,
          version: e['version'] as String?,
          apks: [for (final a in e['apks'] as List) a as String],
          size: (e['size'] as num?)?.toInt() ?? 0,
        ),
    ];
  }

  /// An app's launcher icon as PNG bytes.
  Future<Uint8List?> appIcon(String package, {int px = 96}) =>
      _call<Uint8List>('appIcon', {'package': package, 'px': px});

  Future<List<(String package, String label)>> installedApps() async {
    final list = await _call<List<Object?>>('installedApps') ?? const [];
    return [
      for (final e in list)
        ((e as Map)['package'] as String, e['label'] as String),
    ];
  }

  Future<bool> isInstalled(String package) async =>
      await _call<bool>('isInstalled', {'package': package}) ?? false;

  Future<void> openPlayStore(String package) =>
      _call<void>('openPlayStore', {'package': package});

  /// Opens a web page in the browser; false when no browser can open it.
  Future<bool> openUrl(String url) async =>
      await _call<bool>('openUrl', {'url': url}) ?? false;

  // Bluetooth -----------------------------------------------------------------

  Future<BleState> bleState() async {
    final m = await _call<Map<Object?, Object?>>('bleState');
    if (m == null) return const BleState(supported: false, enabled: false, canScan: false);
    return BleState(
      supported: m['supported'] == true,
      enabled: m['enabled'] == true,
      canScan: m['canScan'] == true,
    );
  }

  Future<bool> bleStartAdvertising(Uint8List payload) async =>
      await _call<bool>('bleStartAdvertising', {'payload': payload}) ?? false;
  Future<void> bleStopAdvertising() => _call<void>('bleStopAdvertising');
  Future<bool> bleStartScan() async => await _call<bool>('bleStartScan') ?? false;
  Future<void> bleStopScan() => _call<void>('bleStopScan');

  Future<void> bleRespondLink(String address, Uint8List payload) =>
      _call<void>('bleRespondLink', {'address': address, 'payload': payload});

  /// Asks the phone at [address] for a direct link; null if it did not answer.
  Future<Uint8List?> bleRequestLink(String address) =>
      _call<Uint8List>('bleRequestLink', {'address': address});
}
