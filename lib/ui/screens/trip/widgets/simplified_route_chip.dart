import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';

/// Warns that the drawn route is only straight lines between stops.
class SimplifiedRouteChip extends StatelessWidget {
  const SimplifiedRouteChip({super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(Radii.pill),
          boxShadow: Shadows.card,
        ),
        child: const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.timeline_rounded, size: 16, color: AppColors.warning),
          SizedBox(width: 6),
          Text('Simplified route — straight lines between stops',
              style: TextStyle(
                  fontFamily: Fonts.body,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary)),
        ]),
      );
}
