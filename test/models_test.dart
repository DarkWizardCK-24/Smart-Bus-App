import 'package:flutter_test/flutter_test.dart';
import 'package:smartbus/core/models/account.dart';
import 'package:smartbus/core/models/booking.dart';
import 'package:smartbus/core/models/catalog.dart';
import 'package:smartbus/core/models/conductor.dart';
import 'package:smartbus/core/models/ticket.dart';
import 'package:smartbus/core/models/trip.dart';
import 'package:smartbus/core/services/api_exception.dart';

import 'helpers.dart';

/// Every fixture here (except `derived_*`) was captured from the running API.
void main() {
  test('config', () {
    final c = RemoteConfig.fromJson(fixture('config.json'));
    expect(c.authMode, 'dev');
    expect(c.paymentsMode, 'dev_simulator');
    expect(c.tileUrl, contains('{z}'));
    expect(c.trackingIntervalSeconds, greaterThan(0));
    expect(c.maxPassengers, 10);
    expect(c.horizonDays, 30);
  });

  test('profiles and roles', () {
    final rider = Profile.fromJson(fixture('profile.json'));
    final cond = Profile.fromJson(fixture('profile_conductor.json'));
    expect(rider.isConductor, isFalse);
    expect(cond.isConductor, isTrue);
    expect(cond.roles, contains('passenger'));
  });

  test('stop search + nearby + popular', () {
    final s = StopSearchResult.fromJson(fixture('stops_search.json'));
    expect(s.cities, contains('Panvel'));
    expect(s.stops.first.served, isTrue);
    final popular = (fixture('routes_popular.json')['items'] as List).map(PopularRoute.fromJson).toList();
    expect(popular, isNotEmpty);
    expect(popular.first.from.name, isNotEmpty);
  });

  test('bus search results', () {
    final r = SearchResponse.fromJson(fixture('bus_search.json'));
    expect(r.items, isNotEmpty);
    final first = r.items.first;
    expect(first.bus.busNumber, startsWith('MH-'));
    expect(first.boarding.departureAt, isNotNull);
    expect(first.destination.arrivalAt, isNotNull);
    expect(first.fareFromPaise, greaterThan(0));
    expect(first.route.geometrySource, GeometrySource.simplified);
    expect(first.tracking!.status, TrackingStatus.unavailable);
    expect(r.operators, isNotEmpty);
  });

  test('bus by number', () {
    final items = (fixture('bus_by_number.json')['items'] as List).map(BusWithTrips.fromJson).toList();
    expect(items.first.bus.busNumber, 'MH-14-SB-1102');
    expect(items.first.trips, isNotEmpty);
  });

  test('trip detail with geometry and stop times', () {
    final t = Trip.fromJson(fixture('trip_detail.json'));
    expect(t.stops.length, greaterThanOrEqualTo(2));
    expect(t.stops.first.scheduledDeparture, isNotNull);
    expect(t.route.geometry!.first.length, 2);
    // [lng, lat] order is preserved.
    expect(t.route.geometry!.first[0], closeTo(73.86, 0.1));
    final tr = TrackingState.fromJson(fixture('tracking.json'));
    expect(tr.lastLocation, isNull);
  });

  test('fare quote', () {
    final q = FareQuote.fromJson(fixture('fare_quote.json'));
    expect(q.totalPassengers, 2);
    expect(q.line('kids')!.unitFarePaise * 2, q.line('adult')!.unitFarePaise);
    expect(q.totalPaise, q.lines.fold<int>(0, (s, l) => s + l.subtotalPaise));
  });

  test('booking, order, verify, ticket', () {
    final b = Booking.fromJson(fixture('booking_created.json'));
    expect(b.isPendingPayment, isTrue);
    final o = PaymentOrder.fromJson(fixture('payment_order.json'));
    expect(o.isSimulator, isTrue);
    expect(o.amountPaise, b.totalPaise);
    final proof = PaymentProof.fromJson(fixture('dev_simulate.json'));
    expect(proof.signature, isNotEmpty);
    final v = VerifiedBooking.fromJson(fixture('payment_verify.json'));
    expect(v.booking.isConfirmed, isTrue);
    expect(v.ticket, isNotNull);

    final t = Ticket.fromJson(fixture('ticket_active.json'));
    expect(t.status, TicketStatus.active);
    expect(t.canShowQr, isTrue);
    expect(t.booking!.counts, const PassengerCounts(adult: 1, kids: 1));
    final st = TicketStatusSnapshot.fromJson(fixture('ticket_status.json'));
    expect(st.status, TicketStatus.active);

    final detail = Booking.fromJson(fixture('booking_detail.json'));
    expect(detail.payments.first.status, 'captured');
    expect(detail.cancellation!.allowed, isTrue);
  });

  test('my tickets with counts', () {
    final p = TicketPage.fromJson(fixture('tickets_my.json'));
    expect(p.counts, isNotNull);
    expect(p.items.length, lessThanOrEqualTo(p.total));
  });

  test('conductor dashboard and scans', () {
    final d = ConductorDashboard.fromJson(fixture('conductor_dashboard.json'));
    expect(d.currentTrip, isNotNull);
    expect(d.currentTrip!.bus.busNumber, 'MH-14-SB-1102');
    expect(d.currentTrip!.counts, isNotNull);
    expect(d.todayTrips.first.counts, isNotNull);
    final scans = (fixture('scan_history.json')['items'] as List).map(Scan.fromJson).toList();
    expect(scans, isNotEmpty);
  });

  test('validation outcomes', () {
    final wrong = ValidationOutcome.fromJson(fixture('validate_wrong_trip.json'));
    expect(wrong.result, ScanResultKind.wrongTrip);
    expect(wrong.ticket!.passengers.adult, 1);
    final invalid = ValidationOutcome.fromJson(fixture('validate_invalid.json'));
    expect(invalid.result, ScanResultKind.invalid);
    expect(invalid.ticket, isNull);
    final early = ValidationOutcome.fromJson(fixture('validate_not_yet_valid.json'));
    expect(early.result, ScanResultKind.notYetValid);
    final used = ValidationOutcome.fromJson(fixture('derived_validate_already_used.json'));
    expect(used.previousValidation!.byYou, isTrue);
  });

  test('error envelope maps to ApiException', () {
    final e = ApiException.fromBody({
      'error': {'code': 'booking_expired', 'message': 'This booking has expired.', 'request_id': 'r1'}
    }, 409);
    expect(e!.code, 'booking_expired');
    expect(e.isConflict, isTrue);
    expect(e.requestId, 'r1');
    expect(ApiException.fromBody({'detail': 'x'}, 500), isNull);
  });
}
