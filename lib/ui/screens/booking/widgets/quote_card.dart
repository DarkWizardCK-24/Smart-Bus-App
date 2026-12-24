import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/booking.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/widgets/app_card.dart';
import 'package:smartbus/ui/widgets/error_notice.dart';
import 'package:smartbus/ui/widgets/info_row.dart';
import 'package:smartbus/ui/widgets/skeletons.dart';

class QuoteCard extends StatelessWidget {
  const QuoteCard({super.key, this.quote, required this.loading, this.error, required this.onRetry});
  final FareQuote? quote;
  final bool loading;
  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    if (error != null && !loading) {
      return ErrorNotice(error!, onRetry: onRetry);
    }
    if (quote == null) {
      return const AppCard(
        child: Skeleton(child: Column(children: [
          SkeletonBox(height: 16),
          SizedBox(height: 10),
          SkeletonBox(height: 16),
          SizedBox(height: 10),
          SkeletonBox(height: 22, width: 160),
        ])),
      );
    }
    final q = quote!;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: loading ? 0.5 : 1,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Text('Fare details', style: t.titleMedium),
              const Spacer(),
              if (loading) const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
            ]),
            const SizedBox(height: Space.xs),
            for (final l in q.lines)
              InfoRow(
                '${passengerCategoryLabel(l.category)} × ${l.quantity} @ ${Fmt.money(l.unitFarePaise)}',
                Fmt.money(l.subtotalPaise),
              ),
            InfoRow('Distance', Fmt.distance(q.distanceM)),
            InfoRow('Total passengers', '${q.totalPassengers}'),
            const Divider(height: Space.lg),
            InfoRow('Total payable', Fmt.money(q.totalPaise), bold: true, valueColor: AppColors.navy),
            if (q.policyName != null)
              Text('Fare policy: ${q.policyName}', style: t.bodySmall),
          ],
        ),
      ),
    );
  }
}
