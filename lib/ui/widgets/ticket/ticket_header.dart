import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/ticket.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/widgets/brand_logo.dart';
import 'package:smartbus/ui/widgets/status_pill.dart';
import 'package:smartbus/ui/widgets/status_tones.dart';

class TicketHeader extends StatelessWidget {
  const TicketHeader({super.key, required this.ticket});
  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final white = t.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.85));
    return Container(
      decoration: const BoxDecoration(gradient: AppGradients.ticketHeader),
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const BrandLogo(height: 22, white: true),
              const Spacer(),
              _HeaderPill(status: ticket.status),
            ],
          ),
          const SizedBox(height: Space.xs),
          Text('BUS JOURNEY TICKET',
              style: white?.copyWith(
                  letterSpacing: 2, fontWeight: FontWeight.w700, fontSize: 10.5)),
          const SizedBox(height: 2),
          SelectableText(
            ticket.ticketNumber,
            style: t.headlineSmall?.copyWith(
                color: Colors.white, letterSpacing: 1.5, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _HeaderPill extends StatelessWidget {
  const _HeaderPill({required this.status});
  final TicketStatus status;

  @override
  Widget build(BuildContext context) {
    final (_, fg) = StatusPill.colors(ticketTone(status));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(status.label,
            style: TextStyle(
                fontFamily: Fonts.body,
                fontWeight: FontWeight.w800,
                fontSize: 11.5,
                color: fg)),
      ]),
    );
  }
}
