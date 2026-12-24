import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/trip.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/screens/bus/widgets/bus_trip_row.dart';
import 'package:smartbus/ui/widgets/app_card.dart';
import 'package:smartbus/ui/widgets/bus_illustration.dart';
import 'package:smartbus/ui/widgets/status_pill.dart';

class BusTripsCard extends StatelessWidget {
  const BusTripsCard({super.key, required this.item});
  final BusWithTrips item;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final bus = item.bus;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              BusIllustration(isAc: bus.isAc, width: 72),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(bus.busNumber, style: t.titleLarge),
                  if (bus.name != null) Text(bus.name!, style: t.bodyMedium),
                  Text(bus.operator?.name ?? '', style: t.bodySmall),
                  const SizedBox(height: 4),
                  Wrap(spacing: 6, children: [
                    StatusPill(bus.categoryLabel, dense: true, tone: bus.isAc ? PillTone.info : PillTone.neutral),
                    if (bus.capacity != null) StatusPill('${bus.capacity} seats', dense: true, tone: PillTone.neutral),
                  ]),
                ]),
              ),
            ]),
            if (bus.amenities.isNotEmpty) ...[
              const SizedBox(height: Space.sm),
              Text(bus.amenities.join(' · '), style: t.bodySmall),
            ],
            const SizedBox(height: Space.sm),
            const Divider(),
            const SizedBox(height: Space.xs),
            Text('Trips on ${Fmt.serviceDate(item.serviceDate)}', style: t.titleSmall),
            const SizedBox(height: Space.xs),
            if (item.trips.isEmpty)
              Text('No trips on this date.', style: t.bodySmall)
            else
              for (final trip in item.trips) BusTripRow(trip: trip),
          ],
        ),
      ),
    );
  }
}
