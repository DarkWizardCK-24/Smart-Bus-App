import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/widgets/app_media.dart';

/// The time of day decides how the sky and hills are lit.
enum SkyPhase {
  dawn(
    sky: [Color(0xFF1B3B82), Color(0xFF4B74D1), Color(0xFFFFC48C)],
    hills: [Color(0xFF6F8FD8), Color(0xFF3C62B5), Color(0xFF1C3F86)],
  ),
  day(
    sky: [Color(0xFF1746B0), Color(0xFF2F6FE8), Color(0xFFB9DCFF)],
    hills: [Color(0xFF7FAEF2), Color(0xFF3F78D8), Color(0xFF1B4C9E)],
  ),
  dusk(
    sky: [Color(0xFF172A66), Color(0xFF5B4B9E), Color(0xFFFF9F66)],
    hills: [Color(0xFF7A62AE), Color(0xFF45458F), Color(0xFF1D2C66)],
  ),
  night(
    sky: [Color(0xFF081A3E), Color(0xFF12306B), Color(0xFF3358A0)],
    hills: [Color(0xFF274A8C), Color(0xFF193870), Color(0xFF0D2450)],
  );

  const SkyPhase({required this.sky, required this.hills});
  final List<Color> sky;

  /// Far, middle and near range.
  final List<Color> hills;

  static SkyPhase now() => forHour(Fmt.toIst(DateTime.now()).hour);

  static SkyPhase forHour(int hour) => switch (hour) {
        >= 5 && < 9 => SkyPhase.dawn,
        >= 9 && < 17 => SkyPhase.day,
        >= 17 && < 20 => SkyPhase.dusk,
        _ => SkyPhase.night,
      };
}

/// The SmartBus signature: a coach on a hill road, under the current sky.
///
/// The bus drives in once when the scene first appears. [child] is laid out on
/// top and decides the size; [roadInset] lifts the road above whatever overlaps
/// the bottom edge.
class GhatScene extends StatefulWidget {
  const GhatScene({
    super.key,
    this.child,
    this.phase,
    this.roadInset = 0,
    this.busWidth = 92,
    this.showBus = true,
    this.borderRadius = BorderRadius.zero,
  });

  final Widget? child;
  final SkyPhase? phase;
  final double roadInset;
  final double busWidth;
  final bool showBus;
  final BorderRadius borderRadius;

  static const roadHeight = 22.0;

  @override
  State<GhatScene> createState() => _GhatSceneState();
}

class _GhatSceneState extends State<GhatScene> with SingleTickerProviderStateMixin {
  late final AnimationController _drive =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
  late final CurvedAnimation _curve = CurvedAnimation(parent: _drive, curve: Curves.easeOutCubic);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _drive.value = 1;
    } else {
      _drive.forward();
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _drive.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final phase = widget.phase ?? SkyPhase.now();
    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(painter: _ScenePainter(phase, widget.roadInset)),
            ),
          ),
          if (widget.showBus)
            Positioned.fill(
              child: ExcludeSemantics(
                child: LayoutBuilder(
                  builder: (context, box) => AnimatedBuilder(
                    animation: _curve,
                    builder: (_, child) {
                      final end = box.maxWidth - widget.busWidth - Space.lg;
                      final x = -widget.busWidth + (end + widget.busWidth) * _curve.value;
                      return Stack(children: [
                        Positioned(
                          left: x,
                          bottom: widget.roadInset + GhatScene.roadHeight * 0.38,
                          child: child!,
                        ),
                      ]);
                    },
                    child: AppSvg(AppAssets.busSideAc, width: widget.busWidth),
                  ),
                ),
              ),
            ),
          ?widget.child,
        ],
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter(this.phase, this.roadInset);
  final SkyPhase phase;
  final double roadInset;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final ground = size.height - roadInset;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: phase.sky,
          stops: const [0, 0.55, 1],
        ).createShader(Rect.fromLTWH(0, 0, w, ground)),
    );
    _light(canvas, w, ground);

    final road = ground - GhatScene.roadHeight;
    // Flat-topped ranges, like the Sahyadri plateaus.
    _range(canvas, w, road, 62, phase.hills[0], const [0.15, 0.5, 0.52, 0.95, 1, 0.7, 0.45, 0.8, 0.82, 0.4]);
    _range(canvas, w, road, 40, phase.hills[1], const [0.7, 0.95, 0.96, 0.5, 0.3, 0.6, 0.9, 0.92, 0.55, 0.65]);
    _range(canvas, w, road, 20, phase.hills[2], const [0.5, 0.35, 0.7, 0.9, 0.75, 0.4, 0.5, 0.8, 0.95, 0.6]);

    canvas.drawRect(
      Rect.fromLTRB(0, road, w, size.height),
      Paint()..color = AppColors.night,
    );
    final dash = Paint()
      ..color = AppColors.marigold
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final y = road + GhatScene.roadHeight * 0.72;
    for (var x = 6.0; x < w; x += 26) {
      canvas.drawLine(Offset(x, y), Offset(x + 12, y), dash);
    }
  }

  void _light(Canvas canvas, double w, double ground) {
    if (phase == SkyPhase.night) {
      final star = Paint()..color = Colors.white.withValues(alpha: 0.7);
      final rnd = math.Random(7);
      for (var i = 0; i < 26; i++) {
        canvas.drawCircle(
          Offset(rnd.nextDouble() * w, rnd.nextDouble() * ground * 0.55),
          0.5 + rnd.nextDouble() * 0.8,
          star,
        );
      }
    }
    // Low and between the greeting and the bus, half behind the far range.
    final centre = Offset(w * 0.6, ground - GhatScene.roadHeight - 42);
    final color = switch (phase) {
      SkyPhase.night => const Color(0xFFF1F5FF),
      SkyPhase.day => const Color(0xFFFFE9A8),
      _ => const Color(0xFFFFD98A),
    };
    canvas
      ..drawCircle(centre, 28, Paint()..color = color.withValues(alpha: 0.14))
      ..drawCircle(centre, 20, Paint()..color = color.withValues(alpha: 0.2))
      ..drawCircle(centre, 13, Paint()..color = color);
  }

  void _range(Canvas canvas, double w, double base, double height, Color color, List<double> tops) {
    final path = Path()..moveTo(0, base + 1);
    final step = w / (tops.length - 1);
    path.lineTo(0, base - height * tops.first);
    for (var i = 0; i < tops.length - 1; i++) {
      final a = Offset(i * step, base - height * tops[i]);
      final b = Offset((i + 1) * step, base - height * tops[i + 1]);
      final mid = (a.dx + b.dx) / 2;
      path.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
    }
    path
      ..lineTo(w, base + 1)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.phase != phase || old.roadInset != roadInset;
}
