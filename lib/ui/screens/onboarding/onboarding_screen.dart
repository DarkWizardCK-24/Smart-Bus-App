import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/providers/auth_controller.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/screens/onboarding/widgets/onboarding_actions.dart';
import 'package:smartbus/ui/screens/onboarding/widgets/onboarding_page.dart';
import 'package:smartbus/ui/screens/onboarding/widgets/onboarding_slide.dart';
import 'package:smartbus/ui/screens/onboarding/widgets/page_dots.dart';
import 'package:smartbus/ui/widgets/brand_logo.dart';
import 'package:smartbus/ui/widgets/content_width.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish(String route) async {
    await ref.read(authControllerProvider.notifier).markOnboardingSeen();
    if (mounted) context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final last = _page == onboardingSlides.length - 1;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppGradients.softWhite),
        child: SafeArea(
          child: ContentWidth(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.xs, 0),
                  child: Row(children: [
                    const BrandLogo(height: 30),
                    const Spacer(),
                    TextButton(onPressed: () => _finish(Routes.login), child: const Text('Skip')),
                  ]),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: onboardingSlides.length,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (_, i) => OnboardingPage(slide: onboardingSlides[i]),
                  ),
                ),
                PageDots(count: onboardingSlides.length, current: _page),
                OnboardingActions(
                  isLast: last,
                  onNext: () => _controller.nextPage(
                      duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic),
                  onLogin: () => _finish(Routes.login),
                  onRegister: () => _finish(Routes.register),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
