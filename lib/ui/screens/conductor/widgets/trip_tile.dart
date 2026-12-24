import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/trip.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/widgets/status_pill.dart';
import 'package:smartbus/ui/widgets/status_tones.dart';

class TripTile extends StatelessWidget {
  const TripTile({super.key, required this.trip});
  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = trip.counts;
    return ListTile(
      onTap: () => context.push(Routes.trip(trip.id, view: true)),
      leading: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(Fmt.time(trip.departureAt), style: t.titleSmall),
        Text(trip.bus.busNumber.split('-').last, style: t.bodySmall),
      ]),
      title: Text(trip.route.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.titleSmall),
      subtitle: Text(c == null ? trip.bus.busNumber : '${c.passengers} booked · ${c.validated} validated'),
      trailing: StatusPill(tripStatusLabel(trip.status), tone: tripTone(trip.status), dense: true),
    );
  }
}
