import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/widgets/app_media.dart';
import 'package:smartbus/ui/widgets/content_width.dart';

/// Illustration + title + message + optional action.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.message,
    this.illustration = AppAssets.emptySearch,
    this.actionLabel,
    this.onAction,
    this.fallbackIcon = Icons.search_off_rounded,
  });

  final String title;
  final String? message;
  final String illustration;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Space.xl),
        child: ContentWidth(
          maxWidth: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppSvg(illustration, height: 160, fallbackIcon: fallbackIcon),
              const SizedBox(height: Space.lg),
              Text(title, style: t.titleLarge, textAlign: TextAlign.center),
              if (message != null) ...[
                const SizedBox(height: Space.xs),
                Text(message!,
                    style: t.bodyMedium?.copyWith(color: AppColors.textSecondary),
                    textAlign: TextAlign.center),
              ],
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: Space.lg),
                OutlinedButton.icon(
                  onPressed: onAction,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
