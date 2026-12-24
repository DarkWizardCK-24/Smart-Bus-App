import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/ui/animations/pop_in.dart';
import 'package:smartbus/ui/widgets/app_media.dart';

/// Rounded frame with the moving scan line.
class ScanViewfinder extends StatelessWidget {
  const ScanViewfinder({super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: PopIn(
          child: SizedBox(
            width: 260,
            height: 260,
            child: Stack(children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 3),
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
              const Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: AppLottie(AppAssets.lottieScanLine, fallback: SizedBox.shrink()),
                ),
              ),
            ]),
          ),
        ),
      );
}
