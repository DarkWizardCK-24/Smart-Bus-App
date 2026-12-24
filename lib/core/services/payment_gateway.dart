import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:smartbus/core/models/account.dart';
import 'package:smartbus/core/models/booking.dart';

class CheckoutFailure implements Exception {
  const CheckoutFailure({required this.code, required this.message, this.cancelled = false});
  final String code;
  final String message;
  final bool cancelled;
  @override
  String toString() => message;
}

/// Razorpay Checkout runs only on Android and iOS.
bool get razorpaySupported =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// True when the app must use the clearly-labelled dev simulator.
bool useDevSimulator(String mode) => mode == 'dev_simulator' || !razorpaySupported;

/// Opens Razorpay Checkout and resolves with the three proof fields.
Future<PaymentProof> openRazorpayCheckout(PaymentOrder order, {Profile? prefill}) {
  final completer = Completer<PaymentProof>();
  final rp = Razorpay();
  void done() => Future<void>.delayed(const Duration(milliseconds: 100), rp.clear);

  rp.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse r) {
    if (!completer.isCompleted) {
      completer.complete(PaymentProof(
        orderId: r.orderId ?? order.orderId,
        paymentId: r.paymentId ?? '',
        signature: r.signature ?? '',
      ));
    }
    done();
  });
  rp.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse r) {
    if (!completer.isCompleted) {
      completer.completeError(CheckoutFailure(
        code: 'razorpay_${r.code ?? 'error'}',
        message: r.code == Razorpay.PAYMENT_CANCELLED
            ? 'Payment was cancelled.'
            : (r.message?.isNotEmpty == true ? r.message! : 'Payment failed.'),
        cancelled: r.code == Razorpay.PAYMENT_CANCELLED,
      ));
    }
    done();
  });
  rp.on(Razorpay.EVENT_EXTERNAL_WALLET, (ExternalWalletResponse r) {
    // The wallet app completes the payment; the backend confirms via webhook.
  });

  rp.open({
    'key': order.keyId,
    'order_id': order.orderId,
    'amount': order.amountPaise,
    'currency': order.currency,
    'name': order.name ?? 'SmartBus',
    'description': order.description ?? order.bookingRef,
    'prefill': {
      if (prefill?.email != null) 'email': prefill!.email,
      if (prefill?.phone != null) 'contact': prefill!.phone,
      if (prefill?.fullName != null) 'name': prefill!.fullName,
    },
    'theme': {'color': '#2563EB'},
  });
  return completer.future;
}
