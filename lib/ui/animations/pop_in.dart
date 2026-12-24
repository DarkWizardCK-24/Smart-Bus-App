import 'package:material_ui/material_ui.dart';

/// Scales [child] up with a small overshoot when it first appears.
class PopIn extends StatelessWidget {
  const PopIn({super.key, required this.child, this.duration = const Duration(milliseconds: 520)});
  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.6, end: 1),
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration,
        curve: Curves.easeOutBack,
        builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
        child: child,
      );
}
