import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/platform/platform_bridge.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/l10n/l10n.dart';

/// Messages are often passwords and codes: show every character as typed.
/// (The app font's contextual alternates turn "2x" into "2×".)
const messageFontFeatures = [FontFeature.disable('calt'), FontFeature.disable('liga')];

/// The first web link in [text], if any.
String? firstLink(String text) {
  final m = RegExp(r'''https?://[^\s<>"']+''', caseSensitive: false).firstMatch(text);
  if (m == null) return null;
  // Trailing punctuation is usually the sentence, not the link.
  return m.group(0)!.replaceFirst(RegExp(r'[.,;:!?)\]]+$'), '');
}

/// A message sent with a transfer: the text, selectable, with Copy and (when
/// it holds a link) Open link.
class MessageCard extends StatelessWidget {
  const MessageCard({super.key, required this.text, this.maxHeight = 220, this.actions = true});

  final String text;
  final double maxHeight;

  /// Copy and Open link; off while the message is still only offered.
  final bool actions;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final link = firstLink(text);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: BoxDecoration(
        color: q.surfaceAlt,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: q.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.notes_rounded, size: 18, color: Color(0xFF6366F1)),
              const SizedBox(width: 6),
              Text(tr.messageTitle, style: AppText.small.copyWith(fontWeight: FontWeight.w700, color: q.ink)),
            ],
          ),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: SingleChildScrollView(
              child: SelectableText(
                text,
                style: AppText.body.copyWith(color: q.ink, fontFeatures: messageFontFeatures),
              ),
            ),
          ),
          if (actions) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: text));
                    if (context.mounted) showSnack(context, tr.messageCopied);
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: Text(tr.copy),
                ),
                if (link != null)
                  TextButton.icon(
                    onPressed: () async {
                      final ok = await sl<PlatformBridge>().openUrl(link);
                      if (!ok && context.mounted) showSnack(context, tr.noAppForLink);
                    },
                    icon: const Icon(Icons.open_in_new_rounded, size: 18, color: AppColors.primary),
                    label: Text(tr.openLink),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
