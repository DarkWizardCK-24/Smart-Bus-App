import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/date_format_cache.dart';
import 'package:smartbus/core/utils/formatters.dart';

/// Today / Tomorrow / any other date, as one three-way switch.
class JourneyDateRow extends StatelessWidget {
  const JourneyDateRow({super.key, required this.date, required this.onChanged, required this.onPick});
  final DateTime date;
  final ValueChanged<DateTime> onChanged;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final today = Fmt.todayIst();
    final tomorrow = today.add(const Duration(days: 1));
    final other = date != today && date != tomorrow;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.blueGrey, borderRadius: Radii.card),
      child: Row(children: [
        _Segment(label: 'Today', selected: date == today, onTap: () => onChanged(today)),
        _Segment(label: 'Tomorrow', selected: date == tomorrow, onTap: () => onChanged(tomorrow)),
        _Segment(
          label: other ? DateFormatCache.day(date) : 'Pick date',
          icon: Icons.calendar_month_rounded,
          selected: other,
          onTap: onPick,
        ),
      ]),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.label, required this.selected, required this.onTap, this.icon});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.royal : AppColors.textSecondary;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 32,
          decoration: BoxDecoration(
            color: selected ? AppColors.white : AppColors.white.withValues(alpha: 0),
            borderRadius: BorderRadius.circular(Radii.sm),
            boxShadow: selected ? Shadows.card : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(Radii.sm),
              onTap: onTap,
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (icon != null) ...[
                  Icon(icon, size: 16, color: color),
                  const SizedBox(width: 5),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color, fontSize: 13),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
