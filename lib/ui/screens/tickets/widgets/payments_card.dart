import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/booking.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/screens/tickets/widgets/payment_tile.dart';
import 'package:smartbus/ui/widgets/app_card.dart';

class PaymentsCard extends StatelessWidget {
  const PaymentsCard({super.key, required this.payments});
  final List<PaymentRecord> payments;

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Payments', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: Space.xs),
          for (final p in payments) PaymentTile(p),
        ]),
      );
}
