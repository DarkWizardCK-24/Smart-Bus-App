import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/place.dart';
import 'package:smartbus/core/themes/tokens.dart';

/// One end of the journey. The route line next to it says which end.
class PlaceField extends StatelessWidget {
  const PlaceField({super.key, required this.label, required this.place, required this.onTap});
  final String label;
  final Place? place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '$label: ${place?.title ?? 'not chosen'}',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.sm),
        onTap: onTap,
        child: SizedBox(
          height: 50,
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                place == null ? label : '$label, ${place!.subtitle}',
                style: t.bodySmall?.copyWith(color: AppColors.textMuted),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                place?.title ?? 'Choose a city or stop',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: place == null
                    ? t.titleLarge?.copyWith(color: AppColors.textMuted, fontWeight: FontWeight.w600)
                    : t.titleLarge?.copyWith(color: AppColors.night),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
