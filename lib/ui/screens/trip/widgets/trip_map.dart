import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/core/models/catalog.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/route_geometry.dart';
import 'package:smartbus/ui/screens/trip/widgets/map_markers.dart';
import 'package:smartbus/ui/widgets/app_media.dart';

class TripMap extends StatelessWidget {
  const TripMap({
    super.key,
    required this.route,
    required this.stops,
    required this.tileUrl,
    required this.attribution,
    this.boardingId,
    this.destinationId,
    this.busPosition,
    this.busHeading,
    this.passengerPosition,
    this.onStopTap,
    this.mapController,
  });

  final RouteInfo route;
  final List<RouteStop> stops;
  final String tileUrl;
  final String attribution;
  final String? boardingId;
  final String? destinationId;
  final LatLng? busPosition;
  final double? busHeading;
  final LatLng? passengerPosition;
  final void Function(RouteStop stop)? onStopTap;
  final MapController? mapController;

  @override
  Widget build(BuildContext context) {
    final points = routePoints(route, stops);
    final simplified = isSimplifiedGeometry(route);
    final fitPoints = points.isNotEmpty ? points : const [LatLng(18.52, 73.85)];

    return FlutterMap(
      mapController: mapController,
      options: MapOptions(
        initialCameraFit: fitPoints.length >= 2
            ? CameraFit.bounds(
                bounds: LatLngBounds.fromPoints(fitPoints),
                padding: const EdgeInsets.fromLTRB(36, 72, 36, 36),
              )
            : null,
        initialCenter: fitPoints.first,
        initialZoom: 11,
        minZoom: 4,
        maxZoom: 18,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        if (tileUrl.isNotEmpty)
          TileLayer(
            urlTemplate: tileUrl,
            userAgentPackageName: 'com.smartbus.smartbus',
            maxZoom: 19,
          ),
        if (points.length >= 2)
          PolylineLayer(polylines: [
            Polyline(
              points: points,
              strokeWidth: 5,
              color: AppColors.royal.withValues(alpha: simplified ? 0.85 : 0.95),
              borderStrokeWidth: 2,
              borderColor: Colors.white,
              pattern: simplified
                  ? StrokePattern.dashed(segments: const [14, 10])
                  : const StrokePattern.solid(),
            ),
          ]),
        MarkerLayer(
          markers: [
            for (var i = 0; i < stops.length; i++)
              if (stops[i].stop.hasCoordinates) _stopMarker(i),
            if (passengerPosition != null)
              Marker(
                point: passengerPosition!,
                width: 64,
                height: 64,
                child: Semantics(
                  label: 'Your location',
                  child: const AppLottie(
                    AppAssets.lottieLocationPulse,
                    width: 64,
                    height: 64,
                    fallback: PassengerDot(),
                  ),
                ),
              ),
            if (busPosition != null)
              Marker(
                point: busPosition!,
                width: 46,
                height: 46,
                child: BusMarker(heading: busHeading),
              ),
          ],
        ),
        if (attribution.isNotEmpty)
          Align(
            alignment: Alignment.bottomRight,
            child: Container(
              margin: const EdgeInsets.all(4),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              color: Colors.white.withValues(alpha: 0.85),
              child: Text(attribution, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ),
          ),
      ],
    );
  }

  Marker _stopMarker(int i) {
    final s = stops[i];
    final isBoarding = s.stop.id == boardingId;
    final isDest = s.stop.id == destinationId;
    final first = i == 0;
    final last = i == stops.length - 1;
    final color = last ? AppColors.marigold : AppColors.royal;
    final selected = isBoarding || isDest;
    final size = selected ? 40.0 : (first || last ? 26.0 : 20.0);
    return Marker(
      point: LatLng(s.stop.latitude, s.stop.longitude),
      width: selected ? 44 : 32,
      height: selected ? 44 : 32,
      child: Semantics(
        button: true,
        label: '${s.stop.name}${isBoarding ? ', boarding' : ''}${isDest ? ', destination' : ''}',
        child: GestureDetector(
          onTap: onStopTap == null ? null : () => onStopTap!(s),
          child: Center(
            child: selected
                ? Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: isBoarding ? AppColors.royal : AppColors.marigold,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 8)],
                    ),
                    child: Icon(isBoarding ? Icons.login_rounded : Icons.flag_rounded,
                        color: Colors.white, size: 18),
                  )
                : Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: color, width: first || last ? 6 : 4),
                      boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 4)],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
