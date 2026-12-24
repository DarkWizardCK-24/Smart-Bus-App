import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:smartbus/core/providers/location_sharing.dart';

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('Android shares through a foreground service with an ongoing notification', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final s = sharingLocationSettings(15);
    expect(s, isA<AndroidSettings>());
    final a = s as AndroidSettings;
    expect(a.intervalDuration, const Duration(seconds: 15));
    expect(a.foregroundNotificationConfig, isNotNull);
    expect(a.foregroundNotificationConfig!.setOngoing, isTrue);
    expect(a.foregroundNotificationConfig!.enableWakeLock, isTrue);
  });

  test('iOS keeps background updates on and shows the location indicator', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final s = sharingLocationSettings(15) as AppleSettings;
    expect(s.allowBackgroundLocationUpdates, isTrue);
    expect(s.showBackgroundLocationIndicator, isTrue);
    expect(s.pauseLocationUpdatesAutomatically, isFalse);
  });

  test('other platforms use plain high-accuracy settings', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final s = sharingLocationSettings(15);
    expect(s, isNot(isA<AndroidSettings>()));
    expect(s.accuracy, LocationAccuracy.high);
  });
}
