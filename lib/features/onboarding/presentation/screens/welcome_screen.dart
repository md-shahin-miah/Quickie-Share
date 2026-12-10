import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/pill_button.dart';
import '../../../../core/widgets/quickie_logo.dart';
import '../widgets/language_pill.dart';

/// 1.1 Welcome: value promise, language picker, one button.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        child: Stack(
          children: [
            Positioned(
              top: -80,
              right: -90,
              child: _Blob(size: 280, alpha: 0.08),
            ),
            Positioned(
              bottom: 120,
              left: -110,
              child: _Blob(size: 240, alpha: 0.06),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const _Logo(),
                        const SizedBox(width: 10),
                        const Text(
                          'Quickie',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Spacer(),
                        const LanguagePill(),
                      ],
                    ),
                    const Expanded(child: Center(child: _Illustration())),
                    const Text(
                      'Share files in a flash',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Send photos, videos and big files to phones nearby. No internet or mobile data needed.',
                      style: AppText.body.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Row(
                      children: [
                        _Feature(icon: Icons.bolt_rounded, label: 'Super fast'),
                        SizedBox(width: 10),
                        _Feature(icon: Icons.wifi_off_rounded, label: 'No internet'),
                        SizedBox(width: 10),
                        _Feature(icon: Icons.block_rounded, label: 'No ads'),
                      ],
                    ),
                    const SizedBox(height: 28),
                    PillButton(
                      label: 'Get started',
                      style: PillStyle.white,
                      trailingIcon: Icons.arrow_forward_rounded,
                      onPressed: () => context.push(Routes.permissions),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        'Free forever · No sign-up needed',
                        style: AppText.small.copyWith(
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.alpha});
  final double size;
  final double alpha;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: alpha),
    ),
  );
}

class _Logo extends StatelessWidget {
  const _Logo();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(2),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
    ),
    child: const QuickieLogo(size: 38),
  );
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.primary, size: 18),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Two phones with files flying between them.
class _Illustration extends StatelessWidget {
  const _Illustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      height: 200,
      child: Stack(
        children: [
          Positioned(
            left: 10,
            top: 30,
            child: _Phone(
              width: 104,
              height: 150,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppColors.blueTint,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.landscape_rounded, color: Color(0xFF8DB3F7), size: 30),
                  ),
                  const SizedBox(height: 10),
                  _line(70),
                  const SizedBox(height: 6),
                  _line(46),
                  const Spacer(),
                  Container(
                    height: 18,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 10,
            top: 0,
            child: _Phone(
              width: 92,
              height: 136,
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.green, width: 5),
                    ),
                    child: const Icon(Icons.check_rounded, color: AppColors.green, size: 28),
                  ),
                  const SizedBox(height: 14),
                  _line(56),
                  const SizedBox(height: 6),
                  _line(38),
                ],
              ),
            ),
          ),
          const Positioned(left: 112, top: 48, child: _Chip(Icons.show_chart_rounded, AppColors.green)),
          const Positioned(left: 136, top: 20, child: _Chip(Icons.play_arrow_rounded, Color(0xFFEF4565))),
          const Positioned(left: 150, top: 56, child: _Chip(Icons.music_note_rounded, AppColors.purple, small: true)),
        ],
      ),
    );
  }

  static Widget _line(double w) => Container(
    width: w,
    height: 6,
    decoration: BoxDecoration(
      color: const Color(0xFFE5E7EB),
      borderRadius: BorderRadius.circular(3),
    ),
  );
}

class _Phone extends StatelessWidget {
  const _Phone({required this.width, required this.height, required this.child});
  final double width;
  final double height;
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.15),
          blurRadius: 24,
          offset: const Offset(0, 12),
        ),
      ],
    ),
    child: child,
  );
}

class _Chip extends StatelessWidget {
  const _Chip(this.icon, this.color, {this.small = false});
  final IconData icon;
  final Color color;
  final bool small;
  @override
  Widget build(BuildContext context) {
    final s = small ? 20.0 : 24.0;
    return Container(
      width: s,
      height: s,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
      child: Icon(icon, color: Colors.white, size: s * 0.7),
    );
  }
}
