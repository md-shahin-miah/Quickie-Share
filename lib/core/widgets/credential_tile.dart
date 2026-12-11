import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/transfer/presentation/widgets/message_card.dart' show messageFontFeatures;
import '../l10n/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// A Wi-Fi name or password in large type, selectable and copyable, for
/// joining by hand.
class CredentialTile extends StatelessWidget {
  const CredentialTile({super.key, required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(
        color: q.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: q.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppText.tiny.copyWith(color: q.muted)),
                SelectableText(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: q.ink,
                    letterSpacing: 0.5,
                    fontFeatures: messageFontFeatures,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: tr.copy,
            icon: const Icon(Icons.copy_rounded, size: 20),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: value));
              if (context.mounted) showSnack(context, tr.copiedValue(label));
            },
          ),
        ],
      ),
    );
  }
}
