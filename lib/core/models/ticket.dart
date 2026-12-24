import 'package:smartbus/core/models/booking.dart';
import 'package:smartbus/core/models/json.dart';

enum TicketStatus { active, used, cancelled, expired }

TicketStatus ticketStatusFrom(String? s) => switch (s) {
      'used' => TicketStatus.used,
      'cancelled' => TicketStatus.cancelled,
      'expired' => TicketStatus.expired,
      _ => TicketStatus.active,
    };

extension TicketStatusX on TicketStatus {
  String get label => switch (this) {
        TicketStatus.active => 'Active',
        TicketStatus.used => 'Used',
        TicketStatus.cancelled => 'Cancelled',
        TicketStatus.expired => 'Expired',
      };
}

class SupportInfo {
  const SupportInfo({this.phone, this.email});
  final String? phone;
  final String? email;
  bool get isEmpty =>
      (phone == null || phone!.isEmpty) && (email == null || email!.isEmpty);

  factory SupportInfo.fromJson(Object? raw) {
    final j = asJson(raw);
    return SupportInfo(
      phone: strOrNull(j['phone']),
      email: strOrNull(j['email']),
    );
  }
}

class Ticket {
  const Ticket({
    required this.id,
    required this.ticketNumber,
    required this.status,
    this.validFrom,
    this.validUntil,
    this.usedAt,
    this.createdAt,
    this.updatedAt,
    this.qrPayload,
    this.booking,
    this.support,
  });

  final String id;
  final String ticketNumber;
  final TicketStatus status;
  final DateTime? validFrom;
  final DateTime? validUntil;
  final DateTime? usedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Only present while the ticket is active.
  final String? qrPayload;
  final Booking? booking;
  final SupportInfo? support;

  bool get isActive => status == TicketStatus.active;

  /// A QR may be shown only for an active ticket that carries a payload.
  bool get canShowQr =>
      status == TicketStatus.active && (qrPayload?.isNotEmpty ?? false);

  Ticket copyWith({TicketStatus? status, DateTime? usedAt, String? qrPayload,
      bool clearQr = false}) {
    return Ticket(
      id: id,
      ticketNumber: ticketNumber,
      status: status ?? this.status,
      validFrom: validFrom,
      validUntil: validUntil,
      usedAt: usedAt ?? this.usedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
      qrPayload: clearQr ? null : (qrPayload ?? this.qrPayload),
      booking: booking,
      support: support,
    );
  }

  factory Ticket.fromJson(Object? raw) {
    final j = asJson(raw);
    return Ticket(
      id: str(j['id']),
      ticketNumber: str(j['ticket_number']),
      status: ticketStatusFrom(strOrNull(j['status'])),
      validFrom: dt(j['valid_from']),
      validUntil: dt(j['valid_until']),
      usedAt: dt(j['used_at']),
      createdAt: dt(j['created_at']),
      updatedAt: dt(j['updated_at']),
      qrPayload: strOrNull(j['qr_payload']),
      booking: j['booking'] == null ? null : Booking.fromJson(j['booking']),
      support: j['support'] == null ? null : SupportInfo.fromJson(j['support']),
    );
  }
}

class TicketStatusSnapshot {
  const TicketStatusSnapshot({
    required this.id,
    required this.status,
    this.usedAt,
    this.updatedAt,
  });
  final String id;
  final TicketStatus status;
  final DateTime? usedAt;
  final DateTime? updatedAt;

  factory TicketStatusSnapshot.fromJson(Object? raw) {
    final j = asJson(raw);
    return TicketStatusSnapshot(
      id: str(j['id']),
      status: ticketStatusFrom(strOrNull(j['status'])),
      usedAt: dt(j['used_at']),
      updatedAt: dt(j['updated_at']),
    );
  }
}

class TicketCounts {
  const TicketCounts(
      {this.upcoming = 0, this.used = 0, this.cancelled = 0, this.expired = 0});
  final int upcoming;
  final int used;
  final int cancelled;
  final int expired;

  int of(String tab) => switch (tab) {
        'upcoming' => upcoming,
        'used' => used,
        'cancelled' => cancelled,
        'expired' => expired,
        _ => 0,
      };

  factory TicketCounts.fromJson(Object? raw) {
    final j = asJson(raw);
    return TicketCounts(
      upcoming: integer(j['upcoming']),
      used: integer(j['used']),
      cancelled: integer(j['cancelled']),
      expired: integer(j['expired']),
    );
  }
}

class TicketPage {
  const TicketPage({this.items = const [], this.total = 0, this.counts});
  final List<Ticket> items;
  final int total;
  final TicketCounts? counts;

  factory TicketPage.fromJson(Object? raw) {
    final j = asJson(raw);
    return TicketPage(
      items: asJsonList(j['items']).map(Ticket.fromJson).toList(),
      total: integer(j['total']),
      counts: j['counts'] == null ? null : TicketCounts.fromJson(j['counts']),
    );
  }
}

/// `POST /payments/verify` returns Booking + `ticket`.
class VerifiedBooking {
  const VerifiedBooking({required this.booking, this.ticket});
  final Booking booking;
  final Ticket? ticket;

  factory VerifiedBooking.fromJson(Object? raw) {
    final j = asJson(raw);
    return VerifiedBooking(
      booking: Booking.fromJson(j),
      ticket: j['ticket'] == null ? null : Ticket.fromJson(j['ticket']),
    );
  }
}
