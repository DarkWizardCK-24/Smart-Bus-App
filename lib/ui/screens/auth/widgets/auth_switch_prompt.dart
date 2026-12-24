import 'package:material_ui/material_ui.dart';

/// "New to SmartBus? Create account" style footer.
class AuthSwitchPrompt extends StatelessWidget {
  const AuthSwitchPrompt({super.key, required this.question, required this.action, required this.onTap});
  final String question;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(question, style: Theme.of(context).textTheme.bodyMedium),
          TextButton(onPressed: onTap, child: Text(action)),
        ],
      );
}
