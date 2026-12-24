import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';

/// Labelled value used in summaries and tickets.
class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key, this.bold = false, this.valueColor});
  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: LayoutBuilder(
        builder: (context, c) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(label,
                  style: t.bodyMedium?.copyWith(color: AppColors.textSecondary)),
            ),
            const SizedBox(width: Space.sm),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: c.maxWidth * 0.6),
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: (bold ? t.titleMedium : t.bodyMedium)?.copyWith(
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                  color: valueColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
