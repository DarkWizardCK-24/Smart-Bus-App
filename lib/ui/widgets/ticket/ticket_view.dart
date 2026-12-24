import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/ticket.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/widgets/perforated_divider.dart';
import 'package:smartbus/ui/widgets/ticket/ticket_footer.dart';
import 'package:smartbus/ui/widgets/ticket/ticket_half.dart';
import 'package:smartbus/ui/widgets/ticket/ticket_header.dart';
import 'package:smartbus/ui/widgets/ticket/ticket_journey_body.dart';
import 'package:smartbus/ui/widgets/ticket/ticket_state_section.dart';

/// A premium, ticket-shaped rendering of a [Ticket].
///
/// A QR code is rendered **only** when the ticket is active and carries a
/// payload. Used tickets show the verified state instead.
class TicketView extends StatelessWidget {
  const TicketView({super.key, required this.ticket, this.supportPhone});

  final Ticket ticket;
  final String? supportPhone;

  @override
  Widget build(BuildContext context) {
    final b = ticket.booking;
    return Column(
      children: [
        TicketHalf(
          notchBottom: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TicketHeader(ticket: ticket),
              if (b != null) TicketJourneyBody(booking: b),
              const SizedBox(height: Space.md),
              const PerforatedDivider(height: 2, inset: 22),
            ],
          ),
        ),
        TicketHalf(
          notchTop: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: Space.md),
              TicketStateSection(ticket: ticket),
              TicketFooter(ticket: ticket, supportPhone: supportPhone),
            ],
          ),
        ),
      ],
    );
  }
}
