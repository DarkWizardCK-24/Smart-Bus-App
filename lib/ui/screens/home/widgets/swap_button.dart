import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';

/// Swaps source and destination, turning half a circle on every tap.
class SwapButton extends StatefulWidget {
  const SwapButton({super.key, required this.onPressed});
  final VoidCallback onPressed;

  @override
  State<SwapButton> createState() => _SwapButtonState();
}

class _SwapButtonState extends State<SwapButton> {
  int _taps = 0;

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.softBlue,
        shape: const CircleBorder(),
        child: IconButton(
          tooltip: 'Swap',
          onPressed: () {
            setState(() => _taps++);
            widget.onPressed();
          },
          icon: AnimatedRotation(
            turns: _taps / 2,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            child: const Icon(Icons.swap_vert_rounded, color: AppColors.royal),
          ),
        ),
      );
}
