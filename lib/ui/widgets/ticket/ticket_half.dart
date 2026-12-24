import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/widgets/perforated_divider.dart';

class TicketHalf extends StatelessWidget {
  const TicketHalf({super.key, required this.child, this.notchTop = false, this.notchBottom = false});
  final Widget child;
  final bool notchTop;
  final bool notchBottom;

  @override
  Widget build(BuildContext context) => PhysicalShape(
        clipper: TicketEdgeClipper(notchTop: notchTop, notchBottom: notchBottom),
        color: AppColors.white,
        elevation: 3,
        shadowColor: const Color(0x33123B73),
        child: child,
      );
}
