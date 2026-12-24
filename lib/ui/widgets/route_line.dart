import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';

/// The route mark used everywhere: open ring (board), dotted road, solid pin (get off).
class RouteLine extends StatelessWidget {
  const RouteLine({super.key, this.axis = Axis.vertical, this.color = AppColors.royal, this.endColor = AppColors.marigold, this.start = true, this.end = true});
  final Axis axis;
  final Color color;
  final Color endColor;

  /// Which ends to draw, so text can sit in the middle of two lines.
  final bool start;
  final bool end;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: axis == Axis.vertical ? const Size(12, double.infinity) : const Size(double.infinity, 12),
        painter: _RoutePainter(axis, color, endColor, start, end),
      );
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter(this.axis, this.color, this.endColor, this.start, this.end);
  final Axis axis;
  final Color color;
  final Color endColor;
  final bool start;
  final bool end;

  @override
  void paint(Canvas canvas, Size size) {
    final vertical = axis == Axis.vertical;
    final length = vertical ? size.height : size.width;
    final cross = (vertical ? size.width : size.height) / 2;
    Offset at(double d) => vertical ? Offset(cross, d) : Offset(d, cross);
    final dot = Paint()..color = color.withValues(alpha: 0.45);
    for (var d = start ? 15.0 : 2.0; d < length - (end ? 13 : 1); d += 6) {
      canvas.drawCircle(at(d), 1.2, dot);
    }
    if (start) {
      final ring = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6;
      canvas.drawCircle(at(6), 4, ring);
    }
    if (end) canvas.drawCircle(at(length - 6), 5.4, Paint()..color = endColor);
  }

  @override
  bool shouldRepaint(_RoutePainter old) =>
      old.axis != axis || old.color != color || old.endColor != endColor || old.start != start || old.end != end;
}
