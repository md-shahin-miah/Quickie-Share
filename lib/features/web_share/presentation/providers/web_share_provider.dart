import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/entities/picked_file.dart';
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

  Future<void> startDirectLink() async {
    state = await AsyncValue.guard(sl<BrowserShare>().startDirectLink);
  }
}

final webShareProvider =
    AsyncNotifierProvider.autoDispose<WebShareNotifier, WebShareState>(
      WebShareNotifier.new,
    );
