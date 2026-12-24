import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/animations/fade_slide_in.dart';
import 'package:smartbus/ui/screens/auth/widgets/auth_header.dart';
import 'package:smartbus/ui/widgets/app_card.dart';
import 'package:smartbus/ui/widgets/content_width.dart';

/// Scenic header with logo + white form card.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.showBack = false,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final bool showBack;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.blueGrey,
        body: SingleChildScrollView(
          child: Column(
            children: [
              AuthHeader(title: title, subtitle: subtitle, showBack: showBack),
              Transform.translate(
                offset: const Offset(0, -AuthHeader.overlap),
                child: ContentWidth(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.md),
                    child: FadeSlideIn(
                      index: 2,
                      child: AppCard(
                        radius: Radii.cardLg,
                        padding: const EdgeInsets.all(Space.lg),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
