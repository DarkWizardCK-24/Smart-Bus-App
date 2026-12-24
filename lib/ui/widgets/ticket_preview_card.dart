import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/ticket.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/animations/pressable_scale.dart';
import 'package:smartbus/ui/widgets/journey_times.dart';
import 'package:smartbus/ui/widgets/perforated_divider.dart';
import 'package:smartbus/ui/widgets/status_pill.dart';
import 'package:smartbus/ui/widgets/status_tones.dart';

/// Ticket stub for lists. [highlight] prints it on night blue, for the next trip.
class TicketPreviewCard extends StatelessWidget {
  const TicketPreviewCard({super.key, required this.ticket, this.onTap, this.highlight = false});
  final Ticket ticket;
  final VoidCallback? onTap;
  final bool highlight;

  static const _notch = 8.0;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final b = ticket.booking;
    final main = highlight ? Colors.white : AppColors.night;
    final muted = highlight ? AppColors.softBlue : AppColors.textSecondary;
    final small = t.bodySmall?.copyWith(color: muted);

    final top = Padding(
      padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.md, Space.sm),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Text(
              b == null ? ticket.ticketNumber : Fmt.serviceDate(b.serviceDate),
              style: t.titleMedium?.copyWith(color: main),
            ),
          ),
          StatusPill(ticket.status.label, tone: ticketTone(ticket.status), dense: true),
        ]),
        if (b != null) ...[
          const SizedBox(height: Space.xs),
          JourneyTimes(
            fromName: b.boarding.name,
            toName: b.destination.name,
            departAt: b.boarding.time,
            arriveAt: b.destination.time,
            onDark: highlight,
          ),
        ],
      ]),
    );

    final stub = b == null
        ? null
        : Padding(
            padding: const EdgeInsets.fromLTRB(Space.md, 8, Space.md, Space.sm),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    '${b.bus.busNumber}  ${b.bus.isAc ? 'AC' : 'Non-AC'}',
                    style: t.titleSmall?.copyWith(color: main),
                  ),
                  Text(
                    '${ticket.ticketNumber}, ${Fmt.plural(b.totalPassengers, 'passenger')}',
                    style: small,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ]),
              ),
              Text(
                Fmt.money(b.totalPaise),
                style: t.titleLarge?.copyWith(color: highlight ? AppColors.marigold : AppColors.night),
              ),
            ]),
          );

    final decoration = highlight
        ? const BoxDecoration(gradient: AppGradients.night)
        : const BoxDecoration(color: AppColors.white);
    final card = Semantics(
      button: onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          // The shadow sits behind the clip, so the notches stay clean.
          decoration: BoxDecoration(borderRadius: Radii.cardLg, boxShadow: Shadows.card),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            ClipPath(
              clipper: TicketEdgeClipper(notchBottom: stub != null, radius: _notch, corner: 18),
              child: DecoratedBox(decoration: decoration, child: top),
            ),
            if (stub != null)
              ClipPath(
                clipper: const TicketEdgeClipper(notchTop: true, radius: _notch, corner: 18),
                child: DecoratedBox(
                  decoration: decoration,
                  child: Stack(children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: -1,
                      child: PerforatedDivider(
                        height: 2,
                        inset: 16,
                        color: highlight ? Colors.white24 : AppColors.border,
                      ),
                    ),
                    stub,
                  ]),
                ),
              ),
          ]),
        ),
      ),
    );
    return onTap == null ? card : PressableScale(scale: 0.98, child: card);
  }
}
