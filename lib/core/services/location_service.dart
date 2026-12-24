import 'package:geolocator/geolocator.dart';

enum LocationIssue { serviceOff, denied, deniedForever, unavailable }

class LocationFailure implements Exception {
  const LocationFailure(this.issue);
  final LocationIssue issue;

  String get message => switch (issue) {
        LocationIssue.serviceOff => 'Location services are turned off. Turn them on to continue.',
        LocationIssue.denied => 'Location permission was denied.',
        LocationIssue.deniedForever =>
          'Location permission is permanently denied. Enable it in system settings.',
        LocationIssue.unavailable => 'Could not get your location right now.',
      };

  @override
  String toString() => message;
}

/// Checks service + permission, requesting permission if needed.
Future<void> ensureLocationPermission() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw const LocationFailure(LocationIssue.serviceOff);
  }
  var perm = await Geolocator.checkPermission();
  if (perm == LocationPermission.denied) {
    perm = await Geolocator.requestPermission();
  }
  if (perm == LocationPermission.deniedForever) {
    throw const LocationFailure(LocationIssue.deniedForever);
  }
  if (perm == LocationPermission.denied) {
    throw const LocationFailure(LocationIssue.denied);
  }
}

/// Current position or [LocationFailure].
Future<Position> currentPosition({Duration timeout = const Duration(seconds: 15)}) async {
  await ensureLocationPermission();
  try {
    return await Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(accuracy: LocationAccuracy.high, timeLimit: timeout),
    );
  } catch (_) {
    final last = await Geolocator.getLastKnownPosition().catchError((_) => null);
    if (last != null) return last;
    throw const LocationFailure(LocationIssue.unavailable);
  }
}

Future<void> openLocationSettings(LocationIssue issue) async {
  if (issue == LocationIssue.serviceOff) {
    await Geolocator.openLocationSettings();
  } else {
    await Geolocator.openAppSettings();
  }
}
