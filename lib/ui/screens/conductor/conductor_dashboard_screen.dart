import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/trip.dart';
import 'package:smartbus/core/providers/app_providers.dart';
import 'package:smartbus/core/providers/conductor_providers.dart';
import 'package:smartbus/core/providers/location_sharing.dart';
import 'package:smartbus/core/services/api_exception.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/screens/conductor/widgets/complete_trip_dialog.dart';
import 'package:smartbus/ui/screens/conductor/widgets/dashboard_body.dart';
import 'package:smartbus/ui/screens/conductor/widgets/dashboard_header.dart';
import 'package:smartbus/ui/widgets/content_width.dart';
import 'package:smartbus/ui/widgets/error_state.dart';
import 'package:smartbus/ui/widgets/skeletons.dart';
import 'package:smartbus/ui/widgets/toast/app_toast.dart';

class ConductorDashboardScreen extends ConsumerStatefulWidget {
  const ConductorDashboardScreen({super.key});

  @override
  ConsumerState<ConductorDashboardScreen> createState() => _ConductorDashboardScreenState();
}

class _ConductorDashboardScreenState extends ConsumerState<ConductorDashboardScreen> {
  bool _busy = false;

  Future<void> _tripAction(Trip trip, {required bool start, required int interval}) async {
    if (!start) {
      if (!await confirmCompleteTrip(context) || !mounted) return;
    }
    setState(() => _busy = true);
    final repo = ref.read(conductorRepositoryProvider);
    try {
      if (start) {
        await repo.startTrip(trip.id);
        await ref.read(locationSharingProvider.notifier).start(trip.id, intervalSeconds: interval);
      } else {
        ref.read(locationSharingProvider.notifier).stop();
        await repo.completeTrip(trip.id);
      }
      ref.invalidate(conductorDashboardProvider);
      if (mounted) AppToast.success(context, start ? 'Trip started. Have a safe journey!' : 'Trip completed.');
    } catch (e) {
      if (mounted) AppToast.error(context, ApiException.from(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(conductorDashboardProvider);
    // Auto-resume sharing for an in-progress trip.
    ref.listen(conductorDashboardProvider, (_, next) {
      final d = next.value;
      final trip = d?.currentTrip;
      final sharing = ref.read(locationSharingProvider);
      if (trip != null && trip.isInProgress && sharing.phase == SharingPhase.off) {
        ref.read(locationSharingProvider.notifier).start(trip.id, intervalSeconds: d!.trackingIntervalSeconds);
      } else if (trip != null && !trip.isInProgress && sharing.tripId == trip.id) {
        ref.read(locationSharingProvider.notifier).stop();
      }
    });

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(conductorDashboardProvider);
          ref.invalidate(recentScansProvider);
          try {
            await ref.read(conductorDashboardProvider.future);
          } catch (_) {}
        },
        child: CustomScrollView(slivers: [
          const SliverToBoxAdapter(child: DashboardHeader()),
          SliverToBoxAdapter(
            child: ContentWidth(
              child: async.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(Space.md),
                  child: Column(children: [
                    SkeletonCard(height: 220),
                    SizedBox(height: Space.md),
                    SkeletonCard(height: 120),
                  ]),
                ),
                error: (e, _) => SizedBox(
                  height: 420,
                  child: ErrorState(
                    message: ApiException.from(e).message,
                    onRetry: () => ref.invalidate(conductorDashboardProvider),
                  ),
                ),
                data: (d) => DashboardBody(
                  data: d,
                  busy: _busy,
                  onStart: (t) => _tripAction(t, start: true, interval: d.trackingIntervalSeconds),
                  onComplete: (t) => _tripAction(t, start: false, interval: d.trackingIntervalSeconds),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
