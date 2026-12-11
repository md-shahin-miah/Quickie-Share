import 'package:material_ui/material_ui.dart';

import '../../../../core/entities/picked_file.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/pill_button.dart';
import '../../../../core/widgets/q_avatar.dart';
import '../../../files/presentation/widgets/file_thumb.dart';
import '../../domain/entities/pairing.dart';
import 'message_card.dart';

class OfferAnswer {
  const OfferAnswer({required this.accept, this.trust = false});
  final bool accept;
  final bool trust;
}

/// 3.2 Incoming files: who, what, how big, a matching code, accept or decline.
class IncomingOfferSheet extends StatefulWidget {
  const IncomingOfferSheet({
    super.key,
    required this.offer,
    required this.withdrawn,
  });

  final IncomingOffer offer;

  /// Becomes true if the sender gives up; the sheet then closes itself.
  final ValueNotifier<bool> withdrawn;

  @override
  State<IncomingOfferSheet> createState() => _IncomingOfferSheetState();
}

class _IncomingOfferSheetState extends State<IncomingOfferSheet> {
  bool _always = false;

  @override
  void initState() {
    super.initState();
    widget.withdrawn.addListener(_onWithdrawn);
  }

  @override
  void dispose() {
    widget.withdrawn.removeListener(_onWithdrawn);
    super.dispose();
  }

  void _onWithdrawn() {
    if (widget.withdrawn.value && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.offer;
    final q = context.q;
    final names = o.fileNames;
    final shown = names.take(5).toList();
    final more = o.fileCount - shown.length;
    final textOnly = o.fileCount == 0 && o.hasText;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            QAvatar(
              name: o.peerName,
              colorIndex: o.peerColor,
              size: 64,
              ring: true,
            ),
            const SizedBox(height: 12),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: o.peerName,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const TextSpan(text: ' wants to send you'),
                ],
              ),
              style: AppText.body.copyWith(color: q.muted),
            ),
            const SizedBox(height: 4),
            Text(
              textOnly
                  ? 'A message'
                  : '${Fmt.plural(o.fileCount, 'file')} · ${Fmt.bytes(o.totalBytes)}',
              style: AppText.h2,
            ),
            if (o.hasText) ...[
              const SizedBox(height: 12),
              MessageCard(text: o.text!, maxHeight: 140, actions: false),
            ],
            if (!textOnly) const SizedBox(height: 10),
            if (!textOnly)
              Wrap(
                spacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  if (o.photoCount > 0)
                    StatusPill(
                      text: Fmt.plural(o.photoCount, 'photo'),
                      color: AppColors.green,
                      dot: true,
                    ),
                  if (o.videoCount > 0)
                    StatusPill(
                      text: Fmt.plural(o.videoCount, 'video'),
                      color: const Color(0xFFEF4565),
                      dot: true,
                    ),
                  if (o.otherCount > 0)
                    StatusPill(
                      text: Fmt.plural(o.otherCount, 'other file'),
                      color: AppColors.primary,
                      dot: true,
                    ),
                ],
              ),
            if (!textOnly) const SizedBox(height: 14),
            if (!textOnly)
              Row(
                children: [
                  for (var i = 0; i < shown.length; i++) ...[
                    Expanded(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: LayoutBuilder(
                          builder: (c, b) => FileThumb(
                            category: categoryForName(shown[i]),
                            seed: i + 5,
                            size: b.maxWidth,
                            radius: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (more > 0)
                    Expanded(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.ink,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '+$more',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    )
                  else if (shown.isNotEmpty)
                    const Spacer(),
                ],
              ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.blueTint,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Check ${o.peerName}\'s phone shows the same code',
                      style: AppText.small.copyWith(color: AppColors.deep),
                    ),
                  ),
                  Text(
                    o.verificationCode,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                      letterSpacing: 3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => setState(() => _always = !_always),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Checkbox(
                      value: _always,
                      onChanged: (v) => setState(() => _always = v ?? false),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    // Long device names wrap instead of running off the sheet.
                    Expanded(
                      child: Text(
                        'Always accept files from ${o.peerName}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!o.enoughSpace)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Not enough space: ${Fmt.bytes(o.freeBytes ?? 0)} free.',
                  style: AppText.small.copyWith(color: AppColors.red),
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: PillButton(
                    label: 'Decline',
                    style: PillStyle.grey,
                    onPressed: () =>
                        Navigator.of(context)
                            .pop(const OfferAnswer(accept: false)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PillButton(
                    label: 'Accept',
                    onPressed: o.enoughSpace
                        ? () => Navigator.of(context)
                              .pop(OfferAnswer(accept: true, trust: _always))
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (!textOnly)
              Text(
                'Saves to the Quickie folder${o.freeBytes != null ? ' · ${Fmt.bytes(o.freeBytes!)} free' : ''}',
                style: AppText.small.copyWith(color: q.muted),
              ),
          ],
        ),
      ),
    );
  }
}
