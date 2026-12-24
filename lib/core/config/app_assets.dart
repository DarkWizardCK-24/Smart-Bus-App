import 'package:flutter/services.dart';

/// Every bundled asset path, by its agreed name.
class AppAssets {
  const AppAssets._();

  // Brand
  static const logo = 'assets/brand/logo.svg';
  static const logoWhite = 'assets/brand/logo_white.svg';
  static const logoMark = 'assets/brand/logo_mark.svg';
  static const appIcon = 'assets/brand/app_icon.png';

  // Illustrations
  static const heroBus = 'assets/illustrations/hero_bus.svg';
  static const onboardingSearch = 'assets/illustrations/onboarding_search.svg';
  static const onboardingMap = 'assets/illustrations/onboarding_map.svg';
  static const onboardingTicket = 'assets/illustrations/onboarding_ticket.svg';
  static const emptySearch = 'assets/illustrations/empty_search.svg';
  static const emptyTickets = 'assets/illustrations/empty_tickets.svg';
  static const noTracking = 'assets/illustrations/no_tracking.svg';
  static const error = 'assets/illustrations/error.svg';
  static const busSideAc = 'assets/illustrations/bus_side_ac.svg';
  static const busSideNonAc = 'assets/illustrations/bus_side_nonac.svg';
  static const conductorScan = 'assets/illustrations/conductor_scan.svg';

  // Lottie
  static const lottieBusLoading = 'assets/lottie/bus_loading.json';
  static const lottieSuccessCheck = 'assets/lottie/success_check.json';
  static const lottieTicketVerified = 'assets/lottie/ticket_verified.json';
  static const lottieErrorCross = 'assets/lottie/error_cross.json';
  static const lottieScanLine = 'assets/lottie/scan_line.json';
  static const lottieLocationPulse = 'assets/lottie/location_pulse.json';
  static const lottiePaymentProcessing =
      'assets/lottie/payment_processing.json';
  static const lottieLiveDot = 'assets/lottie/live_dot.json';
}

/// Knows which assets were actually bundled, so widgets can fall back to an
/// icon instead of throwing when a design file has not been delivered yet.
class AssetRegistry {
  AssetRegistry._();

  static Set<String>? _available;

  /// Loads the asset manifest. Safe to call more than once.
  static Future<void> init([AssetBundle? bundle]) async {
    try {
      final manifest =
          await AssetManifest.loadFromAssetBundle(bundle ?? rootBundle);
      _available = manifest.listAssets().toSet();
    } catch (_) {
      _available = null; // unknown: try to load and rely on error builders
    }
  }

  /// For tests: pretend exactly these assets exist.
  static void debugSet(Set<String>? assets) => _available = assets;

  /// True when bundled, or when we could not read the manifest.
  static bool has(String path) => _available?.contains(path) ?? true;
}
