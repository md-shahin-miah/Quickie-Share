import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/entities/picked_file.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/l10n/hotspot_problem_text.dart';
import '../../../transfer/domain/usecases/transfer_usecases.dart';
import '../../domain/entities/group_state.dart';
import '../../domain/usecases/group_usecases.dart';

/// Hosting lasts while the Group Share screen is open.
class GroupHostNotifier extends AsyncNotifier<GroupHostState> {
  @override
  Future<GroupHostState> build() async {
    final uc = sl<HostGroup>();
    final sub = uc.watch().listen((s) => state = AsyncData(s));
    ref.onDispose(() {
      sub.cancel();
      uc.stop();
    });
    return uc();
  }

  Future<Result<List<String>>> send(List<PickedFile> files) =>
      sl<SendToGroup>()(files);

  /// Starts the direct link; returns a message to show when it cannot, and
  /// keeps the current state (a failed link must not end the session).
  Future<String?> startDirectLink() async {
    try {
      state = AsyncData(await sl<HostGroup>().startDirectLink());
      return null;
    } on SocketException catch (e) {
      return e.message;
    } catch (e) {
      return hotspotErrorText(e);
    }
  }
}

final groupHostProvider =
    AsyncNotifierProvider.autoDispose<GroupHostNotifier, GroupHostState>(
      GroupHostNotifier.new,
    );

enum JoinPhase { joining, waiting, receiving, failed, closed }

class JoinState {
  const JoinState(this.phase, {this.hostName, this.transferId, this.error});
  final JoinPhase phase;
  final String? hostName;
  final String? transferId;
  final String? error;
}

/// Joining someone's group from a scanned QR code or a typed code.
class GroupJoinNotifier extends Notifier<JoinState> {
  bool _leaving = false;

  @override
  JoinState build() {
    ref.onDispose(() {
      if (state.phase == JoinPhase.waiting || state.phase == JoinPhase.joining) {
        _leaving = true;
        sl<JoinGroup>().leave();
      }
    });
    return const JoinState(JoinPhase.joining);
  }

  Future<void> join(ScannedGroup scan) async {
    final uc = sl<JoinGroup>();
    final result = await uc(qr: scan.qr, code: scan.code, device: scan.device);
    if (!ref.mounted) return;
    await result.fold(
      (host) async {
        state = JoinState(JoinPhase.waiting, hostName: host);
        final id = await uc.waitForTransfer();
        if (!ref.mounted || _leaving) return;
        state = id == null
            ? JoinState(JoinPhase.closed, hostName: host)
            : JoinState(JoinPhase.receiving, hostName: host, transferId: id);
      },
      (f) async => state = JoinState(JoinPhase.failed, error: f.message),
    );
  }

  Future<void> leave() async {
    _leaving = true;
    await sl<JoinGroup>().leave();
  }
}

final groupJoinProvider =
    NotifierProvider.autoDispose<GroupJoinNotifier, JoinState>(
      GroupJoinNotifier.new,
    );
