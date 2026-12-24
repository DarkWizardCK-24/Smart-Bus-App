import 'package:smartbus/core/models/catalog.dart';
import 'package:smartbus/core/models/json.dart';
import 'package:smartbus/core/models/place.dart';
import 'package:smartbus/core/models/search_filters.dart';
import 'package:smartbus/core/models/trip.dart';
import 'package:smartbus/core/services/api_client.dart';

class CatalogRepository {
  CatalogRepository(this._api);
  final ApiClient _api;

  Future<StopSearchResult> searchStops(String q) async =>
      StopSearchResult.fromJson(
          await _api.get('/stops/search', query: {'q': q, 'limit': 12}));

  Future<List<Stop>> nearbyStops(double lat, double lng,
      {double radiusKm = 15}) async {
    final j = await _api.get('/stops/nearby',
        query: {'lat': lat, 'lng': lng, 'radius_km': radiusKm});
    return asJsonList(asJson(j)['items']).map(Stop.fromJson).toList();
  }

  Future<SearchResponse> searchBuses({
    required String date,
    required Place from,
    required Place to,
    SearchFilters filters = const SearchFilters(),
  }) async {
    final j = await _api.get('/buses/search', query: {
      'date': date,
      if (from.stop != null) 'from_stop_id': from.stop!.id,
      if (from.stop == null) 'from_city': from.city,
      if (to.stop != null) 'to_stop_id': to.stop!.id,
      if (to.stop == null) 'to_city': to.city,
      ...filters.toQuery(),
    });
    return SearchResponse.fromJson(j);
  }

  Future<List<BusWithTrips>> busesByNumber(String q, {String? date}) async {
    final j = await _api.get('/buses/by-number/${Uri.encodeComponent(q)}',
        query: {'date': date});
    return asJsonList(asJson(j)['items']).map(BusWithTrips.fromJson).toList();
  }

  Future<List<PopularRoute>> popularRoutes() async => asJsonList(
          asJson(await _api.get('/routes/popular', query: {'limit': 6}))['items'])
      .map(PopularRoute.fromJson)
      .toList();

  Future<List<PopularRoute>> frequentRoutes() async => asJsonList(asJson(
              await _api.get('/routes/frequent', query: {'limit': 6}))['items'])
      .map(PopularRoute.fromJson)
      .toList();

  Future<Trip> trip(String id) async => Trip.fromJson(await _api.get('/trips/$id'));

  Future<TrackingState> tracking(String tripId) async =>
      TrackingState.fromJson(await _api.get('/tracking/trips/$tripId'));
}
