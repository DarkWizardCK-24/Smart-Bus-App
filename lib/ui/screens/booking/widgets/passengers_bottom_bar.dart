import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/widgets/bottom_action_bar.dart';
import 'package:smartbus/ui/widgets/gradient_button.dart';

/// Running total + "Review". [totalPaise] is null while the fare is unknown.
class PassengersBottomBar extends StatelessWidget {
  const PassengersBottomBar({super.key, required this.passengers, this.totalPaise, required this.onReview});
  final int passengers;
  final int? totalPaise;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final total = totalPaise == null ? '—' : Fmt.money(totalPaise!);
    return BottomActionBar(
      child: Row(children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$passengers passenger${passengers == 1 ? '' : 's'}', style: t.bodySmall),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(total,
                  key: ValueKey(total), style: t.headlineSmall?.copyWith(color: AppColors.navy)),
            ),
          ],
        ),
        const SizedBox(width: Space.md),
        Expanded(
          child: GradientButton(
            label: 'Review',
            icon: Icons.arrow_forward_rounded,
            onPressed: totalPaise == null ? null : onReview,
          ),
        ),
      ]),
    );
  }
}
