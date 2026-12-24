import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/core/models/trip.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/widgets/app_media.dart';

/// Age in seconds of the last report, advanced locally since [fetchedAt].
int? reportAge(TrackingState? s, DateTime? fetchedAt, DateTime now) {
  final base = s?.lastLocation?.ageSeconds;
  if (base == null || fetchedAt == null) return base;
  return base + now.difference(fetchedAt).inSeconds;
}

/// "Live · updated 8s ago" / "Last seen 4m ago" / "Tracking unavailable"…
class TrackingChip extends StatefulWidget {
  const TrackingChip({super.key, required this.state, this.fetchedAt});
  final TrackingState? state;
  final DateTime? fetchedAt;

  @override
  State<TrackingChip> createState() => _TrackingChipState();
}

class _TrackingChipState extends State<TrackingChip> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final age = reportAge(s, widget.fetchedAt, DateTime.now());
    final (Color bg, Color fg, Widget lead, String text) = switch (s?.status) {
      TrackingStatus.live => (
          AppColors.successSoft,
          AppColors.success,
          const AppLottie(AppAssets.lottieLiveDot, width: 18, height: 18,
              fallback: Icon(Icons.circle, size: 10, color: AppColors.success)),
          age == null ? 'Live' : 'Live · updated ${Fmt.ago(age)}',
        ),
      TrackingStatus.stale => (
          AppColors.warningSoft,
          AppColors.warning,
          const Icon(Icons.history_rounded, size: 16, color: AppColors.warning),
          age == null ? 'Last seen a while ago' : 'Last seen ${Fmt.ago(age)}',
        ),
      TrackingStatus.completed => (
          AppColors.blueGrey,
          AppColors.textSecondary,
          const Icon(Icons.check_circle_outline_rounded, size: 16, color: AppColors.textSecondary),
          'Trip completed',
        ),
      TrackingStatus.cancelled => (
          AppColors.errorSoft,
          AppColors.error,
          const Icon(Icons.cancel_outlined, size: 16, color: AppColors.error),
          'Trip cancelled',
        ),
      _ => (
          AppColors.white,
          AppColors.textSecondary,
          const Icon(Icons.location_disabled_rounded, size: 16, color: AppColors.textSecondary),
          s == null ? 'Checking live location…' : 'Tracking unavailable',
        ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(Radii.pill),
        boxShadow: Shadows.card,
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        lead,
        const SizedBox(width: 6),
        Text(text,
            style: TextStyle(
                fontFamily: Fonts.body, fontSize: 12.5, fontWeight: FontWeight.w700, color: fg)),
      ]),
    );
  }
}
