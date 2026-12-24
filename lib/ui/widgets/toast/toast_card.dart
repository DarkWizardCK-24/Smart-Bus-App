import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/animations/fade_slide_in.dart';
import 'package:smartbus/ui/animations/pop_in.dart';
import 'package:smartbus/ui/widgets/content_width.dart';
import 'package:smartbus/ui/widgets/toast/app_toast.dart';

/// The visible part of a toast: tinted icon + message, sliding up.
class ToastCard extends StatelessWidget {
  const ToastCard({super.key, required this.message, required this.tone});
  final String message;
  final ToastTone tone;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color color) = switch (tone) {
      ToastTone.success => (Icons.check_circle_rounded, AppColors.success),
      ToastTone.error => (Icons.error_rounded, AppColors.error),
      ToastTone.info => (Icons.info_rounded, AppColors.navy),
    };
    return ContentWidth(
      maxWidth: 440,
      child: FadeSlideIn(
        duration: const Duration(milliseconds: 260),
        child: Semantics(
          liveRegion: true,
          child: Material(
            color: color,
            elevation: 6,
            shadowColor: const Color(0x55123B73),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                PopIn(child: Icon(icon, color: Colors.white, size: 22)),
                const SizedBox(width: Space.sm),
                Flexible(
                  child: Text(
                    message,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
