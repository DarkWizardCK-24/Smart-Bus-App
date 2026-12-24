import 'package:smartbus/core/models/booking.dart';
import 'package:smartbus/core/models/json.dart';

/// Identifies a journey selection. The API's `boarding_stop_id` and
/// `destination_stop_id` take **Stop ids** (not route_stop ids).
class JourneySelection {
  const JourneySelection({
    required this.tripId,
    required this.boardingStopId,
    required this.destinationStopId,
  });
  final String tripId;
  final String boardingStopId;
  final String destinationStopId;

  Json toJson(PassengerCounts p) => {
        'trip_id': tripId,
        'boarding_stop_id': boardingStopId,
        'destination_stop_id': destinationStopId,
        'passengers': p.toJson(),
      };
}
