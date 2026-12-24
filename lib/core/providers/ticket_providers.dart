import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartbus/core/models/account.dart';
import 'package:smartbus/core/models/booking.dart';
import 'package:smartbus/core/models/ticket.dart';
import 'package:smartbus/core/providers/app_providers.dart';

final myTicketsProvider =
    FutureProvider.autoDispose.family<TicketPage, String>((ref, status) {
  return ref.read(bookingRepositoryProvider).myTickets(status);
});

final ticketProvider = FutureProvider.autoDispose.family<Ticket, String>((ref, id) {
  return ref.read(bookingRepositoryProvider).ticket(id);
});

final bookingDetailProvider =
    FutureProvider.autoDispose.family<Booking, String>((ref, id) {
  return ref.read(bookingRepositoryProvider).booking(id);
});

final myBookingsProvider = FutureProvider.autoDispose<List<Booking>>((ref) {
  return ref.read(bookingRepositoryProvider).myBookings();
});

final notificationsProvider = FutureProvider.autoDispose<NotificationPage>((ref) {
  return ref.read(profileRepositoryProvider).notifications();
});
