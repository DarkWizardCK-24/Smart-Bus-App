import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/widgets/gradient_button.dart';

/// Next / Get Started, plus the Login and Register shortcuts.
class OnboardingActions extends StatelessWidget {
  const OnboardingActions({
    super.key,
    required this.isLast,
    required this.onNext,
    required this.onLogin,
    required this.onRegister,
  });
  final bool isLast;
  final VoidCallback onNext;
  final VoidCallback onLogin;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.md),
        child: Column(children: [
          GradientButton(
            label: isLast ? 'Get Started' : 'Next',
            icon: isLast ? Icons.arrow_forward_rounded : null,
            onPressed: isLast ? onRegister : onNext,
          ),
          const SizedBox(height: Space.sm),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: onLogin, child: const Text('Login'))),
            const SizedBox(width: Space.sm),
            Expanded(child: OutlinedButton(onPressed: onRegister, child: const Text('Register'))),
          ]),
        ]),
      );
}
