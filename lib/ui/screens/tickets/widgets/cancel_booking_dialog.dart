import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/booking.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';

/// Resolves to the (possibly empty) reason, or null when the ticket is kept.
Future<String?> showCancelBookingDialog(BuildContext context, CancellationQuote? quote) =>
    showDialog<String>(context: context, builder: (_) => _CancelBookingDialog(quote));

class _CancelBookingDialog extends StatefulWidget {
  const _CancelBookingDialog(this.quote);
  final CancellationQuote? quote;

  @override
  State<_CancelBookingDialog> createState() => _CancelBookingDialogState();
}

class _CancelBookingDialogState extends State<_CancelBookingDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.quote;
    return AlertDialog(
      title: const Text('Cancel booking?'),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          c == null
              ? 'Your ticket will be cancelled.'
              : 'You will get a refund of ${Fmt.money(c.refundPaise)}'
                  '${c.refundPercent != null ? ' (${c.refundPercent}%)' : ''} to your original payment method.',
        ),
        const SizedBox(height: Space.sm),
        TextField(
          controller: _reason,
          maxLength: 200,
          decoration: const InputDecoration(labelText: 'Reason (optional)'),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Keep ticket')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.error, minimumSize: const Size(64, 44)),
          onPressed: () => Navigator.pop(context, _reason.text.trim()),
          child: const Text('Cancel booking'),
        ),
      ],
    );
  }
}
