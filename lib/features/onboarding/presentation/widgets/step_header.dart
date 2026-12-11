import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/pill_button.dart';
import '../../../../core/l10n/l10n.dart';

/// Back button, progress bar and "1 of 2".
class StepHeader extends StatelessWidget {
  const StepHeader({
    super.key,
    required this.step,
    required this.of,
    required this.onBack,
    this.showProgress = true,
  });

  final int step;
  final int of;
  final VoidCallback onBack;
  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 20, 0),
      child: Row(
        children: [
          CircleIconButton(
            icon: Icons.chevron_left_rounded,
            onTap: onBack,
            color: q.ink,
          ),
          const SizedBox(width: 14),
          if (showProgress) ...[
            Expanded(
              child: QProgressBar(value: step / of, height: 5, background: q.border),
            ),
            const SizedBox(width: 12),
            Text(tr.stepOf(step, of), style: AppText.small.copyWith(color: q.muted)),
          ] else
            const Spacer(),
        ],
      ),
    );
  }
}
