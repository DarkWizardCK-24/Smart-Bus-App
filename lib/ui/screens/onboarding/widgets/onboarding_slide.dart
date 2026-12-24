import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/app_assets.dart';

class OnboardingSlide {
  const OnboardingSlide(this.asset, this.icon, this.title, this.body);
  final String asset;
  final IconData icon;
  final String title;
  final String body;
}

const onboardingSlides = [
  OnboardingSlide(AppAssets.onboardingSearch, Icons.search_rounded, 'Find your bus in seconds',
      'Search by city, stop or bus number and compare timings, fares and AC / Non-AC buses.'),
  OnboardingSlide(AppAssets.onboardingMap, Icons.map_rounded, 'Follow the route live',
      'See every stop on the map and track your bus when the conductor is sharing its location.'),
  OnboardingSlide(AppAssets.onboardingTicket, Icons.qr_code_2_rounded, 'Tap, pay, ride',
      'Pay securely and show the QR ticket on your phone. No paper, no queues.'),
];
