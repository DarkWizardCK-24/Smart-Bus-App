import 'package:smartbus/core/models/catalog.dart';

/// Where a journey starts or ends: a specific stop, or any stop in a city.
class Place {
  const Place.stop(Stop this.stop) : city = null;
  const Place.city(String this.city) : stop = null;

  final Stop? stop;
  final String? city;

  String get title => stop?.name ?? city ?? '';
  String get subtitle => stop != null ? stop!.city : 'All stops in $city';
  String get cityName => stop?.city ?? city ?? '';

  @override
  bool operator ==(Object other) =>
      other is Place && other.stop?.id == stop?.id && other.city == city;

  @override
  int get hashCode => Object.hash(stop?.id, city);
}
