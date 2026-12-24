import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/trip.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/widgets/status_pill.dart';
import 'package:smartbus/ui/widgets/status_tones.dart';

class BusTripRow extends StatelessWidget {
  const BusTripRow({super.key, required this.trip});
  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final live = trip.tracking?.isLive ?? false;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => context.push(Routes.trip(trip.id)),
      child: Container(
        margin: const EdgeInsets.only(bottom: Space.xs),
        padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xs),
        decoration: BoxDecoration(color: AppColors.blueGrey, borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(Fmt.time(trip.departureAt), style: t.titleMedium),
            Text(Fmt.time(trip.arrivalAt), style: t.bodySmall),
          ]),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(trip.route.name, style: t.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Wrap(spacing: 6, runSpacing: 4, children: [
                if (live) const StatusPill('Live', dense: true, tone: PillTone.success, icon: Icons.sensors_rounded),
                ...tripStatusPills(trip.status, trip.delayMinutes, dense: true),
                if (trip.isScheduled && trip.delayMinutes == 0)
                  const StatusPill('Scheduled', dense: true, tone: PillTone.neutral),
              ]),
            ]),
          ),
          const Icon(Icons.map_outlined, size: 20, color: AppColors.royal),
        ]),
      ),
    );
  }
}
