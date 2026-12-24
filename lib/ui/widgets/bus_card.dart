import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/trip.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/widgets/app_card.dart';
import 'package:smartbus/ui/widgets/bus_illustration.dart';
import 'package:smartbus/ui/widgets/journey_times.dart';
import 'package:smartbus/ui/widgets/status_pill.dart';
import 'package:smartbus/ui/widgets/status_tones.dart';

/// Search-result card for one trip.
class BusCard extends StatelessWidget {
  const BusCard({
    super.key,
    required this.result,
    this.onViewRoute,
    this.onViewBus,
    this.onBook,
  });

  final SearchResult result;
  final VoidCallback? onViewRoute;
  final VoidCallback? onViewBus;
  final VoidCallback? onBook;

  @override
  Widget build(BuildContext context) {
    final r = result;
    final t = Theme.of(context).textTheme;
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onViewRoute,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.md, Space.sm),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                BusIllustration(isAc: r.bus.isAc, width: 48),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(
                      r.bus.operator?.name ?? r.route.operator?.name ?? r.bus.busNumber,
                      style: t.titleMedium?.copyWith(color: AppColors.night),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${r.bus.busNumber}, ${r.stopsBetween == 0 ? 'non-stop' : Fmt.plural(r.stopsBetween, 'stop')}',
                      style: t.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ]),
                ),
                const SizedBox(width: Space.xs),
                Text(
                  Fmt.money(r.fareFromPaise),
                  style: t.headlineMedium?.copyWith(color: AppColors.night),
                ),
              ]),
              const SizedBox(height: Space.xs),
              JourneyTimes(
                fromName: r.boarding.stop.name,
                toName: r.destination.stop.name,
                departAt: r.boarding.departureAt,
                arriveAt: r.destination.arrivalAt,
                middle: Fmt.duration(r.durationMinutes),
              ),
              const SizedBox(height: Space.xs),
              Row(children: [
                Expanded(
                  child: Wrap(spacing: 6, runSpacing: 6, children: [
                    StatusPill(r.bus.categoryLabel,
                        dense: true,
                        tone: r.bus.isAc ? PillTone.info : PillTone.neutral,
                        icon: r.bus.isAc ? Icons.ac_unit_rounded : Icons.air_rounded),
                    if (r.tracking?.isLive ?? false)
                      const StatusPill('Live',
                          dense: true, tone: PillTone.success, icon: Icons.sensors_rounded),
                    ...tripStatusPills(r.status, r.delayMinutes, dense: true),
                  ]),
                ),
                _CardAction(icon: Icons.map_outlined, label: 'View route', onPressed: onViewRoute),
                const SizedBox(width: Space.xs),
                _CardAction(icon: Icons.directions_bus_outlined, label: 'View bus', onPressed: onViewBus),
                const SizedBox(width: Space.sm),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.marigold,
                    foregroundColor: AppColors.night,
                    minimumSize: const Size(72, 36),
                  ),
                  onPressed: r.bookable ? onBook : null,
                  child: const Text('Book'),
                ),
              ]),
            ]),
          ),
          if (!r.bookable && r.notBookableReason != null)
            Container(
              margin: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.sm),
              padding: const EdgeInsets.all(Space.xs),
              decoration: BoxDecoration(
                color: AppColors.warningSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(children: [
                const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.warning),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(r.notBookableReason!,
                      style: t.bodySmall?.copyWith(color: AppColors.warning)),
                ),
              ]),
            ),
        ],
      ),
    );
  }
}

/// Small round icon button used in the card corner.
class _CardAction extends StatelessWidget {
  const _CardAction({required this.icon, required this.label, this.onPressed});
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: label,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: AppColors.blueGrey,
          foregroundColor: AppColors.royal,
          fixedSize: const Size.square(36),
          minimumSize: const Size.square(36),
          padding: EdgeInsets.zero,
        ),
        icon: Icon(icon, size: 18),
      );
}
