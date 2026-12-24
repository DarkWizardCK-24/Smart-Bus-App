import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/providers/auth_controller.dart';
import 'package:smartbus/core/providers/location_sharing.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/widgets/brand_logo.dart';
import 'package:smartbus/ui/widgets/content_width.dart';
import 'package:smartbus/ui/widgets/ghat_scene.dart';

class DashboardHeader extends ConsumerWidget {
  const DashboardHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(authControllerProvider).profile;
    final t = Theme.of(context).textTheme;
    return GhatScene(
      busWidth: 76,
      child: SafeArea(
        bottom: false,
        child: ContentWidth(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.sm, 46),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const BrandLogo(height: 22, white: true),
                const Spacer(),
                IconButton(
                  tooltip: 'Passenger view',
                  color: Colors.white,
                  onPressed: () async {
                    await ref.read(authControllerProvider.notifier).setPassengerView(true);
                    if (context.mounted) context.go(Routes.home);
                  },
                  icon: const Icon(Icons.swap_horiz_rounded),
                ),
                IconButton(
                  tooltip: 'Log out',
                  color: Colors.white,
                  onPressed: () {
                    ref.read(locationSharingProvider.notifier).stop();
                    ref.read(authControllerProvider.notifier).signOut();
                  },
                  icon: const Icon(Icons.logout_rounded),
                ),
              ]),
              const SizedBox(height: 2),
              Text('Hello, ${p?.firstName ?? ''}', style: t.headlineLarge?.copyWith(color: Colors.white)),
              Text('Conductor, ${Fmt.serviceDate(Fmt.ymd(Fmt.todayIst()))}', style: t.bodySmall?.copyWith(color: AppColors.softBlue)),
            ]),
          ),
        ),
      ),
    );
  }
}
