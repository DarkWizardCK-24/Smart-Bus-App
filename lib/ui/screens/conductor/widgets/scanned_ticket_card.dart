import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/conductor.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/widgets/app_card.dart';
import 'package:smartbus/ui/widgets/info_row.dart';
import 'package:smartbus/ui/widgets/status_pill.dart';

/// Ticket details returned with a scan.
class ScannedTicketCard extends StatelessWidget {
  const ScannedTicketCard({super.key, required this.ticket, required this.scannedAt});
  final ScannedTicket ticket;
  final DateTime? scannedAt;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: Text(ticket.ticketNumber, style: t.titleLarge?.copyWith(letterSpacing: 1))),
          if (ticket.busNumber != null) StatusPill(ticket.busNumber!, tone: PillTone.info, dense: true),
        ]),
        const SizedBox(height: Space.xs),
        Text('${ticket.boarding ?? '—'} → ${ticket.destination ?? '—'}', style: t.titleSmall),
        const SizedBox(height: Space.xs),
        Row(children: [
          _Big('${ticket.passengers.adult}', 'Adult'),
          _Big('${ticket.passengers.kids}', 'Kids'),
          _Big('${ticket.passengers.ladies}', 'Ladies'),
          _Big('${ticket.totalPassengers}', 'Total', strong: true),
        ]),
        const SizedBox(height: Space.xs),
        if (ticket.boardingTime != null)
          InfoRow('Boarding', '${Fmt.time(ticket.boardingTime)}, ${Fmt.serviceDate(ticket.serviceDate)}'),
        if (ticket.bookingRef != null) InfoRow('Booking', ticket.bookingRef!),
        InfoRow('Scanned', Fmt.dateTime(scannedAt)),
      ]),
    );
  }
}

class _Big extends StatelessWidget {
  const _Big(this.value, this.label, {this.strong = false});
  final String value;
  final String label;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: strong ? AppColors.softBlue : AppColors.blueGrey,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(children: [
          Text(value, style: t.headlineSmall?.copyWith(color: strong ? AppColors.navy : null)),
          Text(label, style: t.bodySmall),
        ]),
      ),
    );
  }
}
