import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/widgets/app_media.dart';

/// Covers the screen while a payment is verified or still pending at the bank.
class PaymentProgressOverlay extends StatelessWidget {
  const PaymentProgressOverlay({super.key, required this.pending});
  final bool pending;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ColoredBox(
      color: Colors.white.withValues(alpha: 0.94),
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const AppLottie(AppAssets.lottiePaymentProcessing, width: 180, height: 180),
          Text(pending ? 'We\'ll confirm shortly' : 'Verifying payment…', style: t.titleLarge),
          const SizedBox(height: Space.xs),
          Text(
            pending
                ? 'Your bank is still confirming the payment. Please keep this screen open.'
                : 'Please don\'t close the app.',
            textAlign: TextAlign.center,
            style: t.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
        ]),
      ),
    );
  }
}
