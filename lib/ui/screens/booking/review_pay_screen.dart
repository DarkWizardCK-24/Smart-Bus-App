import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/data/booking_repository.dart';
import 'package:smartbus/core/models/booking.dart';
import 'package:smartbus/core/providers/app_providers.dart';
import 'package:smartbus/core/providers/auth_controller.dart';
import 'package:smartbus/core/providers/booking_draft_provider.dart';
import 'package:smartbus/core/providers/ticket_providers.dart';
import 'package:smartbus/core/services/api_exception.dart';
import 'package:smartbus/core/services/payment_gateway.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/animations/fade_slide_in.dart';
import 'package:smartbus/ui/animations/reveal.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/screens/booking/widgets/fare_summary_card.dart';
import 'package:smartbus/ui/screens/booking/widgets/journey_summary_card.dart';
import 'package:smartbus/ui/screens/booking/widgets/payment_mode_notice.dart';
import 'package:smartbus/ui/screens/booking/widgets/payment_progress_overlay.dart';
import 'package:smartbus/ui/screens/booking/widgets/payment_simulator_sheet.dart';
import 'package:smartbus/ui/widgets/bottom_action_bar.dart';
import 'package:smartbus/ui/widgets/content_width.dart';
import 'package:smartbus/ui/widgets/empty_state.dart';
import 'package:smartbus/ui/widgets/error_notice.dart';
import 'package:smartbus/ui/widgets/gradient_button.dart';
import 'package:uuid/uuid.dart';

enum _Phase { idle, booking, paying, verifying, pending }

class ReviewPayScreen extends ConsumerStatefulWidget {
  const ReviewPayScreen({super.key});

  @override
  ConsumerState<ReviewPayScreen> createState() => _ReviewPayScreenState();
}

class _ReviewPayScreenState extends ConsumerState<ReviewPayScreen> {
  String _idempotencyKey = const Uuid().v4();
  Booking? _booking;
  _Phase _phase = _Phase.idle;
  String? _error;
  bool _expired = false;

  BookingRepository get _repo => ref.read(bookingRepositoryProvider);

  void _set(_Phase p, {String? error}) {
    if (!mounted) return;
    setState(() {
      _phase = p;
      _error = error;
    });
  }

  Future<void> _pay() async {
    final draft = ref.read(bookingDraftProvider);
    if (draft == null) return;
    _set(_Phase.booking);
    try {
      // Reuse a pending booking on retry; the idempotency key also guards
      // against duplicate bookings if a request is retried.
      var booking = _booking;
      if (booking == null || !booking.isPendingPayment) {
        booking = await _repo.createBooking(draft.selection, draft.counts, idempotencyKey: _idempotencyKey);
        _booking = booking;
      }
      final order = await _repo.createOrder(booking.id);
      _set(_Phase.paying);

      PaymentProof proof;
      if (useDevSimulator(order.mode)) {
        if (!mounted) return;
        final ok = await showPaymentSimulatorSheet(context, amountPaise: order.amountPaise, reference: order.bookingRef);
        if (ok == null) {
          _set(_Phase.idle, error: 'Payment not completed. You can try again.');
          return;
        }
        try {
          proof = await _repo.devSimulate(booking.id, order.orderId, success: ok);
        } on SimulatedPaymentFailure catch (f) {
          await _reportFailure(booking.id, order.orderId, f.code, f.description);
          _set(_Phase.idle, error: '${f.description} No money was taken. Please try again.');
          return;
        }
      } else {
        try {
          proof = await openRazorpayCheckout(order, prefill: ref.read(authControllerProvider).profile);
        } on CheckoutFailure catch (f) {
          await _reportFailure(booking.id, order.orderId, f.code, f.message);
          _set(_Phase.idle, error: f.cancelled ? 'Payment cancelled. You can try again.' : '${f.message} Please try again.');
          return;
        }
      }

      _set(_Phase.verifying);
      final verified = await _repo.verifyPayment(booking.id, proof);
      _onConfirmed(verified.booking, verified.ticket?.id ?? verified.booking.ticketId);
    } on ApiException catch (e) {
      await _handleApiError(e);
    } catch (e) {
      _set(_Phase.idle, error: ApiException.from(e).message);
    }
  }

  Future<void> _reportFailure(String bookingId, String orderId, String code, String description) async {
    try {
      await _repo.reportFailure(bookingId, orderId, code: code, description: description);
    } catch (_) {
      // Best effort; the booking simply stays pending.
    }
  }

  Future<void> _handleApiError(ApiException e) async {
    switch (e.code) {
      case 'payment_pending':
        _set(_Phase.pending);
        await _pollUntilConfirmed();
      case 'booking_expired':
        setState(() {
          _expired = true;
          _booking = null;
          _idempotencyKey = const Uuid().v4();
        });
        _set(_Phase.idle, error: e.message);
      case 'already_paid':
        if (_booking != null) {
          final b = await _repo.booking(_booking!.id);
          _onConfirmed(b, b.ticketId);
        }
      case 'invalid_signature':
        _set(_Phase.idle, error: 'We could not verify this payment. If money was debited it will be refunded. Please try again.');
      default:
        _set(_Phase.idle, error: e.message);
    }
  }

  Future<void> _pollUntilConfirmed() async {
    final id = _booking?.id;
    if (id == null) return;
    for (var i = 0; i < 20 && mounted; i++) {
      await Future<void>.delayed(const Duration(seconds: 3));
      try {
        final b = await _repo.booking(id);
        if (b.isConfirmed) {
          _onConfirmed(b, b.ticketId);
          return;
        }
        if (!b.isPendingPayment) {
          _set(_Phase.idle, error: 'Payment was not completed (${bookingStatusLabel(b.status)}).');
          return;
        }
      } catch (_) {}
    }
    _set(_Phase.idle,
        error: 'Your payment is still being confirmed. Check My Tickets in a few minutes — you will not be charged twice.');
  }

  void _onConfirmed(Booking booking, String? ticketId) {
    if (!mounted) return;
    ref.invalidate(myTicketsProvider('upcoming'));
    ref.read(bookingDraftProvider.notifier).clear();
    if (ticketId == null) {
      context.go(Routes.tickets);
      return;
    }
    context.go(Routes.bookingSuccess(ticketId));
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(bookingDraftProvider);
    final t = Theme.of(context).textTheme;
    final config = ref.watch(configProvider);
    if (draft == null || draft.quote == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Review & pay')),
        body: EmptyState(
          title: 'Nothing to pay for',
          message: 'Start a new search to book a journey.',
          actionLabel: 'Go home',
          onAction: () => context.go(Routes.home),
        ),
      );
    }
    final q = draft.quote!;
    final busy = _phase != _Phase.idle;

    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(title: const Text('Review & pay')),
        body: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.all(Space.md),
              children: [
                ContentWidth(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FadeSlideIn(child: JourneySummaryCard(draft: draft)),
                      const SizedBox(height: Space.md),
                      FadeSlideIn(index: 1, child: FareSummaryCard(quote: q)),
                      const SizedBox(height: Space.md),
                      FadeSlideIn(index: 2, child: PaymentModeNotice(paymentsMode: config.paymentsMode)),
                      Reveal(
                        child: _error == null
                            ? null
                            : Padding(
                                padding: const EdgeInsets.only(top: Space.md),
                                child: ErrorNotice(_error!),
                              ),
                      ),
                      if (_expired) ...[
                        const SizedBox(height: Space.sm),
                        Text('Your previous reservation expired; paying again creates a fresh booking.',
                            style: t.bodySmall),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (_phase == _Phase.verifying || _phase == _Phase.pending)
              Positioned.fill(child: PaymentProgressOverlay(pending: _phase == _Phase.pending)),
          ],
        ),
        bottomNavigationBar: BottomActionBar(
          child: GradientButton(
            label: _error == null ? 'Pay ${Fmt.money(q.totalPaise)}' : 'Retry payment · ${Fmt.money(q.totalPaise)}',
            icon: Icons.lock_rounded,
            loading: busy,
            onPressed: config.paymentsDisabled ? null : _pay,
          ),
        ),
      ),
    );
  }
}
