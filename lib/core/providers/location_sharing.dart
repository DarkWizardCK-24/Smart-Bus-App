import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:smartbus/core/models/location_fix.dart';
import 'package:smartbus/core/providers/app_providers.dart';
import 'package:smartbus/core/services/api_exception.dart';
import 'package:smartbus/core/services/location_service.dart';

enum SharingPhase { off, starting, sharing, error }

class SharingState {
  const SharingState({
    this.phase = SharingPhase.off,
    this.tripId,
    this.lastSentAt,
    this.lastAccepted,
    this.message,
    this.issue,
  });

  final SharingPhase phase;
  final String? tripId;
  final DateTime? lastSentAt;
  final bool? lastAccepted;
  final String? message;
  final LocationIssue? issue;

  bool get isSharing => phase == SharingPhase.sharing;
}

/// Platform settings for the conductor's position stream.
///
/// Android runs the stream in a foreground service with a persistent notification, so sharing
/// continues while the app is in the background or the screen is off. iOS keeps background updates
/// on (UIBackgroundModes: location) and shows the blue location indicator. Swiping the app away ends it.
LocationSettings sharingLocationSettings(int intervalSeconds) {
  if (kIsWeb) return const LocationSettings(accuracy: LocationAccuracy.high);
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      return AndroidSettings(
        accuracy: LocationAccuracy.high,
        intervalDuration: Duration(seconds: intervalSeconds),
        foregroundNotificationConfig: const ForegroundNotificationConfig(
          notificationTitle: 'SmartBus — sharing bus location',
          notificationText: 'Passengers can see this bus live until you complete the trip.',
          notificationChannelName: 'Trip location sharing',
          enableWakeLock: true,
          setOngoing: true,
        ),
      );
    case TargetPlatform.iOS:
      return AppleSettings(
        accuracy: LocationAccuracy.high,
        activityType: ActivityType.automotiveNavigation,
        pauseLocationUpdatesAutomatically: false,
        allowBackgroundLocationUpdates: true,
        showBackgroundLocationIndicator: true,
      );
    default:
      return const LocationSettings(accuracy: LocationAccuracy.high);
  }
}

/// Sends the conductor's location while a trip is in progress, including in the background
/// (see [sharingLocationSettings]).
class LocationSharingController extends Notifier<SharingState> {
  Timer? _timer;
  StreamSubscription<Position>? _positions;
  Position? _latest;
  bool _sending = false;

  @override
  SharingState build() {
    ref.onDispose(_stopUpdates);
    return const SharingState();
  }

  void _stopUpdates() {
    _timer?.cancel();
    _timer = null;
    _positions?.cancel();
    _positions = null;
    _latest = null;
  }

  Future<void> start(String tripId, {required int intervalSeconds}) async {
    if (state.isSharing && state.tripId == tripId) return;
    _stopUpdates();
    state = SharingState(phase: SharingPhase.starting, tripId: tripId);
    try {
      await ensureLocationPermission();
    } on LocationFailure catch (e) {
      state = SharingState(phase: SharingPhase.error, tripId: tripId, message: e.message, issue: e.issue);
      return;
    }
    final every = intervalSeconds < 5 ? 5 : intervalSeconds;
    state = SharingState(phase: SharingPhase.sharing, tripId: tripId);
    try {
      _positions = Geolocator.getPositionStream(locationSettings: sharingLocationSettings(every)).listen(
        (p) => _latest = p,
        onError: (_) {}, // a lost fix is reported by _send ("Waiting for GPS…")
      );
    } catch (_) {
      // No stream on this platform: _send falls back to one-off fixes.
    }
    await _send();
    _timer = Timer.periodic(Duration(seconds: every), (_) => _send());
  }

  void stop() {
    _stopUpdates();
    state = const SharingState();
  }

  /// The newest streamed fix if it is recent, otherwise a fresh one-off fix.
  Future<Position> _position() async {
    final latest = _latest;
    if (latest != null && DateTime.now().difference(latest.timestamp).inSeconds < 30) return latest;
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 12)),
    );
  }

  Future<void> _send() async {
    final tripId = state.tripId;
    if (_sending || tripId == null || !state.isSharing) return;
    _sending = true;
    try {
      final pos = await _position();
      final fix = LocationFix(
        latitude: pos.latitude,
        longitude: pos.longitude,
        recordedAt: pos.timestamp,
        speedMps: pos.speed.isFinite ? pos.speed : null,
        headingDeg: pos.heading.isFinite ? pos.heading : null,
        accuracyM: pos.accuracy.isFinite ? pos.accuracy : null,
      );
      final ack = await ref.read(conductorRepositoryProvider).sendLocation(tripId, fix);
      if (!state.isSharing) return;
      // Rejections such as too_frequent are expected and handled silently.
      state = SharingState(
        phase: SharingPhase.sharing,
        tripId: tripId,
        lastSentAt: ack.accepted ? DateTime.now() : state.lastSentAt,
        lastAccepted: ack.accepted,
      );
    } on ApiException catch (e) {
      if (e.isConflict) {
        _stopUpdates();
        state = SharingState(phase: SharingPhase.error, tripId: tripId, message: e.message);
      } else if (state.isSharing) {
        state = SharingState(
          phase: SharingPhase.sharing,
          tripId: tripId,
          lastSentAt: state.lastSentAt,
          lastAccepted: false,
          message: e.isNetwork ? 'Offline — will retry' : e.message,
        );
      }
    } catch (_) {
      if (state.isSharing) {
        state = SharingState(
          phase: SharingPhase.sharing,
          tripId: tripId,
          lastSentAt: state.lastSentAt,
          lastAccepted: false,
          message: 'Waiting for GPS…',
        );
      }
    } finally {
      _sending = false;
    }
  }
}

final locationSharingProvider =
    NotifierProvider<LocationSharingController, SharingState>(LocationSharingController.new);
