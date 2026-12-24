import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/catalog.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/animations/fade_slide_in.dart';

/// Chips for the stops around the passenger.
class NearbyStops extends StatelessWidget {
  const NearbyStops({super.key, required this.stops, required this.onSelected});
  final List<Stop> stops;
  final ValueChanged<Stop> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    if (stops.isEmpty) return Text('No bus stops within 15 km.', style: t.bodySmall);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Nearby stops — tap to start from here', style: t.labelSmall),
        const SizedBox(height: 6),
        Wrap(
          spacing: Space.xs,
          runSpacing: Space.xs,
          children: [
            for (final (i, s) in stops.indexed)
              FadeSlideIn(
                index: i,
                child: ActionChip(
                  avatar: const Icon(Icons.place_rounded, size: 16, color: AppColors.royal),
                  label: Text(s.distanceKm == null
                      ? s.name
                      : '${s.name} · ${s.distanceKm!.toStringAsFixed(1)} km'),
                  onPressed: () => onSelected(s),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
