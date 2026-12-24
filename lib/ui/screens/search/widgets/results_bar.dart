import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/widgets/content_width.dart';

/// Result count + Filters button. [total] is null while searching.
class ResultsBar extends StatelessWidget {
  const ResultsBar({super.key, this.total, required this.activeFilters, required this.onFilters});
  final int? total;
  final int activeFilters;
  final VoidCallback onFilters;

  @override
  Widget build(BuildContext context) {
    final text = total == null ? 'Searching…' : '$total bus${total == 1 ? '' : 'es'} found';
    return Container(
      color: AppColors.blueGrey,
      child: ContentWidth(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: 4),
          child: Row(children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                layoutBuilder: (current, previous) =>
                    Stack(alignment: Alignment.centerLeft, children: [...previous, ?current]),
                child: Text(text, key: ValueKey(text), style: Theme.of(context).textTheme.titleSmall),
              ),
            ),
            Badge(
              isLabelVisible: activeFilters > 0,
              label: Text('$activeFilters'),
              child: IconButton(
                tooltip: 'Filters',
                color: AppColors.royal,
                onPressed: onFilters,
                icon: const Icon(Icons.tune_rounded, size: 20),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
