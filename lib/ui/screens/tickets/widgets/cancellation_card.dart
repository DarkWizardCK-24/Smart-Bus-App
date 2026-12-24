import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/booking.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/widgets/app_card.dart';
import 'package:smartbus/ui/widgets/info_row.dart';

/// Current refund terms and the cancel button.
class CancellationCard extends StatelessWidget {
  const CancellationCard({super.key, required this.quote, required this.onCancel});
  final CancellationQuote quote;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Cancellation', style: t.titleMedium),
        const SizedBox(height: Space.xs),
        if (quote.allowed) ...[
          InfoRow('Refund if cancelled now', Fmt.money(quote.refundPaise), valueColor: AppColors.success),
          if (quote.refundPercent != null) InfoRow('Refund percentage', '${quote.refundPercent}%'),
          const SizedBox(height: Space.sm),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.errorSoft, width: 1.4),
            ),
            onPressed: onCancel,
            icon: const Icon(Icons.cancel_outlined),
            label: const Text('Cancel booking'),
          ),
        ] else
          Text(quote.reason ?? 'This booking can no longer be cancelled.',
              style: t.bodyMedium?.copyWith(color: AppColors.textSecondary)),
      ]),
    );
  }
}
