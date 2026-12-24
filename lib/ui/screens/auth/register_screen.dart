import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/providers/auth_controller.dart';
import 'package:smartbus/core/services/api_exception.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/validators.dart';
import 'package:smartbus/ui/animations/reveal.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/screens/auth/widgets/auth_error_banner.dart';
import 'package:smartbus/ui/screens/auth/widgets/auth_scaffold.dart';
import 'package:smartbus/ui/screens/auth/widgets/auth_switch_prompt.dart';
import 'package:smartbus/ui/widgets/app_text_field.dart';
import 'package:smartbus/ui/widgets/gradient_button.dart';

/// Passenger registration. Roles are never offered here.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).register(
            email: _email.text,
            password: _password.text,
            fullName: _name.text.trim(),
            phone: _phone.text.trim(),
          );
    } catch (e) {
      if (mounted) setState(() => _error = ApiException.from(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Create your account',
      subtitle: 'Book buses and carry tickets on your phone',
      showBack: true,
      child: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Full name',
                controller: _name,
                icon: Icons.person_outline_rounded,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                validator: validateName,
              ),
              const SizedBox(height: Space.md),
              AppTextField(
                label: 'Phone (optional)',
                controller: _phone,
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.telephoneNumber],
                validator: validateOptionalPhone,
              ),
              const SizedBox(height: Space.md),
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
                hint: 'At least 8 characters',
                controller: _password,
                icon: Icons.lock_outline_rounded,
                obscure: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                onSubmitted: (_) => _submit(),
                validator: validatePassword,
              ),
              const SizedBox(height: Space.md),
              Reveal(
                child: _error == null
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(bottom: Space.sm),
                        child: AuthErrorBanner(_error!),
                      ),
              ),
              GradientButton(label: 'Create account', loading: _busy, onPressed: _submit),
              const SizedBox(height: Space.md),
              AuthSwitchPrompt(
                question: 'Already have an account?',
                action: 'Login',
                onTap: () => context.go(Routes.login),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
