import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';

class PassengerStepperRow extends StatelessWidget {
  const PassengerStepperRow({super.key, 
    required this.label,
    required this.hint,
    required this.icon,
    required this.value,
    this.unitFare,
    this.onMinus,
    this.onPlus,
  });
  final String label;
  final String hint;
  final IconData icon;
  final int value;
  final int? unitFare;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(color: AppColors.softBlue, borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 20, color: AppColors.royal),
        ),
        const SizedBox(width: Space.sm),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: t.titleMedium),
            Text(unitFare == null ? hint : '$hint · ${Fmt.money(unitFare)} each', style: t.bodySmall),
          ]),
        ),
        _RoundButton(icon: Icons.remove_rounded, onTap: onMinus, label: 'Remove $label'),
        SizedBox(
          width: 32,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
            child: Text('$value',
                key: ValueKey(value), textAlign: TextAlign.center, style: t.titleLarge),
          ),
        ),
        _RoundButton(icon: Icons.add_rounded, onTap: onPlus, label: 'Add $label'),
      ]),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap, required this.label});
  final IconData icon;
  final VoidCallback? onTap;
  final String label;

  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
        tooltip: label,
        onPressed: onTap,
        style: IconButton.styleFrom(
          backgroundColor: AppColors.softBlue,
          foregroundColor: AppColors.royal,
          disabledBackgroundColor: AppColors.blueGrey,
          fixedSize: const Size.square(34),
          minimumSize: const Size.square(34),
          padding: EdgeInsets.zero,
        ),
        icon: Icon(icon, size: 18),
      );
}
