import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';

/// Clips one half of a ticket: rounded outer corners and semicircle
/// notches where the halves meet ([notchTop] / [notchBottom]).
class TicketEdgeClipper extends CustomClipper<Path> {
  const TicketEdgeClipper({
    this.notchTop = false,
    this.notchBottom = false,
    this.radius = 13,
    this.corner = 20,
  });
  final bool notchTop;
  final bool notchBottom;
  final double radius;
  final double corner;

  @override
  Path getClip(Size size) {
    final top = notchTop ? Radius.zero : Radius.circular(corner);
    final bottom = notchBottom ? Radius.zero : Radius.circular(corner);
    final body = Path()
      ..addRRect(RRect.fromRectAndCorners(Offset.zero & size,
          topLeft: top, topRight: top, bottomLeft: bottom, bottomRight: bottom));
    final notches = Path();
    if (notchTop) {
      notches
        ..addOval(Rect.fromCircle(center: Offset.zero, radius: radius))
        ..addOval(Rect.fromCircle(center: Offset(size.width, 0), radius: radius));
    }
    if (notchBottom) {
      notches
        ..addOval(Rect.fromCircle(center: Offset(0, size.height), radius: radius))
        ..addOval(Rect.fromCircle(
            center: Offset(size.width, size.height), radius: radius));
    }
    return Path.combine(PathOperation.difference, body, notches);
  }

  @override
  bool shouldReclip(TicketEdgeClipper old) =>
      old.notchTop != notchTop ||
      old.notchBottom != notchBottom ||
      old.radius != radius ||
      old.corner != corner;
}

/// Dashed tear line drawn between the notches.
class PerforatedDivider extends StatelessWidget {
  const PerforatedDivider({super.key, this.height = 28, this.inset = 20, this.color = AppColors.border});
  final double height;
  final double inset;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        child: CustomPaint(painter: _DashPainter(inset: inset, color: color)),
      );
}

class _DashPainter extends CustomPainter {
  _DashPainter({required this.inset, required this.color});
  final double inset;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    const dash = 7.0;
    const gap = 6.0;
    final y = size.height / 2;
    var x = inset;
    while (x < size.width - inset) {
      canvas.drawLine(Offset(x, y), Offset((x + dash).clamp(0, size.width - inset), y), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.inset != inset || old.color != color;
}
