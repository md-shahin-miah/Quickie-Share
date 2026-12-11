import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/usecase/usecase.dart';
import 'features/files/presentation/widgets/shared_files_listener.dart';
import 'features/history/domain/usecases/record_finished_transfers.dart';
import 'features/profile/domain/usecases/profile_usecases.dart';
import 'features/profile/presentation/providers/profile_provider.dart';
import 'features/transfer/domain/usecases/transfer_usecases.dart';
import 'features/transfer/presentation/widgets/incoming_offer_listener.dart';
import 'core/l10n/l10n.dart';

class QuickieApp extends ConsumerStatefulWidget {
  const QuickieApp({super.key});

  @override
  ConsumerState<QuickieApp> createState() => _QuickieAppState();
}

class _QuickieAppState extends ConsumerState<QuickieApp> {
  @override
  void initState() {
    super.initState();
    sl<RecordFinishedTransfers>().start();
    // Start listening for nearby phones once onboarding is done; until then
    // there is no name to show anyone.
    if (sl<GetProfile>()().onboarded) {
      sl<StartTransferServices>()(const NoParams());
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final dark = ref.watch(profileProvider.select((p) => p.darkMode));
    final language = ref.watch(profileProvider.select((p) => p.language));
    ref.listen(profileProvider.select((p) => p.onboarded), (_, onboarded) {
      if (onboarded) sl<StartTransferServices>()(const NoParams());
    });
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: MaterialApp.router(
        title: 'Quickie',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        locale: Locale(language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        routerConfig: router,
        builder: (context, child) {
          // Text made outside widgets (errors, summaries) follows the
          // language too; the key rebuilds every open screen when it changes.
          setStrings(AppLocalizations.of(context));
          return KeyedSubtree(
            key: ValueKey(language),
            child: SharedFilesListener(
              child: IncomingOfferListener(child: child ?? const SizedBox()),
            ),
          );
        },
      ),
    );
  }
}
