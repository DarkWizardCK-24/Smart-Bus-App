import 'package:smartbus/core/models/json.dart';
import 'package:smartbus/core/utils/formatters.dart';

class LocationFix {
  const LocationFix({
    required this.latitude,
    required this.longitude,
    required this.recordedAt,
    this.speedMps,
    this.headingDeg,
    this.accuracyM,
  });
  final double latitude;
  final double longitude;
  final DateTime recordedAt;
  final double? speedMps;
  final double? headingDeg;
  final double? accuracyM;

  /// Body for `POST /tracking/location`, clamped to the API's ranges.
  Json toJson(String tripId) => {
        'trip_id': tripId,
        'latitude': latitude,
        'longitude': longitude,
        'recorded_at': Fmt.isoUtcWithOffset(recordedAt),
        if (speedMps != null && speedMps! >= 0)
          'speed_mps': speedMps!.clamp(0, 60).toDouble(),
        if (headingDeg != null && headingDeg! >= 0)
          'heading_deg': headingDeg! % 360,
        if (accuracyM != null && accuracyM! >= 0)
          'accuracy_m': accuracyM!.clamp(0, 10000).toDouble(),
      };
}
