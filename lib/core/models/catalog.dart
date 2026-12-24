import 'package:smartbus/core/models/json.dart';

class Stop {
  const Stop({
    required this.id,
    required this.name,
    required this.city,
    this.state,
    this.code,
    required this.latitude,
    required this.longitude,
    this.isActive = true,
    this.served,
    this.distanceKm,
  });

  final String id;
  final String name;
  final String city;
  final String? state;
  final String? code;
  final double latitude;
  final double longitude;
  final bool isActive;
  final bool? served;
  final double? distanceKm;

  factory Stop.fromJson(Object? raw) {
    final j = asJson(raw);
    return Stop(
      id: str(j['id']),
      name: str(j['name']),
      city: str(j['city']),
      state: strOrNull(j['state']),
      code: strOrNull(j['code']),
      latitude: dbl(j['latitude']),
      longitude: dbl(j['longitude']),
      isActive: boolean(j['is_active'], true),
      served: j['served'] == null ? null : boolean(j['served']),
      distanceKm: dblOrNull(j['distance_km']),
    );
  }

  bool get hasCoordinates => !(latitude == 0 && longitude == 0);
}

class Operator {
  const Operator({
    required this.id,
    required this.name,
    this.code,
    this.contactPhone,
    this.supportPhone,
    this.contactEmail,
  });

  final String id;
  final String name;
  final String? code;
  final String? contactPhone;
  final String? supportPhone;
  final String? contactEmail;

  factory Operator.fromJson(Object? raw) {
    final j = asJson(raw);
    return Operator(
      id: str(j['id']),
      name: str(j['name']),
      code: strOrNull(j['code']),
      contactPhone: strOrNull(j['contact_phone']),
      supportPhone: strOrNull(j['support_phone']),
      contactEmail: strOrNull(j['contact_email']),
    );
  }

  String? get phone => supportPhone ?? contactPhone;
}

class Bus {
  const Bus({
    required this.id,
    required this.busNumber,
    this.name,
    required this.category,
    this.capacity,
    this.amenities = const [],
    this.imageUrl,
    this.status,
    this.operator,
  });

  final String id;
  final String busNumber;
  final String? name;
  final String category; // "ac" | "non_ac"
  final int? capacity;
  final List<String> amenities;
  final String? imageUrl;
  final String? status;
  final Operator? operator;

  bool get isAc => category == 'ac';
  String get categoryLabel => isAc ? 'AC' : 'Non-AC';

  factory Bus.fromJson(Object? raw) {
    final j = asJson(raw);
    return Bus(
      id: str(j['id']),
      busNumber: str(j['bus_number']),
      name: strOrNull(j['name']),
      category: str(j['category'], 'non_ac'),
      capacity: intOrNull(j['capacity']),
      amenities: strList(j['amenities']),
      imageUrl: strOrNull(j['image_url']),
      status: strOrNull(j['status']),
      operator: j['operator'] == null ? null : Operator.fromJson(j['operator']),
    );
  }
}

class RouteStop {
  const RouteStop({
    required this.routeStopId,
    required this.sequence,
    required this.distanceM,
    required this.boardingAllowed,
    required this.alightingAllowed,
    required this.stop,
    this.scheduledArrival,
    this.scheduledDeparture,
    this.departureAt,
    this.arrivalAt,
  });

  final String routeStopId;
  final int sequence;
  final int distanceM;
  final bool boardingAllowed;
  final bool alightingAllowed;
  final Stop stop;
  final DateTime? scheduledArrival;
  final DateTime? scheduledDeparture;
  final DateTime? departureAt;
  final DateTime? arrivalAt;

  factory RouteStop.fromJson(Object? raw) {
    final j = asJson(raw);
    return RouteStop(
      routeStopId: str(j['route_stop_id']),
      sequence: integer(j['sequence']),
      distanceM: integer(j['distance_m']),
      boardingAllowed: boolean(j['boarding_allowed'], true),
      alightingAllowed: boolean(j['alighting_allowed'], true),
      stop: Stop.fromJson(j['stop']),
      scheduledArrival: dt(j['scheduled_arrival']),
      scheduledDeparture: dt(j['scheduled_departure']),
      departureAt: dt(j['departure_at']),
      arrivalAt: dt(j['arrival_at']),
    );
  }
}

enum GeometrySource { road, simplified, none }

class RouteInfo {
  const RouteInfo({
    required this.id,
    this.code,
    required this.name,
    this.totalDistanceM,
    this.stopCount,
    this.origin,
    this.destination,
    this.operator,
    this.geometrySource = GeometrySource.none,
    this.geometry,
    this.stops = const [],
  });

  final String id;
  final String? code;
  final String name;
  final int? totalDistanceM;
  final int? stopCount;
  final Stop? origin;
  final Stop? destination;
  final Operator? operator;
  final GeometrySource geometrySource;

  /// `[lng, lat]` pairs exactly as sent by the API, or null.
  final List<List<double>>? geometry;
  final List<RouteStop> stops;

  factory RouteInfo.fromJson(Object? raw) {
    final j = asJson(raw);
    final g = j['geometry'];
    return RouteInfo(
      id: str(j['id']),
      code: strOrNull(j['code']),
      name: str(j['name']),
      totalDistanceM: intOrNull(j['total_distance_m']),
      stopCount: intOrNull(j['stop_count']),
      origin: j['origin'] == null ? null : Stop.fromJson(j['origin']),
      destination:
          j['destination'] == null ? null : Stop.fromJson(j['destination']),
      operator: j['operator'] == null ? null : Operator.fromJson(j['operator']),
      geometrySource: switch (str(j['geometry_source'])) {
        'road' => GeometrySource.road,
        'simplified' => GeometrySource.simplified,
        _ => GeometrySource.none,
      },
      geometry: g is List
          ? g
              .whereType<List>()
              .where((p) => p.length >= 2)
              .map((p) => [dbl(p[0]), dbl(p[1])])
              .toList()
          : null,
      stops: asJsonList(j['stops']).map(RouteStop.fromJson).toList(),
    );
  }
}

class PopularRoute {
  const PopularRoute({required this.from, required this.to, this.count});
  final Stop from;
  final Stop to;
  final int? count;

  factory PopularRoute.fromJson(Object? raw) {
    final j = asJson(raw);
    return PopularRoute(
      from: Stop.fromJson(j['from']),
      to: Stop.fromJson(j['to']),
      count: intOrNull(j['bookings'] ?? j['trips']),
    );
  }
}

class StopSearchResult {
  const StopSearchResult({this.stops = const [], this.cities = const []});
  final List<Stop> stops;
  final List<String> cities;

  factory StopSearchResult.fromJson(Object? raw) {
    final j = asJson(raw);
    return StopSearchResult(
      stops: asJsonList(j['stops']).map(Stop.fromJson).toList(),
      cities: strList(j['cities']),
    );
  }
}
