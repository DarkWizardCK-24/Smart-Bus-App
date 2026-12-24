import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/booking.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/widgets/app_card.dart';
import 'package:smartbus/ui/widgets/info_row.dart';

class BookingFareCard extends StatelessWidget {
  const BookingFareCard({super.key, required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Fare', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: Space.xs),
          for (final l in booking.passengers)
            InfoRow('${passengerCategoryLabel(l.category)} × ${l.quantity} @ ${Fmt.money(l.unitFarePaise)}',
                Fmt.money(l.subtotalPaise)),
          const Divider(height: Space.lg),
          InfoRow('Total (${booking.totalPassengers} passengers)', Fmt.money(booking.totalPaise), bold: true),
        ]),
      );
}
