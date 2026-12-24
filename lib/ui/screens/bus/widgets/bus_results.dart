import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/core/models/trip.dart';
import 'package:smartbus/core/services/api_exception.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/animations/fade_slide_in.dart';
import 'package:smartbus/ui/screens/bus/widgets/bus_trips_card.dart';
import 'package:smartbus/ui/widgets/content_width.dart';
import 'package:smartbus/ui/widgets/empty_state.dart';
import 'package:smartbus/ui/widgets/error_state.dart';
import 'package:smartbus/ui/widgets/skeletons.dart';

/// Loading, error, empty and list states for a bus-number search.
class BusResults extends StatelessWidget {
  const BusResults({super.key, required this.future, required this.onRetry});
  final Future<List<BusWithTrips>>? future;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (future == null) {
      return const EmptyState(
        title: 'Find a specific bus',
        message: 'Enter the number painted on the bus to see its trips and live location.',
        illustration: AppAssets.heroBus,
        fallbackIcon: Icons.directions_bus_rounded,
      );
    }
    return FutureBuilder<List<BusWithTrips>>(
      future: future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const ContentWidth(child: SkeletonList(count: 2, itemHeight: 220));
        }
        if (snap.hasError) {
          return ErrorState(message: ApiException.from(snap.error!).message, onRetry: onRetry);
        }
        final items = snap.data ?? const [];
        if (items.isEmpty) {
          return const EmptyState(
            title: 'No bus with that number',
            message: 'Check the number and try again.',
          );
        }
        return ListView(
          padding: const EdgeInsets.all(Space.md),
          children: [
            for (final (i, b) in items.indexed)
              ContentWidth(child: FadeSlideIn(index: i, child: BusTripsCard(item: b))),
          ],
        );
      },
    );
  }
}
