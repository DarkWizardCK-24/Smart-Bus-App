import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/widgets/content_width.dart';

/// White bar pinned to the bottom of a screen for its main action.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, -2))],
        ),
        child: SafeArea(
          top: false,
          child: ContentWidth(
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm), child: child),
          ),
        ),
      );
}
