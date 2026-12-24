import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/booking.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/widgets/app_card.dart';
import 'package:smartbus/ui/widgets/info_row.dart';
import 'package:smartbus/ui/widgets/status_pill.dart';
import 'package:smartbus/ui/widgets/status_tones.dart';

/// Journey, bus and booking dates.
class BookingSummaryCard extends StatelessWidget {
  const BookingSummaryCard({super.key, required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final b = booking;
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Text('Booking ${b.bookingRef}', style: Theme.of(context).textTheme.titleMedium),
          ),
          StatusPill(bookingStatusLabel(b.status), tone: bookingTone(b.status), dense: true),
        ]),
        const SizedBox(height: Space.sm),
        InfoRow('Journey', '${b.boarding.name} → ${b.destination.name}'),
        InfoRow('Date', Fmt.serviceDate(b.serviceDate)),
        InfoRow('Departure', Fmt.time12(b.boarding.time)),
        InfoRow('Arrival', Fmt.time12(b.destination.time)),
        InfoRow('Bus', '${b.bus.busNumber} · ${b.bus.isAc ? 'AC' : 'Non-AC'}'),
        if (b.bus.operator != null) InfoRow('Operator', b.bus.operator!.name),
        InfoRow('Distance', Fmt.distance(b.distanceM)),
        InfoRow('Booked on', Fmt.dateTime(b.createdAt)),
        if (b.confirmedAt != null) InfoRow('Confirmed', Fmt.dateTime(b.confirmedAt)),
        if (b.cancelledAt != null) InfoRow('Cancelled', Fmt.dateTime(b.cancelledAt)),
        if (b.cancelReason != null) InfoRow('Reason', b.cancelReason!),
      ]),
    );
  }
}
