import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/widgets/app_card.dart';

/// Inline error card with an optional retry.
class ErrorNotice extends StatelessWidget {
  const ErrorNotice(this.message, {super.key, this.onRetry});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => AppCard(
        color: AppColors.errorSoft,
        child: Row(children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.error),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Text(message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.error)),
          ),
          if (onRetry != null) TextButton(onPressed: onRetry, child: const Text('Retry')),
        ]),
      );
}
