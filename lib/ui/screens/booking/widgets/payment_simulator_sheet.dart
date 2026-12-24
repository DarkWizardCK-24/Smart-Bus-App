import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/widgets/gradient_button.dart';

/// Returns true for "Pay", false for "Fail", null if dismissed.
Future<bool?> showPaymentSimulatorSheet(BuildContext context, {required int amountPaise, required String reference}) {
  return showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    isDismissible: true,
    constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
    builder: (context) {
      final t = Theme.of(context).textTheme;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(Space.sm),
              decoration: BoxDecoration(
                color: AppColors.warningSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
              ),
              child: Row(children: [
                const Icon(Icons.science_outlined, color: AppColors.warning),
                const SizedBox(width: Space.xs),
                Expanded(
                  child: Text('Development payment simulator — no real money',
                      style: t.titleSmall?.copyWith(color: AppColors.warning)),
                ),
              ]),
            ),
            const SizedBox(height: Space.lg),
            Text('Amount', style: t.bodySmall, textAlign: TextAlign.center),
            Text(Fmt.money(amountPaise),
                style: t.displaySmall?.copyWith(color: AppColors.navy), textAlign: TextAlign.center),
            Text('Booking $reference', style: t.bodySmall, textAlign: TextAlign.center),
            const SizedBox(height: Space.lg),
            Text(
              'This server is in development mode. Choose an outcome to test the payment flow. '
              'The result is still verified by the server.',
              style: t.bodyMedium?.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Space.lg),
            GradientButton(
              label: 'Simulate successful payment',
              icon: Icons.check_circle_outline_rounded,
              gradient: AppGradients.success,
              onPressed: () => Navigator.pop(context, true),
            ),
            const SizedBox(height: Space.sm),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.errorSoft, width: 1.4),
              ),
              onPressed: () => Navigator.pop(context, false),
              icon: const Icon(Icons.close_rounded),
              label: const Text('Simulate failed payment'),
            ),
          ],
        ),
      );
    },
  );
}
