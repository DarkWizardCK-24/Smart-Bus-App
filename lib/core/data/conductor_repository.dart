import 'package:smartbus/core/models/conductor.dart';
import 'package:smartbus/core/models/json.dart';
import 'package:smartbus/core/models/location_fix.dart';
import 'package:smartbus/core/models/trip.dart';
import 'package:smartbus/core/services/api_client.dart';

class ConductorRepository {
  ConductorRepository(this._api);
  final ApiClient _api;

  Future<ConductorDashboard> dashboard() async =>
      ConductorDashboard.fromJson(await _api.get('/conductor/dashboard'));

  Future<List<Trip>> assignedTrips({int days = 7}) async => asJsonList(asJson(
              await _api.get('/conductor/assigned-trips', query: {'days': days}))[
          'items'])
      .map(Trip.fromJson)
      .toList();

  Future<Trip> trip(String id) async =>
      Trip.fromJson(await _api.get('/conductor/trips/$id'));

  Future<void> startTrip(String id) async {
    await _api.post('/conductor/trips/$id/start');
  }

  Future<void> completeTrip(String id) async {
    await _api.post('/conductor/trips/$id/complete');
  }

  Future<ValidationOutcome> validate(
          {required String tripId,
          required String code,
          required String method}) async =>
      ValidationOutcome.fromJson(await _api.post('/conductor/validate-ticket',
          body: {'trip_id': tripId, 'code': code.trim(), 'method': method}));

  Future<List<Scan>> scanHistory({String? tripId}) async => asJsonList(asJson(
              await _api.get('/conductor/scan-history',
                  query: {'trip_id': tripId, 'page_size': 50}))['items'])
      .map(Scan.fromJson)
      .toList();

  Future<LocationAck> sendLocation(String tripId, LocationFix fix) async =>
      LocationAck.fromJson(
          await _api.post('/tracking/location', body: fix.toJson(tripId)));
}
