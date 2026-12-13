import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/entities/picked_file.dart';
import '../../../../core/l10n/hotspot_problem_text.dart';
import '../../domain/entities/web_share_state.dart';
import '../../domain/usecases/web_share_usecases.dart';

/// The browser-transfer server runs while the Share to PC screen is open.
class WebShareNotifier extends AsyncNotifier<WebShareState> {
  @override
  Future<WebShareState> build() async {
    final uc = sl<BrowserShare>();
    final sub = uc.watch().listen((s) => state = AsyncData(s));
    ref.onDispose(() {
      sub.cancel();
      uc.stop();
    });
    return uc.start();
  }

  void offer(List<PickedFile> files) => sl<BrowserShare>().offer(files);

  /// Starts the direct link; returns a message to show when it cannot, and
  /// keeps the current state (a failed link must not end the session).
  Future<String?> startDirectLink() async {
    try {
      state = AsyncData(await sl<BrowserShare>().startDirectLink());
      return null;
    } on SocketException catch (e) {
      return e.message;
    } catch (e) {
      return hotspotErrorText(e);
    }
  }
}

final webShareProvider =
    AsyncNotifierProvider.autoDispose<WebShareNotifier, WebShareState>(
      WebShareNotifier.new,
    );
