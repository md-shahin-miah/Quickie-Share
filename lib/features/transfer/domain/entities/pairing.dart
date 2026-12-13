import '../../../../core/entities/hotspot_problem.dart';
import '../../../friends/domain/entities/friend.dart';
import 'nearby_device.dart';

enum QrTargetKind { receiver, group }

/// What a scanned Quickie QR code says about the device that shows it.
class PeerQr {
  const PeerQr({
    required this.kind,
    required this.peerId,
    required this.name,
    required this.colorIndex,
    required this.addresses,
    required this.port,
    required this.code,
    this.ssid,
    this.passphrase,
    this.security,
  });

  final QrTargetKind kind;
  final String peerId;
  final String name;
  final int colorIndex;
  final List<String> addresses;
  final int port;
  final String code;
  final String? ssid;
  final String? passphrase;
  final String? security;

  bool get hasHotspot => ssid != null && passphrase != null;
}

/// Who to send to.
sealed class SendTarget {
  const SendTarget();
  String get displayName;
  int get colorIndex;
}

class NearbyTarget extends SendTarget {
  const NearbyTarget(this.device);
  final NearbyDevice device;
  @override
  String get displayName => device.name;
  @override
  int get colorIndex => device.colorIndex;
}

class FriendTarget extends SendTarget {
  const FriendTarget(this.friend);
  final Friend friend;
  @override
  String get displayName => friend.name;
  @override
  int get colorIndex => friend.colorIndex;
}

class QrTarget extends SendTarget {
  const QrTarget(this.qr);
  final PeerQr qr;
  @override
  String get displayName => qr.name;
  @override
  int get colorIndex => qr.colorIndex;
}

class CodeTarget extends SendTarget {
  const CodeTarget(this.code, this.device);
  final String code;
  final NearbyDevice device;
  @override
  String get displayName => device.name;
  @override
  int get colorIndex => device.colorIndex;
}

/// What the Receive screen shows.
class ReceiveInfo {
  const ReceiveInfo({
    required this.code,
    required this.qrData,
    required this.addresses,
    required this.port,
    required this.visibleUntil,
    this.hotspotSsid,
    this.hotspotPassphrase,
    this.phoneHotspotOn = false,
    this.hotspotProblem,
  });

  /// The phone's own hotspot (from Settings) is on: Android allows no direct
  /// link next to it, so the other phone joins that hotspot instead.
  final bool phoneHotspotOn;

  /// Why Receive could not open its hotspot; null while it is on (or the
  /// phone's own hotspot is).
  final HotspotProblem? hotspotProblem;

  /// Six characters, unformatted.
  final String code;
  final String qrData;
  final List<String> addresses;
  final int port;
  final DateTime visibleUntil;
  final String? hotspotSsid;
  final String? hotspotPassphrase;

  bool get hasDirectLink => hotspotSsid != null;
}

/// A transfer someone wants to send to this phone, waiting for consent.
class IncomingOffer {
  const IncomingOffer({
    required this.id,
    required this.transferId,
    required this.peerId,
    required this.peerName,
    required this.peerModel,
    required this.peerColor,
    required this.fileCount,
    required this.totalBytes,
    required this.photoCount,
    required this.videoCount,
    required this.otherCount,
    required this.fileNames,
    required this.verificationCode,
    required this.isFriend,
    this.freeBytes,
    this.text,
  });

  final String id;

  /// Id the transfer will have once accepted.
  final String transferId;
  final String peerId;
  final String peerName;
  final String peerModel;
  final int peerColor;
  final int fileCount;
  final int totalBytes;
  final int photoCount;
  final int videoCount;
  final int otherCount;
  final List<String> fileNames;
  final String verificationCode;
  final bool isFriend;
  final int? freeBytes;

  /// A message sent with (or instead of) the files.
  final String? text;
  bool get hasText => text != null && text!.isNotEmpty;

  bool get enoughSpace => freeBytes == null || freeBytes! > totalBytes;
}
