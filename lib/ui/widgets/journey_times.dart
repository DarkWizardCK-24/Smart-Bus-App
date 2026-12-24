import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/widgets/route_line.dart';

/// Departure and arrival with the route line and [middle] between them.
class JourneyTimes extends StatelessWidget {
  const JourneyTimes({
    super.key,
    required this.fromName,
    required this.toName,
    this.departAt,
    this.arriveAt,
    this.middle,
    this.onDark = false,
  });

  final String fromName;
  final String toName;
  final DateTime? departAt;
  final DateTime? arriveAt;
  final String? middle;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final muted = onDark ? AppColors.softBlue : AppColors.textSecondary;
    final line = onDark ? AppColors.sky : AppColors.royal;
    final time = t.headlineMedium?.copyWith(color: onDark ? Colors.white : AppColors.night, height: 1.15);
    Widget name(String v, TextAlign align) => Text(
          v,
          style: t.bodySmall?.copyWith(color: muted),
          textAlign: align,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        );
    return Column(children: [
      Row(children: [
        Text(Fmt.time(departAt), style: time),
        const SizedBox(width: Space.sm),
        Expanded(child: RouteLine(axis: Axis.horizontal, color: line, end: middle == null)),
        if (middle != null) ...[
          const SizedBox(width: Space.xs),
          Text(middle!, style: t.labelMedium?.copyWith(color: muted)),
          const SizedBox(width: Space.xs),
          Expanded(child: RouteLine(axis: Axis.horizontal, color: line, start: false)),
        ],
        const SizedBox(width: Space.sm),
        Text(Fmt.time(arriveAt), style: time),
      ]),
      const SizedBox(height: 2),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: name(fromName, TextAlign.left)),
        const SizedBox(width: Space.lg),
        Expanded(child: name(toName, TextAlign.right)),
      ]),
    ]);
  }
}
