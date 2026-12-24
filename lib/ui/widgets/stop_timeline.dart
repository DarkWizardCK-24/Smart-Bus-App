import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/catalog.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';

/// Vertical list of route stops with scheduled times.
class StopTimeline extends StatelessWidget {
  const StopTimeline({
    super.key,
    required this.stops,
    this.boardingId,
    this.destinationId,
    this.onTap,
  });

  final List<RouteStop> stops;

  /// Selected stop ids (Stop.id).
  final String? boardingId;
  final String? destinationId;
  final void Function(RouteStop stop)? onTap;

  @override
  Widget build(BuildContext context) {
    final bIdx = stops.indexWhere((s) => s.stop.id == boardingId);
    final dIdx = stops.indexWhere((s) => s.stop.id == destinationId);
    return Column(
      children: [
        for (var i = 0; i < stops.length; i++)
          _StopRow(
            stop: stops[i],
            first: i == 0,
            last: i == stops.length - 1,
            isBoarding: i == bIdx,
            isDestination: i == dIdx,
            inJourney: bIdx >= 0 && dIdx > bIdx && i >= bIdx && i <= dIdx,
            segmentInJourney: bIdx >= 0 && dIdx > bIdx && i >= bIdx && i < dIdx,
            onTap: onTap == null ? null : () => onTap!(stops[i]),
          ),
      ],
    );
  }
}

class _StopRow extends StatelessWidget {
  const _StopRow({
    required this.stop,
    required this.first,
    required this.last,
    required this.isBoarding,
    required this.isDestination,
    required this.inJourney,
    required this.segmentInJourney,
    this.onTap,
  });

  final RouteStop stop;
  final bool first;
  final bool last;
  final bool isBoarding;
  final bool isDestination;
  final bool inJourney;
  final bool segmentInJourney;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final selected = isBoarding || isDestination;
    final dotColor = isBoarding
        ? AppColors.royal
        : isDestination
            ? AppColors.warning
            : first
                ? AppColors.royal
                : last
                    ? AppColors.marigold
                    : AppColors.royal;
    final time = stop.scheduledDeparture ?? stop.scheduledArrival;
    final arrival = stop.scheduledArrival;
    final lineColor = AppColors.softBlue;
    final activeLine = AppColors.royal;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.xs),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 46,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    Fmt.time(time),
                    style: t.titleSmall?.copyWith(
                      color: inJourney ? AppColors.textPrimary : AppColors.textMuted,
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 28,
                child: Column(
                  children: [
                    Container(
                      width: 3,
                      height: 10,
                      color: first
                          ? Colors.transparent
                          : (inJourney && !isBoarding ? activeLine : lineColor),
                    ),
                    Container(
                      width: selected ? 15 : 11,
                      height: selected ? 15 : 11,
                      decoration: BoxDecoration(
                        color: selected ? dotColor : AppColors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: dotColor, width: 3),
                        boxShadow: selected
                            ? [BoxShadow(color: dotColor.withValues(alpha: 0.3), blurRadius: 8)]
                            : null,
                      ),
                    ),
                    Expanded(
                      child: Container(
                        width: 3,
                        color: last
                            ? Colors.transparent
                            : (segmentInJourney ? activeLine : lineColor),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Space.xs),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stop.stop.name,
                        style: t.titleSmall?.copyWith(
                          fontSize: 13.5,
                          color: inJourney || selected
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        [
                          stop.stop.city,
                          Fmt.distance(stop.distanceM),
                          if (arrival != null &&
                              time != null &&
                              arrival != time)
                            'arr ${Fmt.time(arrival)}',
                          if (!stop.boardingAllowed) 'drop-off only',
                          if (!stop.alightingAllowed) 'pick-up only',
                        ].join(' · '),
                        style: t.bodySmall,
                      ),
                      if (selected) ...[
                        const SizedBox(height: 1),
                        Text(
                          isBoarding ? 'Board here' : 'Get off here',
                          style: t.labelSmall?.copyWith(
                            color: dotColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (onTap != null)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textMuted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
