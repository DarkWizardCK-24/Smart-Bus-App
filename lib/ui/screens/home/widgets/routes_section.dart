import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/catalog.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/animations/fade_slide_in.dart';
import 'package:smartbus/ui/screens/home/widgets/route_tile.dart';
import 'package:smartbus/ui/widgets/section_header.dart';
import 'package:smartbus/ui/widgets/skeletons.dart';

/// Popular or frequent routes as horizontal cards.
class RoutesSection extends ConsumerWidget {
  const RoutesSection({super.key, required this.title, required this.provider});
  final String title;
  final FutureProvider<List<PopularRoute>> provider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(provider);
    final items = async.value ?? const <PopularRoute>[];
    if (async.isLoading && items.isEmpty) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SectionHeader(title),
        const SizedBox(
          height: 96,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: Space.md),
            child: Skeleton(child: SkeletonBox(height: 96, radius: 14)),
          ),
        ),
      ]);
    }
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title),
        SizedBox(
          height: 102,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: 4),
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: Space.sm),
            itemBuilder: (context, i) {
              final r = items[i];
              return SizedBox(
                width: 156,
                child: FadeSlideIn(
                  index: i,
                  offset: const Offset(24, 0),
                  child: RouteTile(route: r),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
