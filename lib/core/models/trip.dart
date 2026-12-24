import 'package:smartbus/core/models/catalog.dart';
import 'package:smartbus/core/models/json.dart';

enum TrackingStatus { live, stale, unavailable, completed, cancelled }

TrackingStatus trackingStatusFrom(String? s) => switch (s) {
      'live' => TrackingStatus.live,
      'stale' => TrackingStatus.stale,
      'completed' => TrackingStatus.completed,
      'cancelled' => TrackingStatus.cancelled,
      _ => TrackingStatus.unavailable,
    };

class LastLocation {
  const LastLocation({
    required this.latitude,
    required this.longitude,
    this.speedMps,
    this.headingDeg,
    this.accuracyM,
    this.recordedAt,
    this.source,
    this.ageSeconds,
  });

  final double latitude;
  final double longitude;
  final double? speedMps;
  final double? headingDeg;
  final double? accuracyM;
  final DateTime? recordedAt;
  final String? source;
  final int? ageSeconds;

  factory LastLocation.fromJson(Object? raw) {
    final j = asJson(raw);
    return LastLocation(
      latitude: dbl(j['latitude']),
      longitude: dbl(j['longitude']),
      speedMps: dblOrNull(j['speed_mps']),
      headingDeg: dblOrNull(j['heading_deg']),
      accuracyM: dblOrNull(j['accuracy_m']),
      recordedAt: dt(j['recorded_at']),
      source: strOrNull(j['source']),
      ageSeconds: intOrNull(j['age_seconds']),
    );
  }
}

class TrackingState {
  const TrackingState({
    required this.tripId,
    required this.status,
    this.tripStatus,
    this.lastLocation,
    this.staleAfterSeconds = 120,
  });

  final String tripId;
  final TrackingStatus status;
  final String? tripStatus;
  final LastLocation? lastLocation;
  final int staleAfterSeconds;

  bool get isLive => status == TrackingStatus.live;

  factory TrackingState.fromJson(Object? raw) {
    final j = asJson(raw);
    return TrackingState(
      tripId: str(j['trip_id']),
      status: trackingStatusFrom(strOrNull(j['status'])),
      tripStatus: strOrNull(j['trip_status']),
      lastLocation: j['last_location'] == null
          ? null
          : LastLocation.fromJson(j['last_location']),
      staleAfterSeconds: integer(j['stale_after_seconds'], 120),
    );
  }
}

class TripCounts {
  const TripCounts({this.bookings = 0, this.passengers = 0, this.validated = 0});
  final int bookings;
  final int passengers;
  final int validated;

  factory TripCounts.fromJson(Object? raw) {
    final j = asJson(raw);
    return TripCounts(
      bookings: integer(j['bookings']),
      passengers: integer(j['passengers']),
      validated: integer(j['validated']),
    );
  }
}

/// TripSummary and TripDetail share this class; detail fills [route.stops]
/// via [stops] and [route.geometry].
class Trip {
  const Trip({
    required this.id,
    required this.serviceDate,
    this.departureAt,
    this.arrivalAt,
    required this.status,
    this.delayMinutes = 0,
    this.statusNote,
    required this.bus,
    required this.route,
    this.tracking,
    this.stops = const [],
    this.counts,
  });

  final String id;
  final String serviceDate;
  final DateTime? departureAt;
  final DateTime? arrivalAt;
  final String status; // scheduled | in_progress | completed | cancelled
  final int delayMinutes;
  final String? statusNote;
  final Bus bus;
  final RouteInfo route;
  final TrackingState? tracking;
  final List<RouteStop> stops;
  final TripCounts? counts;

  bool get isInProgress => status == 'in_progress';
  bool get isScheduled => status == 'scheduled';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';

  factory Trip.fromJson(Object? raw) {
    final j = asJson(raw);
    final hasFlatCounts = j.containsKey('bookings') ||
        j.containsKey('passengers') ||
        j.containsKey('validated');
    return Trip(
      id: str(j['id']),
      serviceDate: str(j['service_date']),
      departureAt: dt(j['departure_at']),
      arrivalAt: dt(j['arrival_at']),
      status: str(j['status'], 'scheduled'),
      delayMinutes: integer(j['delay_minutes']),
      statusNote: strOrNull(j['status_note']),
      bus: Bus.fromJson(j['bus']),
      route: RouteInfo.fromJson(j['route']),
      tracking:
          j['tracking'] == null ? null : TrackingState.fromJson(j['tracking']),
      stops: asJsonList(j['stops']).map(RouteStop.fromJson).toList(),
      counts: j['counts'] is Map
          ? TripCounts.fromJson(j['counts'])
          : (hasFlatCounts ? TripCounts.fromJson(j) : null),
    );
  }
}

class SearchResult {
  const SearchResult({
    required this.tripId,
    required this.serviceDate,
    required this.status,
    this.delayMinutes = 0,
    required this.bus,
    required this.route,
    required this.boarding,
    required this.destination,
    this.tripDepartureAt,
    this.tripArrivalAt,
    this.durationMinutes,
    this.stopsBetween = 0,
    this.distanceM,
    this.fareFromPaise,
    this.tracking,
    this.bookable = true,
    this.notBookableReason,
  });

  final String tripId;
  final String serviceDate;
  final String status;
  final int delayMinutes;
  final Bus bus;
  final RouteInfo route;
  final RouteStop boarding;
  final RouteStop destination;
  final DateTime? tripDepartureAt;
  final DateTime? tripArrivalAt;
  final int? durationMinutes;
  final int stopsBetween;
  final int? distanceM;
  final int? fareFromPaise;
  final TrackingState? tracking;
  final bool bookable;
  final String? notBookableReason;

  factory SearchResult.fromJson(Object? raw) {
    final j = asJson(raw);
    return SearchResult(
      tripId: str(j['trip_id']),
      serviceDate: str(j['service_date']),
      status: str(j['status'], 'scheduled'),
      delayMinutes: integer(j['delay_minutes']),
      bus: Bus.fromJson(j['bus']),
      route: RouteInfo.fromJson(j['route']),
      boarding: RouteStop.fromJson(j['boarding']),
      destination: RouteStop.fromJson(j['destination']),
      tripDepartureAt: dt(j['trip_departure_at']),
      tripArrivalAt: dt(j['trip_arrival_at']),
      durationMinutes: intOrNull(j['duration_minutes']),
      stopsBetween: integer(j['stops_between']),
      distanceM: intOrNull(j['distance_m']),
      fareFromPaise: intOrNull(j['fare_from_paise']),
      tracking:
          j['tracking'] == null ? null : TrackingState.fromJson(j['tracking']),
      bookable: boolean(j['bookable'], true),
      notBookableReason: strOrNull(j['not_bookable_reason']),
    );
  }
}

class SearchResponse {
  const SearchResponse({
    this.items = const [],
    this.total = 0,
    this.operators = const [],
  });
  final List<SearchResult> items;
  final int total;
  final List<Operator> operators;

  factory SearchResponse.fromJson(Object? raw) {
    final j = asJson(raw);
    return SearchResponse(
      items: asJsonList(j['items']).map(SearchResult.fromJson).toList(),
      total: integer(j['total']),
      operators: asJsonList(j['operators']).map(Operator.fromJson).toList(),
    );
  }
}

class BusWithTrips {
  const BusWithTrips({
    required this.bus,
    required this.serviceDate,
    this.trips = const [],
  });
  final Bus bus;
  final String serviceDate;
  final List<Trip> trips;

  factory BusWithTrips.fromJson(Object? raw) {
    final j = asJson(raw);
    return BusWithTrips(
      bus: Bus.fromJson(j['bus']),
      serviceDate: str(j['service_date']),
      trips: asJsonList(j['trips']).map(Trip.fromJson).toList(),
    );
  }
}
