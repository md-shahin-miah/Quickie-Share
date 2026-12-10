import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common.dart';

/// About, privacy and the published commitments, in plain language.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _commitments = [
    'The transfer screen will never contain an advertisement.',
    'We will never require an account to transfer a file.',
    'We will never request location permission.',
    'We will never upload your files to a server you did not choose.',
    'We will never sell, broker or share your data, and there is none to sell.',
    'If any of these change, the changelog says so before it ships.',
  ];

  static const _privacy = [
    ('Files go phone to phone', 'There is no upload, no relay and no cache. Files never touch a server.'),
    ('End-to-end encrypted', 'Every transfer uses fresh X25519 keys and ChaCha20-Poly1305. Both screens show the same 4-digit code so you can check nobody is in between.'),
    ('Checked on arrival', 'Each file is verified with SHA-256. A file that does not match is fetched again, never handed over broken.'),
    ('No account, no tracking', 'No email, no phone number, no analytics on your files. Your device identity is a key made on this phone.'),
    ('Your history stays here', 'Transfer history and friends are stored on this phone only. Clear them any time.'),
  ];

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final privacyFirst = GoRouterState.of(context).uri.queryParameters['section'] == 'privacy';
    final privacy = QCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Privacy and security', style: AppText.h3),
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
          const Text('Our commitments', style: AppText.h3),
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
            QTopBar(title: privacyFirst ? 'Privacy and security' : 'About Quickie', onBack: () => context.pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  if (!privacyFirst) ...[
                    Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: AppColors.headerGradient,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 32),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Quickie', style: AppText.h3),
                            Text('Version 1.0 · No ads. No account. No internet needed.', style: AppText.small.copyWith(color: q.muted)),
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
                    'The transfer engine (protocol, encryption, resume) is a separate open-source module in this app\'s source repository.',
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
