import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';

enum PillTone { success, warning, error, info, neutral }

class StatusPill extends StatelessWidget {
  const StatusPill(this.label, {super.key, this.tone = PillTone.info, this.icon, this.dense = false});
  final String label;
  final PillTone tone;
  final IconData? icon;
  final bool dense;

  static (Color, Color) colors(PillTone t) => switch (t) {
        PillTone.success => (AppColors.successSoft, AppColors.success),
        PillTone.warning => (AppColors.warningSoft, AppColors.warning),
        PillTone.error => (AppColors.errorSoft, AppColors.error),
        PillTone.info => (AppColors.softBlue, AppColors.royal),
        PillTone.neutral => (AppColors.blueGrey, AppColors.textSecondary),
      };

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = colors(tone);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: dense ? 7 : 9, vertical: dense ? 2 : 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(Radii.pill)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: dense ? 12 : 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: Fonts.body,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
