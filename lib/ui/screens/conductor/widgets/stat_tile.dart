import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/animations/animated_count.dart';
import 'package:smartbus/ui/widgets/app_card.dart';

class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, required this.color, required this.icon});
  final String label;
  final int value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.all(Space.sm),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 6),
            AnimatedCount(value, style: t.headlineSmall?.copyWith(color: color)),
          ]),
          Text(label, style: t.bodySmall),
        ]),
      ),
    );
  }
}
