import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/animations/fade_slide_in.dart';
import 'package:smartbus/ui/animations/pop_in.dart';
import 'package:smartbus/ui/widgets/app_media.dart';

/// Animated logo mark, name and tagline.
class SplashBrand extends StatelessWidget {
  const SplashBrand({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      PopIn(
        duration: const Duration(milliseconds: 700),
        child: Container(
          width: 112,
          height: 112,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(32),
          ),
          child: const AppSvg(AppAssets.logoMark, semanticLabel: 'SmartBus'),
        ),
      ),
      const SizedBox(height: Space.lg),
      FadeSlideIn(
        index: 2,
        child: Text('SmartBus', style: t.displaySmall?.copyWith(color: Colors.white)),
      ),
      const SizedBox(height: Space.xs),
      FadeSlideIn(
        index: 4,
        child: Text('Your Journey. Made Smarter.',
            style: t.titleMedium?.copyWith(color: AppColors.softBlue, fontWeight: FontWeight.w600)),
      ),
    ]);
  }
}
