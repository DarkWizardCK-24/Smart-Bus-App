import 'package:material_ui/material_ui.dart';

/// Fades and slides [child] in once, when it is first built.
///
/// Give siblings an increasing [index] for a staggered entrance. Items past
/// [maxAnimatedIndex] appear immediately, so long lists stay calm while
/// scrolling. Nothing moves when the system asks for reduced motion.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.index = 0,
    this.offset = const Offset(0, 24),
    this.duration = const Duration(milliseconds: 380),
  });

  static const step = Duration(milliseconds: 60);
  static const maxAnimatedIndex = 7;

  final Widget child;
  final int index;

  /// Starting distance from the final position, in logical pixels.
  final Offset offset;
  final Duration duration;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn> with SingleTickerProviderStateMixin {
  // The stagger delay is part of the controller, so no timers can outlive us.
  late final Duration _delay = FadeSlideIn.step * widget.index.clamp(0, FadeSlideIn.maxAnimatedIndex);
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: _delay + widget.duration);
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      _delay.inMicroseconds / (_delay + widget.duration).inMicroseconds,
      1,
      curve: Curves.easeOutCubic,
    ),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.index > FadeSlideIn.maxAnimatedIndex || MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _curve,
        child: AnimatedBuilder(
          animation: _curve,
          builder: (_, child) =>
              Transform.translate(offset: widget.offset * (1 - _curve.value), child: child),
          child: widget.child,
        ),
      );
}
