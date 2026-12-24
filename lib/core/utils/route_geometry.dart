import 'package:latlong2/latlong.dart';
import 'package:smartbus/core/models/catalog.dart';

/// Route polyline points. Uses `route.geometry` ([lng, lat]) when present,
/// otherwise straight lines between stops.
List<LatLng> routePoints(RouteInfo route, List<RouteStop> stops) {
  final g = route.geometry;
  if (g != null && g.length >= 2) {
    return [for (final p in g) LatLng(p[1], p[0])];
  }
  return [
    for (final s in stops)
      if (s.stop.hasCoordinates) LatLng(s.stop.latitude, s.stop.longitude),
  ];
}

/// Only a road-snapped geometry is drawn solid.
bool isSimplifiedGeometry(RouteInfo route) =>
    route.geometrySource != GeometrySource.road ||
    route.geometry == null ||
    route.geometry!.length < 2;
