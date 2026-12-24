import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/conductor.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/animations/pop_in.dart';
import 'package:smartbus/ui/screens/conductor/widgets/scan_result_style.dart';
import 'package:smartbus/ui/widgets/app_media.dart';

/// Large coloured verdict at the top of a scan result.
class ScanResultBanner extends StatelessWidget {
  const ScanResultBanner({super.key, required this.outcome});
  final ValidationOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final style = ScanResultStyle.of(outcome.result);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: Space.lg),
      decoration: BoxDecoration(color: style.soft, borderRadius: Radii.cardLg),
      child: Column(children: [
        PopIn(
          child: style.lottie != null
              ? AppLottie(style.lottie!, width: 150, height: 150, repeat: false,
                  fallback: Icon(style.icon, size: 110, color: style.color))
              : Icon(style.icon, size: 110, color: style.color),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.md),
          child: Text(style.title,
              textAlign: TextAlign.center,
              style: t.headlineMedium?.copyWith(color: style.color, letterSpacing: 0.5)),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.md),
          child: Text(outcome.message,
              textAlign: TextAlign.center,
              style: t.bodyLarge?.copyWith(color: AppColors.textSecondary)),
        ),
      ]),
    );
  }
}
