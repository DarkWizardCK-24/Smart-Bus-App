import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/core/models/conductor.dart';
import 'package:smartbus/core/models/trip.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/animations/fade_slide_in.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/screens/conductor/widgets/current_trip_card.dart';
import 'package:smartbus/ui/screens/conductor/widgets/recent_scans.dart';
import 'package:smartbus/ui/screens/conductor/widgets/sharing_panel.dart';
import 'package:smartbus/ui/screens/conductor/widgets/stat_tile.dart';
import 'package:smartbus/ui/screens/conductor/widgets/trip_tile.dart';
import 'package:smartbus/ui/widgets/app_card.dart';
import 'package:smartbus/ui/widgets/empty_state.dart';
import 'package:smartbus/ui/widgets/gradient_button.dart';
import 'package:smartbus/ui/widgets/section_header.dart';

class DashboardBody extends StatelessWidget {
  const DashboardBody({super.key, required this.data, required this.busy, required this.onStart, required this.onComplete});
  final ConductorDashboard data;
  final bool busy;
  final void Function(Trip) onStart;
  final void Function(Trip) onComplete;

  @override
  Widget build(BuildContext context) {
    final trip = data.currentTrip;
    return Padding(
      padding: const EdgeInsets.all(Space.sm),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (trip == null)
          const AppCard(
            child: SizedBox(
              height: 260,
              child: EmptyState(
                title: 'No trip assigned right now',
                message: 'Your assigned trips for today will appear here.',
                illustration: AppAssets.conductorScan,
                fallbackIcon: Icons.event_busy_rounded,
              ),
            ),
          )
        else ...[
          FadeSlideIn(
            child: CurrentTripCard(trip: trip, busy: busy, onStart: onStart, onComplete: onComplete),
          ),
          const SizedBox(height: Space.sm),
          GradientButton(
            label: 'Scan ticket',
            icon: Icons.qr_code_scanner_rounded,
            height: 54,
            onPressed: trip.isCancelled || trip.isCompleted ? null : () => context.push(Routes.scan(trip.id)),
          ),
          if (trip.isInProgress) ...[
            const SizedBox(height: Space.sm),
            FadeSlideIn(
              index: 1,
              child: SharingPanel(trip: trip, intervalSeconds: data.trackingIntervalSeconds),
            ),
          ],
        ],
        const SizedBox(height: Space.sm),
        Row(children: [
          StatTile(label: 'Scans today', value: data.scansToday, color: AppColors.royal, icon: Icons.qr_code_rounded),
          const SizedBox(width: Space.xs),
          StatTile(label: 'Valid', value: data.validToday, color: AppColors.success, icon: Icons.check_circle_outline),
          const SizedBox(width: Space.xs),
          StatTile(label: 'Rejected', value: data.rejectedToday, color: AppColors.error, icon: Icons.block_rounded),
        ]),
        SectionHeader("Today's trips", padding: const EdgeInsets.fromLTRB(4, Space.md, 4, Space.xs)),
        if (data.todayTrips.isEmpty)
          AppCard(child: Text('No trips assigned today.', style: Theme.of(context).textTheme.bodyMedium))
        else
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(children: [for (final t in data.todayTrips) TripTile(trip: t)]),
          ),
        SectionHeader('Recent scans', padding: const EdgeInsets.fromLTRB(4, Space.md, 4, Space.xs)),
        RecentScans(fallback: data.recentScans),
        const SizedBox(height: Space.xl),
      ]),
    );
  }
}
