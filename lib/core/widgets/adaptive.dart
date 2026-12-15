import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Tablets and unfolded foldables: pages sit in a phone-width column instead
/// of stretching, and the main tabs move to a side rail.
const double kTabletWidth = 600;

/// Wide enough for Home and History side by side.
const double kTwoPaneWidth = 1000;

/// Widest a page is drawn on a tablet.
const double kPageMaxWidth = 600;

bool isTablet(BuildContext context) => MediaQuery.sizeOf(context).width >= kTabletWidth;

/// On a tablet, centres [child] in a column [maxWidth] wide and tells it the
/// screen is that wide, so layouts sized for phones keep their proportions.
/// On a phone it returns [child] as it is.
class PageFrame extends StatelessWidget {
  const PageFrame({super.key, required this.child, this.maxWidth = kPageMaxWidth});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    if (mq.size.width < kTabletWidth) return child;
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth <= maxWidth) return child;
        return ColoredBox(
          color: context.q.surfaceAlt,
          child: Center(
            child: Container(
              width: maxWidth,
              decoration: BoxDecoration(
                border: Border.symmetric(vertical: BorderSide(color: context.q.border)),
              ),
              child: ClipRect(
                child: MediaQuery(
                  data: mq.copyWith(size: Size(maxWidth, box.maxHeight.isFinite ? box.maxHeight : mq.size.height)),
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
