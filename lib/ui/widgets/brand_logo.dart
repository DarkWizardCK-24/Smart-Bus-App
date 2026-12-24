import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/ui/widgets/app_media.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.height = 36, this.white = false});
  final double height;
  final bool white;

  @override
  Widget build(BuildContext context) => AppSvg(
        white ? AppAssets.logoWhite : AppAssets.logo,
        height: height,
        semanticLabel: 'SmartBus',
      );
}
