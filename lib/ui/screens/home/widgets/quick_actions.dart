import 'package:smartbus/core/providers/ticket_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/catalog.dart';
import 'package:smartbus/core/models/place.dart';
import 'package:smartbus/core/providers/app_providers.dart';
import 'package:smartbus/core/providers/search_providers.dart';
import 'package:smartbus/core/services/api_exception.dart';
import 'package:smartbus/core/services/location_service.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/animations/reveal.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/screens/home/widgets/action_tile.dart';
import 'package:smartbus/ui/screens/home/widgets/location_error_row.dart';
import 'package:smartbus/ui/screens/home/widgets/nearby_stops.dart';
import 'package:smartbus/ui/widgets/toast/app_toast.dart';

/// Icon shortcuts (bus number, near me, tracking) + nearby stop chips.
class QuickActions extends ConsumerStatefulWidget {
  const QuickActions({super.key});

  @override
  ConsumerState<QuickActions> createState() => _QuickActionsState();
}

class _QuickActionsState extends ConsumerState<QuickActions> {
  bool _locating = false;
  List<Stop>? _nearby;
  String? _locError;
  LocationIssue? _issue;

  Future<void> _locate() async {
    setState(() {
      _locating = true;
      _locError = null;
      _issue = null;
    });
    try {
      final pos = await currentPosition();
      final stops = await ref.read(catalogRepositoryProvider).nearbyStops(pos.latitude, pos.longitude);
      if (mounted) setState(() => _nearby = stops);
    } on LocationFailure catch (e) {
      if (mounted) {
        setState(() {
          _locError = e.message;
          _issue = e.issue;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _locError = ApiException.from(e).message);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _track() {
    final upcoming = ref.read(myTicketsProvider('upcoming')).value;
    final b = upcoming?.items.isNotEmpty == true ? upcoming!.items.first.booking : null;
    if (b != null) {
      context.push(Routes.trip(b.tripId, view: true));
    } else {
      AppToast.info(context, 'Find your bus by number to track it live.');
      context.push(Routes.busNumber);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            ActionTile(
              icon: Icons.pin_outlined,
              label: 'Bus number',
              tooltip: 'Search by bus number',
              color: AppColors.royal,
              background: AppColors.softBlue,
              onTap: () => context.push(Routes.busNumber),
            ),
            const SizedBox(width: Space.sm),
            ActionTile(
              icon: Icons.my_location_rounded,
              label: 'Near me',
              tooltip: 'Use my location',
              color: AppColors.success,
              background: AppColors.successSoft,
              loading: _locating,
              onTap: _locating ? null : _locate,
            ),
            const SizedBox(width: Space.sm),
            ActionTile(
              icon: Icons.sensors_rounded,
              label: 'Track bus',
              tooltip: 'Live tracking',
              color: AppColors.warning,
              background: AppColors.marigoldSoft,
              onTap: _track,
            ),
          ]),
          Reveal(
            child: _locError == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(top: Space.xs),
                    child: LocationErrorRow(message: _locError!, issue: _issue),
                  ),
          ),
          Reveal(
            child: _nearby == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(top: Space.sm),
                    child: NearbyStops(
                      stops: _nearby!,
                      onSelected: (s) {
                        ref.read(journeyFormProvider.notifier).setFrom(Place.stop(s));
                        AppToast.success(context, 'Starting from ${s.name}');
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
