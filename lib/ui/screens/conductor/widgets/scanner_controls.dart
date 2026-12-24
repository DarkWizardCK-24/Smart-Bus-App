import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';

/// Hint and manual entry button below the viewfinder.
class ScannerControls extends StatelessWidget {
  const ScannerControls({super.key, required this.onManual});
  final VoidCallback? onManual;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Point the camera at the passenger\'s ticket QR',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white)),
            const SizedBox(height: Space.md),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white54),
              ),
              onPressed: onManual,
              icon: const Icon(Icons.keyboard_rounded),
              label: const Text('Enter ticket number'),
            ),
          ]),
        ),
      );
}
