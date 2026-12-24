import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/trip.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/widgets/bus_illustration.dart';
import 'package:smartbus/ui/widgets/status_pill.dart';
import 'package:smartbus/ui/widgets/status_tones.dart';

class TripHeader extends StatelessWidget {
  const TripHeader({super.key, required this.trip});
  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.md, Space.xs),
      child: Row(children: [
        BusIllustration(isAc: trip.bus.isAc, width: 56),
        const SizedBox(width: Space.sm),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(trip.route.name, style: t.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
            Text('${trip.bus.operator?.name ?? ''} · ${Fmt.serviceDate(trip.serviceDate)}',
                style: t.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            Wrap(spacing: 6, runSpacing: 4, children: [
              StatusPill(trip.bus.categoryLabel, dense: true, tone: trip.bus.isAc ? PillTone.info : PillTone.neutral),
              ...tripStatusPills(trip.status, trip.delayMinutes, dense: true),
              if (trip.statusNote != null && trip.statusNote!.isNotEmpty)
                StatusPill(trip.statusNote!, dense: true, tone: PillTone.warning),
            ]),
          ]),
        ),
      ]),
    );
  }
}
