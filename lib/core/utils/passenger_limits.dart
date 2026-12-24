import 'package:smartbus/core/models/booking.dart';

/// Stepper rules for passenger counts (unit tested).
class PassengerLimits {
  const PassengerLimits(this.maxPassengers);
  final int maxPassengers;

  int _get(PassengerCounts c, String cat) => switch (cat) {
        'adult' => c.adult,
        'kids' => c.kids,
        'ladies' => c.ladies,
        _ => 0,
      };

  bool canIncrement(PassengerCounts c, String cat) => c.total < maxPassengers;

  /// Total must stay at least 1.
  bool canDecrement(PassengerCounts c, String cat) => _get(c, cat) > 0 && c.total > 1;

  PassengerCounts increment(PassengerCounts c, String cat) {
    if (!canIncrement(c, cat)) return c;
    return switch (cat) {
      'adult' => c.copyWith(adult: c.adult + 1),
      'kids' => c.copyWith(kids: c.kids + 1),
      'ladies' => c.copyWith(ladies: c.ladies + 1),
      _ => c,
    };
  }

  PassengerCounts decrement(PassengerCounts c, String cat) {
    if (!canDecrement(c, cat)) return c;
    return switch (cat) {
      'adult' => c.copyWith(adult: c.adult - 1),
      'kids' => c.copyWith(kids: c.kids - 1),
      'ladies' => c.copyWith(ladies: c.ladies - 1),
      _ => c,
    };
  }
}
