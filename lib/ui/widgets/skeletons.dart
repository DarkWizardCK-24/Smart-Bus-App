import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smartbus/core/themes/tokens.dart';

/// Shimmering placeholder block.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, this.height = 14, this.radius = 8});
  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.blueGrey,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
}

class Skeleton extends StatelessWidget {
  const Skeleton({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Shimmer.fromColors(
        baseColor: const Color(0xFFE8EEF6),
        highlightColor: const Color(0xFFF8FAFC),
        child: child,
      );
}

/// Card-shaped skeleton used in lists.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key, this.height = 150});
  final double height;

  @override
  Widget build(BuildContext context) => Container(
        height: height,
        padding: const EdgeInsets.all(Space.md),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: Radii.card,
          boxShadow: Shadows.card,
        ),
        child: Skeleton(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(children: [
                SkeletonBox(width: 64, height: 40, radius: 10),
                SizedBox(width: Space.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 140, height: 16),
                      SizedBox(height: 6),
                      SkeletonBox(width: 100, height: 12),
                    ],
                  ),
                ),
              ]),
              // Short cards only have room for the first row.
              if (height >= 120) ...const [
                Spacer(),
                SkeletonBox(height: 14),
                SizedBox(height: 8),
                SkeletonBox(width: 180, height: 14),
              ],
            ],
          ),
        ),
      );
}

class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 4, this.itemHeight = 150});
  final int count;
  final double itemHeight;

  @override
  Widget build(BuildContext context) => ListView.separated(
        padding: const EdgeInsets.all(Space.md),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: count,
        separatorBuilder: (_, _) => const SizedBox(height: Space.sm),
        itemBuilder: (_, _) => SkeletonCard(height: itemHeight),
      );
}
