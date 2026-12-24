import 'package:material_ui/material_ui.dart';

/// Smoothly grows to fit [child], and collapses again when it becomes null.
class Reveal extends StatelessWidget {
  const Reveal({super.key, this.child});
  final Widget? child;

  @override
  Widget build(BuildContext context) => AnimatedSize(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: SizedBox(width: double.infinity, child: child),
      );
}
