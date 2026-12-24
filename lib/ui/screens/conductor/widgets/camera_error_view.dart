import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/widgets/app_media.dart';

class CameraErrorView extends StatelessWidget {
  const CameraErrorView({super.key, required this.error, required this.onManual});
  final MobileScannerException error;
  final VoidCallback onManual;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    return ColoredBox(
      color: AppColors.navy,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(Space.xl),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const AppSvg(AppAssets.conductorScan, height: 140, fallbackIcon: Icons.no_photography_outlined),
            const SizedBox(height: Space.md),
            Text(denied ? 'Camera permission needed' : 'Camera unavailable',
                style: t.titleLarge?.copyWith(color: Colors.white)),
            const SizedBox(height: Space.xs),
            Text(
              denied
                  ? 'Allow camera access in system settings to scan tickets, or enter the ticket number.'
                  : 'The camera could not start on this device. Enter the ticket number instead.',
              textAlign: TextAlign.center,
              style: t.bodyMedium?.copyWith(color: AppColors.softBlue),
            ),
            const SizedBox(height: Space.lg),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.navy),
              onPressed: onManual,
              icon: const Icon(Icons.keyboard_rounded),
              label: const Text('Enter ticket number'),
            ),
          ]),
        ),
      ),
    );
  }
}
