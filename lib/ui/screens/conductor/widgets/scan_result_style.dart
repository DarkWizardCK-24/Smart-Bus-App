import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/core/models/conductor.dart';
import 'package:smartbus/core/themes/tokens.dart';

/// Visual treatment of a backend validation result (unit tested).
class ScanResultStyle {
  const ScanResultStyle({
    required this.title,
    required this.color,
    required this.soft,
    required this.icon,
    this.lottie,
  });
  final String title;
  final Color color;
  final Color soft;
  final IconData icon;
  final String? lottie;

  static ScanResultStyle of(ScanResultKind kind) => switch (kind) {
        ScanResultKind.valid => const ScanResultStyle(
            title: 'TICKET VERIFIED',
            color: AppColors.success,
            soft: AppColors.successSoft,
            icon: Icons.check_circle_rounded,
            lottie: AppAssets.lottieSuccessCheck,
          ),
        ScanResultKind.alreadyUsed => const ScanResultStyle(
            title: 'ALREADY USED',
            color: AppColors.warning,
            soft: AppColors.warningSoft,
            icon: Icons.warning_amber_rounded,
          ),
        ScanResultKind.wrongTrip => const ScanResultStyle(
            title: 'Ticket not valid for this journey',
            color: AppColors.error,
            soft: AppColors.errorSoft,
            icon: Icons.alt_route_rounded,
            lottie: AppAssets.lottieErrorCross,
          ),
        ScanResultKind.expired => const ScanResultStyle(
            title: 'TICKET EXPIRED',
            color: AppColors.error,
            soft: AppColors.errorSoft,
            icon: Icons.hourglass_disabled_rounded,
            lottie: AppAssets.lottieErrorCross,
          ),
        ScanResultKind.cancelled => const ScanResultStyle(
            title: 'TICKET CANCELLED',
            color: AppColors.error,
            soft: AppColors.errorSoft,
            icon: Icons.cancel_rounded,
            lottie: AppAssets.lottieErrorCross,
          ),
        ScanResultKind.notYetValid => const ScanResultStyle(
            title: 'NOT YET VALID',
            color: AppColors.warning,
            soft: AppColors.warningSoft,
            icon: Icons.schedule_rounded,
          ),
        ScanResultKind.invalid => const ScanResultStyle(
            title: 'INVALID TICKET',
            color: AppColors.error,
            soft: AppColors.errorSoft,
            icon: Icons.gpp_bad_rounded,
            lottie: AppAssets.lottieErrorCross,
          ),
      };
}
