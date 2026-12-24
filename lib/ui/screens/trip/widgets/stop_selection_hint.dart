import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/stop_selection.dart';

/// Next step of the boarding / drop-off selection.
class StopSelectionHint extends StatelessWidget {
  const StopSelectionHint({super.key, required this.selection});
  final StopSelection selection;

  @override
  Widget build(BuildContext context) {
    final text = selection.boardingId == null
        ? 'Tap a stop to choose where you board.'
        : selection.destinationId == null
            ? 'Now tap the stop where you get off.'
            : 'Journey selected. Tap a stop to change it.';
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.xs),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        layoutBuilder: (current, previous) =>
            Stack(alignment: Alignment.centerLeft, children: [...previous, ?current]),
        child: SizedBox(
          key: ValueKey(text),
          width: double.infinity,
          child: Text(text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.royal)),
        ),
      ),
    );
  }
}
