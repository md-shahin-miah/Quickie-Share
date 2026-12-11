import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/quickie_logo.dart';
import '../../../../core/l10n/l10n.dart';

/// About, privacy and the published commitments, in plain language.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static List<String> get _commitments => [
    tr.commitNoAds,
    tr.commitNoAccount,
    tr.commitNoTracking,
    tr.commitNoUpload,
    tr.commitNoSelling,
    tr.commitChangelog,
  ];

  static List<(String, String)> get _privacy => [
    (tr.privacyP2pTitle, tr.privacyP2pBody),
    (tr.privacyE2eTitle, tr.privacyE2eBody),
    (tr.privacyCheckedTitle, tr.privacyCheckedBody),
    (tr.privacyNoAccountTitle, tr.privacyNoAccountBody),
    (tr.privacyHistoryTitle, tr.privacyHistoryBody),
  ];

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final privacyFirst = GoRouterState.of(context).uri.queryParameters['section'] == 'privacy';
    final privacy = QCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr.privacyAndSecurity, style: AppText.h3),
          const SizedBox(height: 10),
          for (final p in _privacy) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(Icons.verified_user_outlined, color: AppColors.green, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.$1, style: AppText.title.copyWith(fontSize: 14)),
                      Text(p.$2, style: AppText.small.copyWith(color: q.muted)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
    final commitments = QCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr.ourCommitments, style: AppText.h3),
          const SizedBox(height: 10),
          for (final c in _commitments)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check_rounded, color: AppColors.primary, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(c, style: AppText.body)),
                ],
              ),
            ),
        ],
      ),
    );
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            QTopBar(title: privacyFirst ? tr.privacyAndSecurity : tr.aboutQuickie, onBack: () => context.pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  if (!privacyFirst) ...[
                    Row(
                      children: [
                        const QuickieLogo(size: 52),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Quickie', style: AppText.h3),
                            Text(tr.versionLine, style: AppText.small.copyWith(color: q.muted)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    commitments,
                    const SizedBox(height: 12),
                    privacy,
                  ] else ...[
                    privacy,
                    const SizedBox(height: 12),
                    commitments,
                  ],
                  const SizedBox(height: 12),
                  Text(
                    tr.transferEngineNote,
                    style: AppText.small.copyWith(color: q.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
