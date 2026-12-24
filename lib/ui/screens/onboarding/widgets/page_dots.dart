import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';

class PageDots extends StatelessWidget {
  const PageDots({super.key, required this.count, required this.current});
  final int count;
  final int current;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: i == current ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == current ? AppColors.royal : AppColors.softBlue,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
        ],
      );
}
