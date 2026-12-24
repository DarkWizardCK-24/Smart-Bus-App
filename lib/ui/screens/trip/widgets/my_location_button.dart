import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';

class MyLocationButton extends StatelessWidget {
  const MyLocationButton({super.key, required this.locating, required this.onPressed});
  final bool locating;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FloatingActionButton.small(
        heroTag: 'me',
        tooltip: 'Show my location',
        backgroundColor: Colors.white,
        foregroundColor: AppColors.royal,
        onPressed: locating ? null : onPressed,
        child: locating
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.my_location_rounded),
      );
}
