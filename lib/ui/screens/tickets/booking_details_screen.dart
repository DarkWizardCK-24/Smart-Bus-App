import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/booking.dart';
import 'package:smartbus/core/providers/app_providers.dart';
import 'package:smartbus/core/providers/ticket_providers.dart';
import 'package:smartbus/core/services/api_exception.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/animations/fade_slide_in.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/screens/tickets/widgets/booking_fare_card.dart';
import 'package:smartbus/ui/screens/tickets/widgets/booking_summary_card.dart';
import 'package:smartbus/ui/screens/tickets/widgets/cancel_booking_dialog.dart';
import 'package:smartbus/ui/screens/tickets/widgets/cancellation_card.dart';
import 'package:smartbus/ui/screens/tickets/widgets/payments_card.dart';
import 'package:smartbus/ui/widgets/content_width.dart';
import 'package:smartbus/ui/widgets/error_state.dart';
import 'package:smartbus/ui/widgets/gradient_button.dart';
import 'package:smartbus/ui/widgets/skeletons.dart';
import 'package:smartbus/ui/widgets/toast/app_toast.dart';

class BookingDetailsScreen extends ConsumerWidget {
  const BookingDetailsScreen({super.key, required this.bookingId});
  final String bookingId;

  Future<void> _cancel(BuildContext context, WidgetRef ref, Booking b) async {
    final reason = await showCancelBookingDialog(context, b.cancellation);
    if (reason == null || !context.mounted) return;
    try {
      await ref.read(bookingRepositoryProvider).cancelBooking(b.id, reason: reason);
      ref.invalidate(bookingDetailProvider(bookingId));
      for (final s in const ['upcoming', 'cancelled']) {
        ref.invalidate(myTicketsProvider(s));
      }
      if (b.ticketId != null) ref.invalidate(ticketProvider(b.ticketId!));
      if (context.mounted) AppToast.success(context, 'Booking cancelled.');
    } catch (e) {
      if (context.mounted) AppToast.error(context, ApiException.from(e).message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(bookingDetailProvider(bookingId));
    return Scaffold(
      appBar: AppBar(title: const Text('Booking details')),
      body: async.when(
        loading: () => const SkeletonList(count: 3),
        error: (e, _) => ErrorState(
          message: ApiException.from(e).message,
          onRetry: () => ref.invalidate(bookingDetailProvider(bookingId)),
        ),
        data: (b) {
          final sections = <Widget>[
            BookingSummaryCard(booking: b),
            BookingFareCard(booking: b),
            if (b.payments.isNotEmpty) PaymentsCard(payments: b.payments),
            if (b.cancellation != null && b.isConfirmed)
              CancellationCard(quote: b.cancellation!, onCancel: () => _cancel(context, ref, b)),
            if (b.ticketId != null)
              GradientButton(
                label: 'View ticket',
                icon: Icons.confirmation_number_outlined,
                onPressed: () => context.push(Routes.ticket(b.ticketId!)),
              ),
          ];
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(bookingDetailProvider(bookingId)),
            child: ListView.separated(
              padding: const EdgeInsets.all(Space.md),
              itemCount: sections.length,
              separatorBuilder: (_, _) => const SizedBox(height: Space.md),
              itemBuilder: (_, i) => ContentWidth(
                child: SizedBox(
                  width: double.infinity,
                  child: FadeSlideIn(index: i, child: sections[i]),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
