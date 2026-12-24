import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/booking_draft.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/widgets/app_card.dart';
import 'package:smartbus/ui/widgets/bus_illustration.dart';
import 'package:smartbus/ui/widgets/journey_times.dart';

class JourneySummaryCard extends StatelessWidget {
  const JourneySummaryCard({super.key, required this.draft});
  final BookingDraft draft;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            BusIllustration(isAc: draft.bus.isAc, width: 64),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(draft.bus.busNumber, style: t.titleMedium),
                Text(
                  '${draft.bus.operator?.name ?? ''} · ${draft.bus.categoryLabel}',
                  style: t.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(Fmt.serviceDate(draft.serviceDate), style: t.bodySmall?.copyWith(color: AppColors.royal)),
              ]),
            ),
          ]),
          const SizedBox(height: Space.md),
          JourneyTimes(
            fromName: draft.boarding.stop.name,
            toName: draft.destination.stop.name,
            departAt: draft.departAt,
            arriveAt: draft.arriveAt,
            middle: Fmt.distance(draft.destination.distanceM - draft.boarding.distanceM),
          ),
        ],
      ),
    );
  }
}
