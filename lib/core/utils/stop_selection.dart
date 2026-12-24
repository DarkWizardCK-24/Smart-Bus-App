import 'package:smartbus/core/models/catalog.dart';

/// Pure rules for picking boarding / destination stops on a route.
class StopSelection {
  const StopSelection({this.boardingId, this.destinationId});

  /// Stop ids (Stop.id).
  final String? boardingId;
  final String? destinationId;

  bool get complete => boardingId != null && destinationId != null;

  int indexOf(List<RouteStop> stops, String? id) =>
      id == null ? -1 : stops.indexWhere((s) => s.stop.id == id);

  /// Boarding is allowed at any stop that permits it, except the last one.
  static bool canBoardAt(List<RouteStop> stops, int i) =>
      i >= 0 && i < stops.length - 1 && stops[i].boardingAllowed;

  /// Getting off is allowed after the boarding stop, where alighting is allowed.
  bool canAlightAt(List<RouteStop> stops, int i) {
    final b = indexOf(stops, boardingId);
    return b >= 0 && i > b && i < stops.length && stops[i].alightingAllowed;
  }

  StopSelection board(List<RouteStop> stops, int i) {
    if (!canBoardAt(stops, i)) return this;
    final d = indexOf(stops, destinationId);
    return StopSelection(
      boardingId: stops[i].stop.id,
      destinationId: d > i ? destinationId : null,
    );
  }

  StopSelection alight(List<RouteStop> stops, int i) {
    if (!canAlightAt(stops, i)) return this;
    return StopSelection(boardingId: boardingId, destinationId: stops[i].stop.id);
  }

  /// Drops ids that are not valid on [stops] (e.g. from a stale deep link).
  StopSelection sanitize(List<RouteStop> stops) {
    final b = indexOf(stops, boardingId);
    if (!canBoardAt(stops, b)) return const StopSelection();
    final d = indexOf(stops, destinationId);
    final base = StopSelection(boardingId: boardingId);
    return base.canAlightAt(stops, d) ? StopSelection(boardingId: boardingId, destinationId: destinationId) : base;
  }
}
