import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/booking.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/widgets/app_card.dart';
import 'package:smartbus/ui/widgets/info_row.dart';

/// Final passengers and fare breakdown before payment.
class FareSummaryCard extends StatelessWidget {
  const FareSummaryCard({super.key, required this.quote});
  final FareQuote quote;

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Passengers & fare', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: Space.xs),
          for (final l in quote.lines)
            InfoRow(
              '${passengerCategoryLabel(l.category)} × ${l.quantity} @ ${Fmt.money(l.unitFarePaise)}',
              Fmt.money(l.subtotalPaise),
            ),
          InfoRow('Total passengers', '${quote.totalPassengers}'),
          const Divider(height: Space.lg),
          InfoRow('Total payable', Fmt.money(quote.totalPaise), bold: true, valueColor: AppColors.navy),
        ]),
      );
}
