import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/services/payment_gateway.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/widgets/app_card.dart';

/// Says who processes the payment (Razorpay or the development simulator).
class PaymentModeNotice extends StatelessWidget {
  const PaymentModeNotice({super.key, required this.paymentsMode});
  final String paymentsMode;

  String get _text {
    if (!useDevSimulator(paymentsMode)) return 'Payments are processed securely by Razorpay.';
    return paymentsMode == 'dev_simulator'
        ? 'Development mode: payment uses a simulator. No real money is charged.'
        : 'Online checkout is only available in the Android/iOS app. This build uses the payment simulator.';
  }

  @override
  Widget build(BuildContext context) => AppCard(
        color: AppColors.softBlue,
        child: Row(children: [
          const Icon(Icons.lock_outline_rounded, color: AppColors.navy),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Text(_text,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.navy)),
          ),
        ]),
      );
}
