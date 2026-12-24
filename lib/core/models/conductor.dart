import 'package:smartbus/core/models/booking.dart';
import 'package:smartbus/core/models/json.dart';
import 'package:smartbus/core/models/trip.dart';

class Scan {
  const Scan({
    required this.id,
    required this.result,
    this.method,
    this.scannedAt,
    this.ticketNumber,
    this.boarding,
    this.destination,
    this.totalPassengers,
  });
  final String id;
  final ScanResultKind result;
  final String? method;
  final DateTime? scannedAt;
  final String? ticketNumber;
  final String? boarding;
  final String? destination;
  final int? totalPassengers;

  factory Scan.fromJson(Object? raw) {
    final j = asJson(raw);
    return Scan(
      id: str(j['id']),
      result: scanResultFrom(strOrNull(j['result'])),
      method: strOrNull(j['method']),
      scannedAt: dt(j['scanned_at']),
      ticketNumber: strOrNull(j['ticket_number']),
      boarding: strOrNull(j['boarding']),
      destination: strOrNull(j['destination']),
      totalPassengers: intOrNull(j['total_passengers']),
    );
  }
}

class ConductorDashboard {
  const ConductorDashboard({
    this.currentTrip,
    this.todayTrips = const [],
    this.scansToday = 0,
    this.validToday = 0,
    this.rejectedToday = 0,
    this.recentScans = const [],
    this.trackingIntervalSeconds = 15,
  });

  final Trip? currentTrip;
  final List<Trip> todayTrips;
  final int scansToday;
  final int validToday;
  final int rejectedToday;
  final List<Scan> recentScans;
  final int trackingIntervalSeconds;

  factory ConductorDashboard.fromJson(Object? raw) {
    final j = asJson(raw);
    return ConductorDashboard(
      currentTrip:
          j['current_trip'] == null ? null : Trip.fromJson(j['current_trip']),
      todayTrips: asJsonList(j['today_trips']).map(Trip.fromJson).toList(),
      scansToday: integer(j['scans_today']),
      validToday: integer(j['valid_today']),
      rejectedToday: integer(j['rejected_today']),
      recentScans: asJsonList(j['recent_scans']).map(Scan.fromJson).toList(),
      trackingIntervalSeconds: integer(j['tracking_interval_seconds'], 15),
    );
  }
}

enum ScanResultKind {
  valid,
  alreadyUsed,
  invalid,
  expired,
  wrongTrip,
  cancelled,
  notYetValid,
}

ScanResultKind scanResultFrom(String? s) => switch (s) {
      'valid' => ScanResultKind.valid,
      'already_used' => ScanResultKind.alreadyUsed,
      'expired' => ScanResultKind.expired,
      'wrong_trip' => ScanResultKind.wrongTrip,
      'cancelled' => ScanResultKind.cancelled,
      'not_yet_valid' => ScanResultKind.notYetValid,
      _ => ScanResultKind.invalid,
    };

class ScannedTicket {
  const ScannedTicket({
    this.ticketId,
    required this.ticketNumber,
    this.bookingRef,
    this.busNumber,
    this.busCategory,
    this.boarding,
    this.destination,
    this.boardingTime,
    this.serviceDate,
    this.passengers = const PassengerCounts(),
    this.totalPassengers = 0,
  });
  final String? ticketId;
  final String ticketNumber;
  final String? bookingRef;
  final String? busNumber;
  final String? busCategory;
  final String? boarding;
  final String? destination;
  final DateTime? boardingTime;
  final String? serviceDate;
  final PassengerCounts passengers;
  final int totalPassengers;

  factory ScannedTicket.fromJson(Object? raw) {
    final j = asJson(raw);
    return ScannedTicket(
      ticketId: strOrNull(j['ticket_id']),
      ticketNumber: str(j['ticket_number']),
      bookingRef: strOrNull(j['booking_ref']),
      busNumber: strOrNull(j['bus_number']),
      busCategory: strOrNull(j['bus_category']),
      boarding: strOrNull(j['boarding']),
      destination: strOrNull(j['destination']),
      boardingTime: dt(j['boarding_time']),
      serviceDate: strOrNull(j['service_date']),
      passengers: PassengerCounts.fromJson(j['passengers']),
      totalPassengers: integer(j['total_passengers']),
    );
  }
}

class PreviousValidation {
  const PreviousValidation({this.usedAt, this.sameTrip, this.byYou});
  final DateTime? usedAt;
  final bool? sameTrip;
  final bool? byYou;

  factory PreviousValidation.fromJson(Object? raw) {
    final j = asJson(raw);
    return PreviousValidation(
      usedAt: dt(j['used_at']),
      sameTrip: j['same_trip'] == null ? null : boolean(j['same_trip']),
      byYou: j['by_you'] == null ? null : boolean(j['by_you']),
    );
  }
}

class ValidationOutcome {
  const ValidationOutcome({
    required this.result,
    required this.message,
    this.scannedAt,
    this.ticket,
    this.previousValidation,
  });
  final ScanResultKind result;
  final String message;
  final DateTime? scannedAt;
  final ScannedTicket? ticket;
  final PreviousValidation? previousValidation;

  bool get isValid => result == ScanResultKind.valid;

  factory ValidationOutcome.fromJson(Object? raw) {
    final j = asJson(raw);
    return ValidationOutcome(
      result: scanResultFrom(strOrNull(j['result'])),
      message: str(j['message']),
      scannedAt: dt(j['scanned_at']),
      ticket: j['ticket'] == null ? null : ScannedTicket.fromJson(j['ticket']),
      previousValidation: j['previous_validation'] == null
          ? null
          : PreviousValidation.fromJson(j['previous_validation']),
    );
  }
}

class LocationAck {
  const LocationAck({required this.accepted, this.reason});
  final bool accepted;
  final String? reason;

  factory LocationAck.fromJson(Object? raw) {
    final j = asJson(raw);
    return LocationAck(
      accepted: boolean(j['accepted']),
      reason: strOrNull(j['reason']),
    );
  }
}
