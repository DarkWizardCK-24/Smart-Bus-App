import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/booking.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/passenger_limits.dart';
import 'package:smartbus/ui/screens/booking/widgets/passenger_stepper_row.dart';
import 'package:smartbus/ui/widgets/app_card.dart';

/// Adult / kids / ladies steppers within the booking limits.
class PassengersCard extends StatelessWidget {
  const PassengersCard({
    super.key,
    required this.counts,
    required this.maxPassengers,
    required this.onChanged,
    this.quote,
  });
  final PassengerCounts counts;
  final int maxPassengers;
  final ValueChanged<PassengerCounts> onChanged;
  final FareQuote? quote;

  static const _categories = [
    ('adult', 'Adult', 'Full fare', Icons.person_rounded),
    ('kids', 'Kids', '50% concession', Icons.child_care_rounded),
    ('ladies', 'Ladies', '50% concession', Icons.woman_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final c = counts;
    final limits = PassengerLimits(maxPassengers);
    return AppCard(
      child: Column(children: [
        for (final (cat, label, hint, icon) in _categories)
          PassengerStepperRow(
            label: label,
            hint: hint,
            icon: icon,
            value: switch (cat) { 'adult' => c.adult, 'kids' => c.kids, _ => c.ladies },
            unitFare: quote?.line(cat)?.unitFarePaise,
            onMinus: limits.canDecrement(c, cat) ? () => onChanged(limits.decrement(c, cat)) : null,
            onPlus: limits.canIncrement(c, cat) ? () => onChanged(limits.increment(c, cat)) : null,
          ),
        const SizedBox(height: Space.xs),
        Text('Up to $maxPassengers passengers per booking', style: Theme.of(context).textTheme.bodySmall),
      ]),
    );
  }
}
