import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/ticket.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/widgets/info_row.dart';

class TicketFooter extends StatelessWidget {
  const TicketFooter({super.key, required this.ticket, this.supportPhone});
  final Ticket ticket;
  final String? supportPhone;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final phone = supportPhone ??
        ticket.support?.phone ??
        ticket.booking?.bus.operator?.phone;
    return Container(
      margin: const EdgeInsets.only(top: Space.sm),
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.md),
      decoration: const BoxDecoration(
        gradient: AppGradients.softWhite,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (ticket.booking != null)
            InfoRow('Booking ref', ticket.booking!.bookingRef),
          InfoRow('Booked on', Fmt.dateTime(ticket.createdAt)),
          if (ticket.validFrom != null && ticket.validUntil != null)
            InfoRow('Valid', Fmt.window(ticket.validFrom!, ticket.validUntil!)),
          if (phone != null && phone.isNotEmpty)
            InfoRow('Operator support', phone),
          const SizedBox(height: Space.xs),
          Text(
            'Non-transferable. Carry this ticket for the whole journey.',
            textAlign: TextAlign.center,
            style: t.bodySmall,
          ),
        ],
      ),
    );
  }
}
