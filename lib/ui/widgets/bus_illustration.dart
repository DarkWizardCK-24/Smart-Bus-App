import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/widgets/app_media.dart';

class BusIllustration extends StatelessWidget {
  const BusIllustration({super.key, required this.isAc, this.width = 80});
  final bool isAc;
  final double width;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: width * 0.62,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          gradient: AppGradients.softWhite,
          borderRadius: BorderRadius.circular(12),
        ),
        child: AppSvg(
          isAc ? AppAssets.busSideAc : AppAssets.busSideNonAc,
          semanticLabel: isAc ? 'AC bus' : 'Non-AC bus',
        ),
      );
}
