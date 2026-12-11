import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../../transfer/presentation/providers/transfer_providers.dart';
import '../../domain/usecases/media_usecases.dart';
import '../providers/media_providers.dart';

/// "Share → Quickie" from Gallery, Files or any app: the shared files (or a
/// shared link or note, as a message) become the selection and the Send to
/// screen opens. Many transfers never touch
/// the home screen.
class SharedFilesListener extends ConsumerStatefulWidget {
  const SharedFilesListener({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<SharedFilesListener> createState() => _SharedFilesListenerState();
}

class _SharedFilesListenerState extends ConsumerState<SharedFilesListener> {
  StreamSubscription<void>? _sub;

  @override
  void initState() {
    super.initState();
    final uc = sl<TakeSharedFiles>();
    _sub = uc.arrivals.listen((_) => _take());
    WidgetsBinding.instance.addPostFrameCallback((_) => _take());
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _take() async {
    if (!ref.read(profileProvider).onboarded) return;
    final uc = sl<TakeSharedFiles>();
    final files = await uc(const NoParams());
    final text = await uc.text();
    if ((files.isEmpty && (text == null || text.isEmpty)) || !mounted) return;
    final selection = ref.read(selectionProvider.notifier);
    if (files.isNotEmpty) {
      selection.setFiles(files);
    } else {
      selection.clear();
    }
    if (text != null && text.isNotEmpty) selection.setText(text);
    ref.read(sendFlowProvider.notifier).set(const SendFlow());
    final c = rootNavigatorKey.currentContext;
    if (c != null && c.mounted) {
      GoRouter.of(c).go(Routes.home);
      GoRouter.of(c).push(Routes.sendTo);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
