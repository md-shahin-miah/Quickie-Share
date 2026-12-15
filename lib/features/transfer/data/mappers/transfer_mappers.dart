import 'package:quickie_core/quickie_core.dart' as core;

import '../../../../core/entities/picked_file.dart';
import '../../domain/entities/nearby_device.dart';
import '../../domain/entities/pairing.dart';
import '../../domain/entities/transfer_view.dart';
import 'engine_errors.dart';

/// Converts between the transfer core's live objects and the domain's
/// immutable entities.
abstract final class TransferMappers {
  static TStatus status(core.TransferStatus s) => switch (s) {
    core.TransferStatus.connecting => TStatus.connecting,
    core.TransferStatus.waitingForAccept => TStatus.waitingForAccept,
    core.TransferStatus.transferring => TStatus.transferring,
    core.TransferStatus.paused => TStatus.paused,
    core.TransferStatus.reconnecting => TStatus.reconnecting,
    core.TransferStatus.completed => TStatus.completed,
    core.TransferStatus.failed => TStatus.failed,
    core.TransferStatus.cancelled => TStatus.cancelled,
    core.TransferStatus.declined => TStatus.declined,
  };

  static TFileState fileState(core.FileState s) => switch (s) {
    core.FileState.waiting => TFileState.waiting,
    core.FileState.transferring => TFileState.transferring,
    core.FileState.verifying => TFileState.verifying,
    core.FileState.done => TFileState.done,
    core.FileState.failed => TFileState.failed,
  };

  static TransferView view(core.TransferJob job, {String? groupId, bool joiningHotspot = false}) {
    final peer = job.peer;
    return TransferView(
      id: job.id,
      direction: job.direction == core.TransferDirection.send
          ? TDirection.send
          : TDirection.receive,
      status: status(job.status),
      peerId: peer?.id,
      peerName: job.peerName,
      peerModel: peer?.info.model ?? job.peerInfo?.model ?? '',
      peerColor: peer?.info.color ?? job.peerInfo?.color ?? 0,
      verificationCode: job.verificationCode,
      files: [
        for (final f in job.files)
          TransferFileView(
            name: f.file.name,
            relativePath: f.file.path,
            size: f.file.size,
            transferred: f.transferred,
            state: fileState(f.state),
            category: categoryForName(f.file.name),
            localPath: f.path,
          ),
      ],
      totalBytes: job.totalBytes,
      transferredBytes: job.transferredBytes,
      speed: job.speed,
      remaining: job.remaining,
      startedAt: job.startedAt,
      finishedAt: job.finishedAt,
      error: localizeEngineError(job.error),
      pausedByPeer: job.pausedByPeer,
      lostAt: job.lostAt,
      groupId: groupId,
      text: job.offer.text,
      joiningHotspot: joiningHotspot,
    );
  }

  static DeviceMode mode(core.AnnounceMode m) => switch (m) {
    core.AnnounceMode.receive => DeviceMode.receiving,
    core.AnnounceMode.friends => DeviceMode.friendsOnly,
    core.AnnounceMode.group => DeviceMode.group,
  };

  static NearbyDevice device(core.DiscoveredPeer p, {required bool isFriend}) =>
      NearbyDevice(
        id: p.id,
        name: p.name,
        model: p.model,
        colorIndex: p.color,
        host: p.address.address,
        port: p.port,
        mode: mode(p.mode),
        isFriend: isFriend,
        lastSeen: p.lastSeen,
        codeTag: p.codeTag,
      );

  static PeerQr qr(core.QrPayload p) => PeerQr(
    kind: p.kind == core.QrKind.group ? QrTargetKind.group : QrTargetKind.receiver,
    peerId: core.DeviceIdentity.deviceIdFor(p.identityKey),
    name: p.name,
    colorIndex: p.color,
    addresses: p.addresses,
    port: p.port,
    code: p.code,
    ssid: p.ssid,
    passphrase: p.passphrase,
    security: p.security,
  );
}
