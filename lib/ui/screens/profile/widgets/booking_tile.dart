import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/booking.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/widgets/status_pill.dart';
import 'package:smartbus/ui/widgets/status_tones.dart';

class BookingTile extends StatelessWidget {
  const BookingTile(this.b, {super.key});
  final Booking b;

  @override
  Widget build(BuildContext context) {
    final paid = b.payments.where((p) => p.status == 'captured').fold<int>(0, (s, p) => s + p.amountPaise);
    return ListTile(
      onTap: () => context.push(Routes.booking(b.id)),
      title: Text('${b.boarding.name} → ${b.destination.name}', maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${Fmt.serviceDate(b.serviceDate)} · ${b.bookingRef}${paid > 0 ? ' · paid ${Fmt.money(paid)}' : ''}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(Fmt.money(b.totalPaise), style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 2),
          StatusPill(bookingStatusLabel(b.status), tone: bookingTone(b.status), dense: true),
        ],
      ),
    );
  }
}
