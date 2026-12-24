import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/animations/fade_slide_in.dart';
import 'package:smartbus/ui/screens/onboarding/widgets/onboarding_slide.dart';
import 'package:smartbus/ui/widgets/app_media.dart';

/// One slide: illustration, title and body.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key, required this.slide});
  final OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 260),
              child: FadeSlideIn(child: AppSvg(slide.asset, fallbackIcon: slide.icon)),
            ),
          ),
          const SizedBox(height: Space.lg),
          FadeSlideIn(
            index: 2,
            child: Text(slide.title, style: t.headlineMedium, textAlign: TextAlign.center),
          ),
          const SizedBox(height: Space.sm),
          FadeSlideIn(
            index: 3,
            child: Text(slide.body,
                textAlign: TextAlign.center,
                style: t.bodyLarge?.copyWith(color: AppColors.textSecondary)),
          ),
        ],
      ),
    );
  }
}
