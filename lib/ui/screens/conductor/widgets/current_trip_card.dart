import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/core/models/trip.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/widgets/app_media.dart';
import 'package:smartbus/ui/widgets/journey_times.dart';
import 'package:smartbus/ui/widgets/status_pill.dart';
import 'package:smartbus/ui/widgets/status_tones.dart';

class CurrentTripCard extends StatelessWidget {
  const CurrentTripCard({super.key, required this.trip, required this.busy, required this.onStart, required this.onComplete});
  final Trip trip;
  final bool busy;
  final void Function(Trip) onStart;
  final void Function(Trip) onComplete;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final white = t.bodySmall?.copyWith(color: AppColors.softBlue);
    final c = trip.counts;
    return Container(
      decoration: BoxDecoration(gradient: AppGradients.night, borderRadius: Radii.cardLg, boxShadow: Shadows.card),
      padding: const EdgeInsets.all(Space.lg),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Text('Current trip', style: t.titleSmall?.copyWith(color: AppColors.marigold)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(Radii.pill)),
            child: Text(tripStatusLabel(trip.status),
                style: t.labelMedium?.copyWith(color: StatusPill.colors(tripTone(trip.status)).$2, fontWeight: FontWeight.w800)),
          ),
        ]),
        const SizedBox(height: Space.xs),
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(trip.bus.busNumber, style: t.headlineSmall?.copyWith(color: Colors.white)),
              Text('${trip.bus.operator?.name ?? ''} · ${trip.bus.categoryLabel}', style: white),
            ]),
          ),
          SizedBox(width: 64, child: AppSvg(trip.bus.isAc ? AppAssets.busSideAc : AppAssets.busSideNonAc, height: 36)),
        ]),
        const SizedBox(height: Space.sm),
        JourneyTimes(
          fromName: trip.route.origin?.name ?? '',
          toName: trip.route.destination?.name ?? '',
          departAt: trip.departureAt,
          arriveAt: trip.arrivalAt,
          onDark: true,
        ),
        const SizedBox(height: Space.xs),
        Text('${trip.route.name} · ${Fmt.serviceDate(trip.serviceDate)}', style: white),
        if (c != null) ...[
          const SizedBox(height: Space.xs),
          Text('${c.bookings} bookings · ${c.passengers} passengers · ${c.validated} validated',
              style: t.bodyMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
        ],
        if (trip.delayMinutes > 0)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: StatusPill('Running ${trip.delayMinutes} min late', tone: PillTone.warning, dense: true),
          ),
        const SizedBox(height: Space.sm),
        Row(children: [
          IconButton.outlined(
            tooltip: 'Route & stops',
            style: IconButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white54),
            ),
            onPressed: () => context.push(Routes.trip(trip.id, view: true)),
            icon: const Icon(Icons.route_outlined, size: 20),
          ),
          const SizedBox(width: Space.sm),
          if (trip.isScheduled)
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.navy),
                onPressed: busy ? null : () => onStart(trip),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Start trip'),
              ),
            )
          else if (trip.isInProgress)
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.success),
                onPressed: busy ? null : () => onComplete(trip),
                icon: const Icon(Icons.flag_rounded),
                label: const Text('Complete trip'),
              ),
            ),
        ]),
      ]),
    );
  }
}
