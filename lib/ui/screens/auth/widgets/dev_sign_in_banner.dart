import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';

class DevSignInBanner extends StatelessWidget {
  const DevSignInBanner({super.key});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: Space.md),
        padding: const EdgeInsets.all(Space.sm),
        decoration: BoxDecoration(
          color: AppColors.softBlue,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(children: [
          const Icon(Icons.developer_mode_rounded, color: AppColors.royal, size: 18),
          const SizedBox(width: Space.xs),
          Expanded(
            child: Text('Development sign-in (local server)',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.navy)),
          ),
        ]),
      );
}
