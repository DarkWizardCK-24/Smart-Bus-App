import 'dart:typed_data';

import 'package:smartbus/core/models/booking.dart';
import 'package:smartbus/core/models/journey_selection.dart';
import 'package:smartbus/core/models/json.dart';
import 'package:smartbus/core/models/ticket.dart';
import 'package:smartbus/core/services/api_client.dart';

class BookingRepository {
  BookingRepository(this._api);
  final ApiClient _api;

  Future<FareQuote> quote(JourneySelection s, PassengerCounts p) async =>
      FareQuote.fromJson(await _api.post('/fares/calculate', body: s.toJson(p)));

  Future<Booking> createBooking(JourneySelection s, PassengerCounts p,
          {required String idempotencyKey}) async =>
      Booking.fromJson(await _api.post('/bookings',
          body: {...s.toJson(p), 'idempotency_key': idempotencyKey}));

  Future<Booking> booking(String id) async =>
      Booking.fromJson(await _api.get('/bookings/$id'));

  Future<List<Booking>> myBookings({String? status}) async => asJsonList(
          asJson(await _api.get('/bookings/my',
              query: {'status': status, 'page_size': 50}))['items'])
      .map(Booking.fromJson)
      .toList();

  Future<Booking> cancelBooking(String id, {String? reason}) async =>
      Booking.fromJson(await _api.post('/bookings/$id/cancel',
          body: {if (reason != null && reason.isNotEmpty) 'reason': reason}));

  Future<PaymentOrder> createOrder(String bookingId) async =>
      PaymentOrder.fromJson(await _api
          .post('/payments/create-order', body: {'booking_id': bookingId}));

  Future<VerifiedBooking> verifyPayment(
          String bookingId, PaymentProof proof) async =>
      VerifiedBooking.fromJson(await _api.post('/payments/verify', body: {
        'booking_id': bookingId,
        'razorpay_order_id': proof.orderId,
        'razorpay_payment_id': proof.paymentId,
        'razorpay_signature': proof.signature,
      }));

  Future<void> reportFailure(String bookingId, String orderId,
      {String? code, String? description}) async {
    await _api.post('/payments/failure', body: {
      'booking_id': bookingId,
      'razorpay_order_id': orderId,
      if (code != null) 'code': _cap(code, 60),
      if (description != null) 'description': _cap(description, 500),
    });
  }

  /// Dev simulator. A simulated failure comes back as HTTP 200 with
  /// `{"error": {code, description}}` (Razorpay's checkout error shape),
  /// which is thrown as [SimulatedPaymentFailure].
  Future<PaymentProof> devSimulate(String bookingId, String orderId,
      {required bool success}) async {
    final j = asJson(await _api.post('/payments/dev-simulate', body: {
      'booking_id': bookingId,
      'razorpay_order_id': orderId,
      'outcome': success ? 'success' : 'failure',
    }));
    if (j['error'] is Map) {
      final e = asJson(j['error']);
      throw SimulatedPaymentFailure(
        str(e['code'], 'simulated_failure'),
        str(e['description'] ?? e['message'], 'Payment failed (simulated).'),
      );
    }
    return PaymentProof.fromJson(j);
  }

  Future<TicketPage> myTickets(String status) async => TicketPage.fromJson(
      await _api.get('/tickets/my', query: {'status': status, 'page_size': 50}));

  Future<Ticket> ticket(String id) async =>
      Ticket.fromJson(await _api.get('/tickets/$id'));

  Future<TicketStatusSnapshot> ticketStatus(String id) async =>
      TicketStatusSnapshot.fromJson(await _api.get('/tickets/$id/status'));

  Future<Uint8List> ticketPdf(String id) => _api.getBytes('/tickets/$id/pdf');

  static String _cap(String s, int n) => s.length <= n ? s : s.substring(0, n);
}

class SimulatedPaymentFailure implements Exception {
  const SimulatedPaymentFailure(this.code, this.description);
  final String code;
  final String description;
  @override
  String toString() => description;
}
