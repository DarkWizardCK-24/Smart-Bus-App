import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/providers/auth_controller.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/widgets/brand_logo.dart';
import 'package:smartbus/ui/widgets/content_width.dart';
import 'package:smartbus/ui/widgets/ghat_scene.dart';

/// Hill-road scene with the greeting. The search card overlaps its lower edge.
class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key});

  /// How far the search card reaches up into the scene.
  static const overlap = 28.0;

  String _greeting() {
    final h = Fmt.toIst(DateTime.now()).hour;
    if (h < 4) return 'Good evening';
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final t = Theme.of(context).textTheme;
    return GhatScene(
      roadInset: overlap,
      child: SafeArea(
        bottom: false,
        child: ContentWidth(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.sm, overlap + 84),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 40,
                  child: Row(children: [
                    const BrandLogo(height: 24, white: true),
                    const Spacer(),
                    if (auth.isConductor)
                      IconButton(
                        tooltip: 'Conductor mode',
                        color: Colors.white,
                        onPressed: () async {
                          await ref.read(authControllerProvider.notifier).setPassengerView(false);
                          if (context.mounted) context.go(Routes.conductor);
                        },
                        icon: const Icon(Icons.badge_outlined),
                      ),
                  ]),
                ),
                const SizedBox(height: Space.sm),
                Text(
                  '${_greeting()}, ${auth.profile?.firstName ?? 'traveller'}',
                  style: t.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                ),
                Text(
                  'Where to next?',
                  style: t.displaySmall?.copyWith(color: Colors.white, letterSpacing: -0.6),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
