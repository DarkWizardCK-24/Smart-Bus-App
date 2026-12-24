import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/ticket.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/widgets/app_card.dart';

class TicketActions extends StatelessWidget {
  const TicketActions({super.key, required this.ticket, required this.downloading, required this.onPdf, required this.onShare});
  final Ticket ticket;
  final bool downloading;
  final VoidCallback onPdf;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final b = ticket.booking;
    Widget action(IconData icon, String label, VoidCallback? onTap, {bool loading = false}) => Expanded(
          child: AppCard(
            onTap: onTap,
            padding: const EdgeInsets.symmetric(vertical: Space.xs),
            child: Column(children: [
              loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.4))
                  : Icon(icon, size: 20, color: AppColors.royal),
              const SizedBox(height: 2),
              Text(label, style: Theme.of(context).textTheme.labelSmall, textAlign: TextAlign.center),
            ]),
          ),
        );
    return Row(children: [
      action(Icons.picture_as_pdf_outlined, 'PDF', downloading ? null : onPdf, loading: downloading),
      const SizedBox(width: Space.xs),
      action(Icons.share_outlined, 'Share', onShare),
      const SizedBox(width: Space.xs),
      action(Icons.map_outlined, 'Route', b == null
          ? null
          : () => context.push(Routes.trip(b.tripId,
              boarding: b.boarding.routeStopId, destination: b.destination.routeStopId, view: true))),
      const SizedBox(width: Space.xs),
      action(Icons.receipt_long_outlined, 'Booking',
          b == null ? null : () => context.push(Routes.booking(b.id))),
    ]);
  }
}
