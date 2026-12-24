import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';

class BusMarker extends StatelessWidget {
  const BusMarker({super.key, this.heading});
  final double? heading;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Bus location',
        child: Container(
          decoration: BoxDecoration(
            gradient: AppGradients.navyRoyal,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [BoxShadow(color: Color(0x66123B73), blurRadius: 10, offset: Offset(0, 3))],
          ),
          child: const Icon(Icons.directions_bus_filled_rounded, color: Colors.white, size: 22),
        ),
      );
}

class PassengerDot extends StatelessWidget {
  const PassengerDot({super.key});
  @override
  Widget build(BuildContext context) => Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          color: AppColors.sky,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
        ),
      );
}
