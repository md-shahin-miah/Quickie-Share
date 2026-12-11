import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/pill_button.dart';
import '../../../../core/widgets/q_avatar.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../widgets/step_header.dart';
import '../../../../core/l10n/l10n.dart';

/// Profile: a name and a colour friends will see, edited from Settings. Not part
/// of onboarding: until a name is set, other phones see the phone's model.
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key, this.editing = false});
  final bool editing;

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  late final TextEditingController _name;
  late int _color;

  @override
  void initState() {
    super.initState();
    final p = ref.read(profileProvider);
    _name = TextEditingController(text: p.name);
    _color = p.colorIndex;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final name = _name.text.trim();
    await ref
        .read(profileProvider.notifier)
        .update((p) => p.copyWith(name: name, colorIndex: _color));
    if (!mounted) return;
    if (widget.editing) {
      context.pop();
    } else {
      context.push(Routes.permissions);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final model = ref.watch(profileProvider.select((p) => p.deviceModel));
    final name = _name.text.trim();
    return Scaffold(
      backgroundColor: q.surface,
      body: SafeArea(
        child: Column(
          children: [
            StepHeader(
              step: 1,
              of: 2,
              onBack: () => context.pop(),
              showProgress: !widget.editing,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                children: [
                  Text(widget.editing ? tr.editYourProfile : tr.setUpYourProfile, style: AppText.h2),
                  const SizedBox(height: 6),
                  Text(
                    tr.friendsSeeThis,
                    style: AppText.body.copyWith(color: q.muted),
                  ),
                  const SizedBox(height: 28),
                  Center(
                    child: QAvatar(
                      name: name.isEmpty ? '?' : name,
                      colorIndex: _color,
                      size: 104,
                      badge: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: const Icon(Icons.edit_rounded, color: Colors.white, size: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(tr.pickAColour, style: AppText.title),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (var i = 0; i < AppColors.avatarGradients.length; i++)
                        GestureDetector(
                          onTap: () => setState(() => _color = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: i == _color ? AppColors.primary : Colors.transparent,
                                width: 2.5,
                              ),
                            ),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(colors: AppColors.avatar(i)),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  Text(tr.yourName, style: AppText.title),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _name,
                    maxLength: 30,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => name.isEmpty ? null : _continue(),
                    style: AppText.title,
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: tr.yourName,
                      prefixIcon: Icon(Icons.person_outline_rounded, color: q.muted),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: tr.shownAs),
                        TextSpan(
                          text: name.isEmpty ? '…' : name,
                          style: TextStyle(fontWeight: FontWeight.w800, color: q.ink),
                        ),
                        TextSpan(text: ' · $model'),
                      ],
                    ),
                    style: AppText.small.copyWith(color: q.muted),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: PillButton(
                label: widget.editing ? tr.save : tr.continueLabel,
                onPressed: name.isEmpty ? null : _continue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
