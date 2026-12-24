import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/animations/pop_in.dart';

/// Icon + message + "Back to login", shown in place of an auth form.
class AuthMessagePanel extends StatelessWidget {
  const AuthMessagePanel({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
  });
  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PopIn(child: Icon(icon, size: 48, color: iconColor)),
        const SizedBox(height: Space.sm),
        Text(title, style: t.titleLarge, textAlign: TextAlign.center),
        const SizedBox(height: Space.xs),
        Text(
          message,
          textAlign: TextAlign.center,
          style: t.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: Space.lg),
        OutlinedButton(
          onPressed: () => Navigator.of(context).maybePop(),
          child: const Text('Back to login'),
        ),
      ],
    );
  }
}
