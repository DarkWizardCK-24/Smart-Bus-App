import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/env.dart';
import 'package:smartbus/core/providers/app_providers.dart';
import 'package:smartbus/core/providers/auth_controller.dart';
import 'package:smartbus/core/services/api_exception.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/validators.dart';
import 'package:smartbus/ui/animations/reveal.dart';
import 'package:smartbus/ui/screens/auth/widgets/auth_error_banner.dart';
import 'package:smartbus/ui/screens/auth/widgets/auth_message_panel.dart';
import 'package:smartbus/ui/screens/auth/widgets/auth_scaffold.dart';
import 'package:smartbus/ui/widgets/app_text_field.dart';
import 'package:smartbus/ui/widgets/gradient_button.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _busy = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).sendPasswordReset(_email.text);
      if (mounted) setState(() => _sent = true);
    } catch (e) {
      if (mounted) setState(() => _error = ApiException.from(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(configProvider);
    final supabase = config.isSupabaseAuth && Env.hasSupabase;
    return AuthScaffold(
      title: 'Reset password',
      subtitle: 'We will email you a reset link',
      showBack: true,
      child: !supabase
          ? const AuthMessagePanel(
              icon: Icons.admin_panel_settings_outlined,
              iconColor: AppColors.royal,
              title: 'Ask an admin',
              message: 'This server uses development sign-in, so password reset emails are not available. '
                  'Ask a SmartBus admin to reset your password.',
            )
          : _sent
              ? AuthMessagePanel(
                  icon: Icons.mark_email_read_outlined,
                  iconColor: AppColors.success,
                  title: 'Check your inbox',
                  message: 'If an account exists for ${_email.text.trim()}, a reset link is on its way.',
                )
              : Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextField(
                        label: 'Email',
                        controller: _email,
                        icon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        validator: validateEmail,
                        onSubmitted: (_) => _submit(),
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
                      GradientButton(label: 'Send reset link', loading: _busy, onPressed: _submit),
                    ],
                  ),
                ),
    );
  }
}
