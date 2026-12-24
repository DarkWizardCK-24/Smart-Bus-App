import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/providers/app_providers.dart';
import 'package:smartbus/core/providers/auth_controller.dart';
import 'package:smartbus/core/services/api_exception.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/validators.dart';
import 'package:smartbus/ui/animations/reveal.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/screens/auth/widgets/auth_error_banner.dart';
import 'package:smartbus/ui/screens/auth/widgets/auth_scaffold.dart';
import 'package:smartbus/ui/screens/auth/widgets/auth_switch_prompt.dart';
import 'package:smartbus/ui/screens/auth/widgets/dev_sign_in_banner.dart';
import 'package:smartbus/ui/widgets/app_text_field.dart';
import 'package:smartbus/ui/widgets/gradient_button.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).signIn(_email.text, _password.text);
      // Router redirect moves us to the right home for the role.
    } catch (e) {
      if (mounted) setState(() => _error = ApiException.from(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(configProvider);
    return AuthScaffold(
      title: 'Welcome back',
      subtitle: 'Sign in to book and manage your tickets',
      child: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (config.isDevAuth) const DevSignInBanner(),
              AppTextField(
                label: 'Email',
                controller: _email,
                icon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: validateEmail,
              ),
              const SizedBox(height: Space.md),
              AppTextField(
                label: 'Password',
                controller: _password,
                icon: Icons.lock_outline_rounded,
                obscure: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onSubmitted: (_) => _submit(),
                validator: (v) => (v ?? '').isEmpty ? 'Enter your password' : null,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => context.push(Routes.forgotPassword),
                  child: const Text('Forgot password?'),
                ),
              ),
              Reveal(
                child: _error == null
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(bottom: Space.sm),
                        child: AuthErrorBanner(_error!),
                      ),
              ),
              GradientButton(label: 'Login', loading: _busy, onPressed: _submit),
              const SizedBox(height: Space.md),
              AuthSwitchPrompt(
                question: 'New to SmartBus?',
                action: 'Create account',
                onTap: () => context.push(Routes.register),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
