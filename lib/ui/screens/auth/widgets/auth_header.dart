import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/animations/fade_slide_in.dart';
import 'package:smartbus/ui/widgets/brand_logo.dart';
import 'package:smartbus/ui/widgets/content_width.dart';
import 'package:smartbus/ui/widgets/ghat_scene.dart';

/// Scenic top area of the auth screens: back button, logo, title.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, required this.title, required this.subtitle, this.showBack = false});
  final String title;
  final String subtitle;
  final bool showBack;

  /// How far the form card reaches up into the scene.
  static const overlap = 28.0;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return GhatScene(
      roadInset: overlap,
      child: SafeArea(
        bottom: false,
        child: ContentWidth(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, overlap + 88),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 36,
                  child: Row(children: [
                    if (showBack)
                      IconButton(
                        tooltip: 'Back',
                        color: Colors.white,
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                    const Spacer(),
                  ]),
                ),
                const FadeSlideIn(child: BrandLogo(height: 28, white: true)),
                const SizedBox(height: Space.sm),
                FadeSlideIn(
                  index: 1,
                  child: Text(title, style: t.displaySmall?.copyWith(color: Colors.white)),
                ),
                const SizedBox(height: 2),
                FadeSlideIn(
                  index: 2,
                  child: Text(subtitle, style: t.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: 0.9))),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
