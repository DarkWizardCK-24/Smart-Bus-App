import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/booking_draft.dart';
import 'package:smartbus/core/models/catalog.dart';
import 'package:smartbus/core/models/trip.dart';
import 'package:smartbus/core/providers/app_providers.dart';
import 'package:smartbus/core/providers/booking_draft_provider.dart';
import 'package:smartbus/core/providers/trip_providers.dart';
import 'package:smartbus/core/services/api_exception.dart';
import 'package:smartbus/core/services/location_service.dart';
import 'package:smartbus/core/services/tracking_poller.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/core/utils/route_geometry.dart';
import 'package:smartbus/core/utils/stop_selection.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/screens/trip/widgets/my_location_button.dart';
import 'package:smartbus/ui/screens/trip/widgets/simplified_route_chip.dart';
import 'package:smartbus/ui/screens/trip/widgets/stop_selection_hint.dart';
import 'package:smartbus/ui/screens/trip/widgets/stop_sheet.dart';
import 'package:smartbus/ui/screens/trip/widgets/tracking_chip.dart';
import 'package:smartbus/ui/screens/trip/widgets/trip_header.dart';
import 'package:smartbus/ui/screens/trip/widgets/trip_map.dart';
import 'package:smartbus/ui/widgets/bottom_action_bar.dart';
import 'package:smartbus/ui/widgets/bus_loader.dart';
import 'package:smartbus/ui/widgets/content_width.dart';
import 'package:smartbus/ui/widgets/error_state.dart';
import 'package:smartbus/ui/widgets/gradient_button.dart';
import 'package:smartbus/ui/widgets/stop_timeline.dart';
import 'package:smartbus/ui/widgets/toast/app_toast.dart';

class TripMapScreen extends ConsumerStatefulWidget {
  const TripMapScreen({
    super.key,
    required this.tripId,
    this.initialBoardingStopId,
    this.initialDestinationStopId,
    this.viewOnly = false,
  });

  final String tripId;
  final String? initialBoardingStopId;
  final String? initialDestinationStopId;
  final bool viewOnly;

  @override
  ConsumerState<TripMapScreen> createState() => _TripMapScreenState();
}

class _TripMapScreenState extends ConsumerState<TripMapScreen>
    with SingleTickerProviderStateMixin {
  StopSelection? _selection;
  TrackingState? _tracking;
  DateTime? _fetchedAt;
  TrackingPoller? _poller;

  // Smooth bus marker animation between reported positions.
  late final AnimationController _anim =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
        ..addListener(() => setState(() {}));
  LatLng? _from;
  LatLng? _to;

  LatLng? _passenger;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    final interval = ref.read(configProvider).trackingIntervalSeconds;
    _poller = TrackingPoller(
      fetch: () => ref.read(catalogRepositoryProvider).tracking(widget.tripId),
      interval: Duration(seconds: interval < 5 ? 5 : interval),
      isVisible: () => mounted && (ModalRoute.of(context)?.isCurrent ?? true),
      onUpdate: _onTracking,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _poller?.start());
  }

  @override
  void dispose() {
    _poller?.dispose();
    _anim.dispose();
    super.dispose();
  }

  void _onTracking(TrackingState s, DateTime at) {
    if (!mounted) return;
    final loc = s.lastLocation;
    setState(() {
      _tracking = s;
      _fetchedAt = at;
      if (loc == null) {
        _from = null;
        _to = null;
      } else {
        final next = LatLng(loc.latitude, loc.longitude);
        _from = _busPosition ?? next;
        _to = next;
        _anim.forward(from: 0);
      }
    });
  }

  LatLng? get _busPosition {
    if (_to == null) return null;
    if (_from == null) return _to;
    final v = Curves.easeInOut.transform(_anim.value);
    return LatLng(
      _from!.latitude + (_to!.latitude - _from!.latitude) * v,
      _from!.longitude + (_to!.longitude - _from!.longitude) * v,
    );
  }

  Future<void> _showMe() async {
    setState(() => _locating = true);
    try {
      final p = await currentPosition();
      if (mounted) setState(() => _passenger = LatLng(p.latitude, p.longitude));
    } on LocationFailure catch (e) {
      if (mounted) AppToast.error(context, e.message);
    } catch (_) {
      if (mounted) AppToast.error(context, 'Could not get your location.');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  /// Initial ids may be Stop ids or route_stop ids (from a booking).
  String? _resolve(List<RouteStop> stops, String? id) {
    if (id == null) return null;
    for (final s in stops) {
      if (s.stop.id == id || s.routeStopId == id) return s.stop.id;
    }
    return null;
  }

  StopSelection _sel(List<RouteStop> stops) => _selection ??= StopSelection(
        boardingId: _resolve(stops, widget.initialBoardingStopId),
        destinationId: _resolve(stops, widget.initialDestinationStopId),
      ).sanitize(stops);

  Future<void> _onStop(Trip trip, RouteStop stop) async {
    final stops = trip.stops;
    final sel = _sel(stops);
    final i = stops.indexOf(stop);
    final bookable = !widget.viewOnly && trip.isScheduled;
    final action = await showStopSheet(
      context,
      stop: stop,
      totalStops: stops.length,
      canBoard: StopSelection.canBoardAt(stops, i),
      canAlight: sel.canAlightAt(stops, i),
      selectable: bookable,
      alightHint: sel.boardingId == null
          ? 'Choose a boarding stop first.'
          : 'You can only get off after your boarding stop.',
    );
    if (action == null || !mounted) return;
    setState(() {
      _selection = action == StopAction.board ? sel.board(stops, i) : sel.alight(stops, i);
    });
  }

  void _continue(Trip trip) {
    final sel = _sel(trip.stops);
    final b = trip.stops.firstWhere((s) => s.stop.id == sel.boardingId);
    final d = trip.stops.firstWhere((s) => s.stop.id == sel.destinationId);
    ref.read(bookingDraftProvider.notifier).start(BookingDraft.fromTrip(trip, b, d));
    context.push(Routes.passengers);
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(tripDetailProvider(widget.tripId));
    final config = ref.watch(configProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(async.value == null
            ? 'Route'
            : '${async.value!.bus.busNumber} · ${Fmt.time(async.value!.departureAt)}'),
      ),
      body: async.when(
        loading: () => const BusLoader(message: 'Loading route…'),
        error: (e, _) => ErrorState(
          message: ApiException.from(e).message,
          onRetry: () => ref.invalidate(tripDetailProvider(widget.tripId)),
        ),
        data: (trip) {
          final sel = _sel(trip.stops);
          final simplified = isSimplifiedGeometry(trip.route);
          final bookable = !widget.viewOnly && trip.isScheduled;
          final heightMap = (MediaQuery.of(context).size.height * 0.38).clamp(220.0, 420.0);
          return Column(
            children: [
              SizedBox(
                height: heightMap,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: TripMap(
                        route: trip.route,
                        stops: trip.stops,
                        tileUrl: config.tileUrl,
                        attribution: config.attribution,
                        boardingId: sel.boardingId,
                        destinationId: sel.destinationId,
                        busPosition: _busPosition,
                        busHeading: _tracking?.lastLocation?.headingDeg,
                        passengerPosition: _passenger,
                        onStopTap: (s) => _onStop(trip, s),
                      ),
                    ),
                    Positioned(
                      top: Space.sm,
                      left: Space.sm,
                      right: Space.sm,
                      child: Wrap(
                        spacing: Space.xs,
                        runSpacing: Space.xs,
                        children: [
                          TrackingChip(state: _tracking, fetchedAt: _fetchedAt),
                          if (simplified) const SimplifiedRouteChip(),
                        ],
                      ),
                    ),
                    Positioned(
                      right: Space.sm,
                      bottom: 28,
                      child: MyLocationButton(locating: _locating, onPressed: _showMe),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: Space.lg),
                  children: [
                    ContentWidth(child: TripHeader(trip: trip)),
                    if (bookable) ContentWidth(child: StopSelectionHint(selection: sel)),
                    ContentWidth(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Space.xs),
                        child: StopTimeline(
                          stops: trip.stops,
                          boardingId: sel.boardingId,
                          destinationId: sel.destinationId,
                          onTap: (s) => _onStop(trip, s),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (bookable)
                BottomActionBar(
                  child: GradientButton(
                    label: sel.complete ? 'Continue' : 'Select boarding & drop-off',
                    icon: sel.complete ? Icons.arrow_forward_rounded : null,
                    onPressed: sel.complete ? () => _continue(trip) : null,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
