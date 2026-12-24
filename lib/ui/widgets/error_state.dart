import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/ui/widgets/empty_state.dart';

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.message, this.onRetry, this.title = 'Something went wrong'});
  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => EmptyState(
        title: title,
        message: message,
        illustration: AppAssets.error,
        fallbackIcon: Icons.cloud_off_rounded,
        actionLabel: onRetry == null ? null : 'Try again',
        onAction: onRetry,
      );
}
