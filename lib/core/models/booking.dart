import 'package:smartbus/core/models/catalog.dart';
import 'package:smartbus/core/models/json.dart';

class PassengerCounts {
  const PassengerCounts({this.adult = 0, this.kids = 0, this.ladies = 0});
  final int adult;
  final int kids;
  final int ladies;

  int get total => adult + kids + ladies;

  PassengerCounts copyWith({int? adult, int? kids, int? ladies}) =>
      PassengerCounts(
        adult: adult ?? this.adult,
        kids: kids ?? this.kids,
        ladies: ladies ?? this.ladies,
      );

  Json toJson() => {'adult': adult, 'kids': kids, 'ladies': ladies};

  factory PassengerCounts.fromJson(Object? raw) {
    final j = asJson(raw);
    return PassengerCounts(
      adult: integer(j['adult']),
      kids: integer(j['kids']),
      ladies: integer(j['ladies']),
    );
  }

  /// Builds counts from fare lines (`[{category, quantity}]`).
  factory PassengerCounts.fromLines(List<FareLine> lines) {
    int q(String c) => lines
        .where((l) => l.category == c)
        .fold(0, (sum, l) => sum + l.quantity);
    return PassengerCounts(adult: q('adult'), kids: q('kids'), ladies: q('ladies'));
  }

  @override
  bool operator ==(Object other) =>
      other is PassengerCounts &&
      other.adult == adult &&
      other.kids == kids &&
      other.ladies == ladies;

  @override
  int get hashCode => Object.hash(adult, kids, ladies);
}

String passengerCategoryLabel(String category) => switch (category) {
      'adult' => 'Adult',
      'kids' => 'Kids',
      'ladies' => 'Ladies',
      _ => category,
    };

class FareLine {
  const FareLine({
    required this.category,
    required this.quantity,
    required this.unitFarePaise,
    required this.subtotalPaise,
  });
  final String category;
  final int quantity;
  final int unitFarePaise;
  final int subtotalPaise;

  factory FareLine.fromJson(Object? raw) {
    final j = asJson(raw);
    return FareLine(
      category: str(j['category']),
      quantity: integer(j['quantity']),
      unitFarePaise: integer(j['unit_fare_paise']),
      subtotalPaise: integer(j['subtotal_paise']),
    );
  }
}

class FareQuote {
  const FareQuote({
    required this.distanceM,
    this.distanceKm,
    this.busCategory,
    required this.baseFarePaise,
    this.lines = const [],
    required this.totalPaise,
    required this.totalPassengers,
    this.policyName,
    this.boarding,
    this.destination,
  });

  final int distanceM;
  final double? distanceKm;
  final String? busCategory;
  final int baseFarePaise;
  final List<FareLine> lines;
  final int totalPaise;
  final int totalPassengers;
  final String? policyName;
  final RouteStop? boarding;
  final RouteStop? destination;

  factory FareQuote.fromJson(Object? raw) {
    final j = asJson(raw);
    return FareQuote(
      distanceM: integer(j['distance_m']),
      distanceKm: dblOrNull(j['distance_km']),
      busCategory: strOrNull(j['bus_category']),
      baseFarePaise: integer(j['base_fare_paise']),
      lines: asJsonList(j['lines']).map(FareLine.fromJson).toList(),
      totalPaise: integer(j['total_paise']),
      totalPassengers: integer(j['total_passengers']),
      policyName: strOrNull(asJson(j['policy'])['policy_name']),
      boarding: j['boarding'] == null ? null : RouteStop.fromJson(j['boarding']),
      destination: j['destination'] == null
          ? null
          : RouteStop.fromJson(j['destination']),
    );
  }

  FareLine? line(String category) {
    for (final l in lines) {
      if (l.category == category) return l;
    }
    return null;
  }
}

class BookingStop {
  const BookingStop({required this.routeStopId, required this.name, this.time});
  final String routeStopId;
  final String name;
  final DateTime? time;

  factory BookingStop.fromJson(Object? raw) {
    final j = asJson(raw);
    return BookingStop(
      routeStopId: str(j['route_stop_id']),
      name: str(j['name']),
      time: dt(j['time']),
    );
  }
}

class PaymentRecord {
  const PaymentRecord({
    required this.orderId,
    this.paymentId,
    required this.status,
    required this.amountPaise,
    this.refundedPaise = 0,
    this.method,
    this.mode,
    this.createdAt,
  });
  final String orderId;
  final String? paymentId;
  final String status;
  final int amountPaise;
  final int refundedPaise;
  final String? method;
  final String? mode;
  final DateTime? createdAt;

  factory PaymentRecord.fromJson(Object? raw) {
    final j = asJson(raw);
    return PaymentRecord(
      orderId: str(j['order_id']),
      paymentId: strOrNull(j['payment_id']),
      status: str(j['status']),
      amountPaise: integer(j['amount_paise']),
      refundedPaise: integer(j['refunded_paise']),
      method: strOrNull(j['method']),
      mode: strOrNull(j['mode']),
      createdAt: dt(j['created_at']),
    );
  }
}

class CancellationQuote {
  const CancellationQuote({
    required this.allowed,
    this.refundPaise = 0,
    this.refundPercent,
    this.reason,
  });
  final bool allowed;
  final int refundPaise;
  final int? refundPercent;
  final String? reason;

  factory CancellationQuote.fromJson(Object? raw) {
    final j = asJson(raw);
    return CancellationQuote(
      allowed: boolean(j['allowed']),
      refundPaise: integer(j['refund_paise']),
      refundPercent: intOrNull(j['refund_percent']),
      reason: strOrNull(j['reason']),
    );
  }
}

class BookingBus {
  const BookingBus({
    required this.id,
    required this.busNumber,
    this.name,
    required this.category,
    this.operator,
  });
  final String id;
  final String busNumber;
  final String? name;
  final String category;
  final Operator? operator;
  bool get isAc => category == 'ac';

  factory BookingBus.fromJson(Object? raw) {
    final j = asJson(raw);
    return BookingBus(
      id: str(j['id']),
      busNumber: str(j['bus_number']),
      name: strOrNull(j['name']),
      category: str(j['category'], 'non_ac'),
      operator: j['operator'] == null ? null : Operator.fromJson(j['operator']),
    );
  }
}

class Booking {
  const Booking({
    required this.id,
    required this.bookingRef,
    required this.status,
    required this.tripId,
    required this.serviceDate,
    this.tripStatus,
    this.delayMinutes = 0,
    required this.bus,
    this.routeName,
    this.routeId,
    required this.boarding,
    required this.destination,
    this.distanceM,
    required this.totalPassengers,
    required this.totalPaise,
    this.passengers = const [],
    this.expiresAt,
    this.createdAt,
    this.confirmedAt,
    this.cancelledAt,
    this.cancelReason,
    this.ticketId,
    this.payments = const [],
    this.cancellation,
  });

  final String id;
  final String bookingRef;
  final String status;
  final String tripId;
  final String serviceDate;
  final String? tripStatus;
  final int delayMinutes;
  final BookingBus bus;
  final String? routeName;
  final String? routeId;
  final BookingStop boarding;
  final BookingStop destination;
  final int? distanceM;
  final int totalPassengers;
  final int totalPaise;
  final List<FareLine> passengers;
  final DateTime? expiresAt;
  final DateTime? createdAt;
  final DateTime? confirmedAt;
  final DateTime? cancelledAt;
  final String? cancelReason;
  final String? ticketId;
  final List<PaymentRecord> payments;
  final CancellationQuote? cancellation;

  PassengerCounts get counts => PassengerCounts.fromLines(passengers);
  bool get isConfirmed => status == 'confirmed';
  bool get isPendingPayment => status == 'pending_payment';

  factory Booking.fromJson(Object? raw) {
    final j = asJson(raw);
    final route = asJson(j['route']);
    return Booking(
      id: str(j['id']),
      bookingRef: str(j['booking_ref']),
      status: str(j['status']),
      tripId: str(j['trip_id']),
      serviceDate: str(j['service_date']),
      tripStatus: strOrNull(j['trip_status']),
      delayMinutes: integer(j['delay_minutes']),
      bus: BookingBus.fromJson(j['bus']),
      routeName: strOrNull(route['name']),
      routeId: strOrNull(route['id']),
      boarding: BookingStop.fromJson(j['boarding']),
      destination: BookingStop.fromJson(j['destination']),
      distanceM: intOrNull(j['distance_m']),
      totalPassengers: integer(j['total_passengers']),
      totalPaise: integer(j['total_paise']),
      passengers: asJsonList(j['passengers']).map(FareLine.fromJson).toList(),
      expiresAt: dt(j['expires_at']),
      createdAt: dt(j['created_at']),
      confirmedAt: dt(j['confirmed_at']),
      cancelledAt: dt(j['cancelled_at']),
      cancelReason: strOrNull(j['cancel_reason']),
      ticketId: strOrNull(j['ticket_id']),
      payments: asJsonList(j['payments']).map(PaymentRecord.fromJson).toList(),
      cancellation: j['cancellation'] == null
          ? null
          : CancellationQuote.fromJson(j['cancellation']),
    );
  }
}

String bookingStatusLabel(String s) => switch (s) {
      'pending_payment' => 'Payment pending',
      'confirmed' => 'Confirmed',
      'cancelled' => 'Cancelled',
      'expired' => 'Expired',
      'payment_failed' => 'Payment failed',
      'refund_pending' => 'Refund pending',
      'refunded' => 'Refunded',
      _ => s,
    };

class PaymentOrder {
  const PaymentOrder({
    required this.bookingId,
    required this.bookingRef,
    required this.orderId,
    required this.amountPaise,
    this.currency = 'INR',
    required this.mode,
    this.keyId,
    this.name,
    this.description,
    this.expiresAt,
  });
  final String bookingId;
  final String bookingRef;
  final String orderId;
  final int amountPaise;
  final String currency;
  final String mode;
  final String? keyId;
  final String? name;
  final String? description;
  final DateTime? expiresAt;

  bool get isSimulator => mode == 'dev_simulator';

  factory PaymentOrder.fromJson(Object? raw) {
    final j = asJson(raw);
    return PaymentOrder(
      bookingId: str(j['booking_id']),
      bookingRef: str(j['booking_ref']),
      orderId: str(j['order_id']),
      amountPaise: integer(j['amount_paise']),
      currency: str(j['currency'], 'INR'),
      mode: str(j['mode']),
      keyId: strOrNull(j['key_id']),
      name: strOrNull(j['name']),
      description: strOrNull(j['description']),
      expiresAt: dt(j['expires_at']),
    );
  }
}

/// The three values Razorpay Checkout (or the dev simulator) returns.
class PaymentProof {
  const PaymentProof({
    required this.orderId,
    required this.paymentId,
    required this.signature,
  });
  final String orderId;
  final String paymentId;
  final String signature;

  factory PaymentProof.fromJson(Object? raw) {
    final j = asJson(raw);
    return PaymentProof(
      orderId: str(j['razorpay_order_id']),
      paymentId: str(j['razorpay_payment_id']),
      signature: str(j['razorpay_signature']),
    );
  }
}
