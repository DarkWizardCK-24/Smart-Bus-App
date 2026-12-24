import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:smartbus/core/themes/tokens.dart';

/// Torch toggle; hidden when the camera has no torch.
class TorchButton extends StatelessWidget {
  const TorchButton({super.key, required this.controller});
  final MobileScannerController controller;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<MobileScannerState>(
        valueListenable: controller,
        builder: (_, state, _) {
          if (state.torchState == TorchState.unavailable) return const SizedBox.shrink();
          final on = state.torchState == TorchState.on;
          return IconButton(
            tooltip: on ? 'Torch off' : 'Torch on',
            color: on ? AppColors.sky : Colors.white,
            onPressed: () => controller.toggleTorch(),
            icon: Icon(on ? Icons.flash_on_rounded : Icons.flash_off_rounded),
          );
        },
      );
}
