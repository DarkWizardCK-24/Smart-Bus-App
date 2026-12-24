import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/booking.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/widgets/status_pill.dart';

class PaymentTile extends StatelessWidget {
  const PaymentTile(this.p, {super.key});
  final PaymentRecord p;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final tone = switch (p.status) {
      'captured' => PillTone.success,
      'failed' => PillTone.error,
      'refunded' => PillTone.info,
      _ => PillTone.warning,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        const Icon(Icons.payments_outlined, color: AppColors.textMuted),
        const SizedBox(width: Space.sm),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(Fmt.money(p.amountPaise), style: t.titleSmall),
            Text(
              [
                Fmt.dateTime(p.createdAt),
                if (p.method != null) p.method!,
                if (p.mode == 'dev_simulator') 'simulator',
                if (p.refundedPaise > 0) 'refunded ${Fmt.money(p.refundedPaise)}',
              ].join(' · '),
              style: t.bodySmall,
            ),
          ]),
        ),
        StatusPill(p.status, tone: tone, dense: true),
      ]),
    );
  }
}
