import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/widgets/app_media.dart';

/// Full-area loader using the bus Lottie.
class BusLoader extends StatelessWidget {
  const BusLoader({super.key, this.message});
  final String? message;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLottie(AppAssets.lottieBusLoading, width: 160, height: 120),
            if (message != null)
              Text(message!,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppColors.textSecondary)),
          ],
        ),
      );
}
