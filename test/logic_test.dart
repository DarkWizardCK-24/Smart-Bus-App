import 'package:flutter_test/flutter_test.dart';
import 'package:smartbus/core/models/account.dart';
import 'package:smartbus/core/models/booking.dart';
import 'package:smartbus/core/models/catalog.dart';
import 'package:smartbus/core/models/conductor.dart';
import 'package:smartbus/core/models/trip.dart';
import 'package:smartbus/core/providers/auth_controller.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/passenger_limits.dart';
import 'package:smartbus/core/utils/scan_debouncer.dart';
import 'package:smartbus/core/utils/stop_selection.dart';
import 'package:smartbus/ui/routes/redirect.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/screens/conductor/widgets/scan_result_style.dart';

import 'helpers.dart';

void main() {
  group('fare stepper limits', () {
    const limits = PassengerLimits(10);
    test('cannot go below one passenger in total', () {
      const c = PassengerCounts(adult: 1);
      expect(limits.canDecrement(c, 'adult'), isFalse);
      expect(limits.decrement(c, 'adult'), c);
      expect(limits.canDecrement(c, 'kids'), isFalse);
    });
    test('can remove adult when others remain', () {
      const c = PassengerCounts(adult: 1, ladies: 1);
      expect(limits.decrement(c, 'adult'), const PassengerCounts(ladies: 1));
    });
    test('cannot exceed max passengers', () {
      const c = PassengerCounts(adult: 6, kids: 2, ladies: 2);
      expect(limits.canIncrement(c, 'adult'), isFalse);
      expect(limits.increment(c, 'kids'), c);
      expect(limits.increment(const PassengerCounts(adult: 1), 'kids'),
          const PassengerCounts(adult: 1, kids: 1));
    });
  });

  group('router role redirect', () {
    const rider = Profile(id: 'r', roles: ['passenger']);
    const cond = Profile(id: 'c', roles: ['conductor', 'passenger']);

    test('unknown session goes to splash', () {
      expect(resolveRedirect(const AuthState(), '/home'), Routes.splash);
      expect(resolveRedirect(const AuthState(), Routes.splash), isNull);
    });
    test('signed out: onboarding first time, then login; protected pages need login', () {
      const first = AuthState(status: AuthStatus.signedOut);
      const seen = AuthState(status: AuthStatus.signedOut, onboardingSeen: true);
      expect(resolveRedirect(first, Routes.splash), Routes.onboarding);
      expect(resolveRedirect(seen, Routes.splash), Routes.login);
      expect(resolveRedirect(seen, '/ticket/abc'), Routes.login);
      expect(resolveRedirect(seen, Routes.register), isNull);
    });
    test('passenger lands on home and cannot open conductor pages', () {
      const s = AuthState(status: AuthStatus.signedIn, profile: rider);
      expect(resolveRedirect(s, Routes.login), Routes.home);
      expect(resolveRedirect(s, Routes.conductor), Routes.home);
      expect(resolveRedirect(s, '/conductor/scan/t1'), Routes.home);
      expect(resolveRedirect(s, '/search'), isNull);
    });
    test('conductor lands on dashboard; may switch to passenger view', () {
      const s = AuthState(status: AuthStatus.signedIn, profile: cond);
      expect(resolveRedirect(s, Routes.login), Routes.conductor);
      expect(resolveRedirect(s, Routes.home), Routes.conductor);
      expect(resolveRedirect(s, '/conductor/scan/t1'), isNull);
      const pv = AuthState(status: AuthStatus.signedIn, profile: cond, passengerView: true);
      expect(resolveRedirect(pv, Routes.home), isNull);
      expect(resolveRedirect(pv, Routes.splash), Routes.home);
    });
  });

  group('scanner result mapping', () {
    test('every backend result maps to a kind', () {
      expect(scanResultFrom('valid'), ScanResultKind.valid);
      expect(scanResultFrom('already_used'), ScanResultKind.alreadyUsed);
      expect(scanResultFrom('invalid'), ScanResultKind.invalid);
      expect(scanResultFrom('expired'), ScanResultKind.expired);
      expect(scanResultFrom('wrong_trip'), ScanResultKind.wrongTrip);
      expect(scanResultFrom('cancelled'), ScanResultKind.cancelled);
      expect(scanResultFrom('not_yet_valid'), ScanResultKind.notYetValid);
      expect(scanResultFrom('something_new'), ScanResultKind.invalid);
    });
    test('styles: valid green, already used amber, wrong trip red with copy', () {
      expect(ScanResultStyle.of(ScanResultKind.valid).color, AppColors.success);
      expect(ScanResultStyle.of(ScanResultKind.valid).title, 'TICKET VERIFIED');
      expect(ScanResultStyle.of(ScanResultKind.alreadyUsed).color, AppColors.warning);
      expect(ScanResultStyle.of(ScanResultKind.wrongTrip).title, 'Ticket not valid for this journey');
      expect(ScanResultStyle.of(ScanResultKind.invalid).color, AppColors.error);
    });
    test('valid fixture renders as verified', () {
      final o = ValidationOutcome.fromJson(fixture('derived_validate_valid.json'));
      expect(o.isValid, isTrue);
      expect(ScanResultStyle.of(o.result).title, 'TICKET VERIFIED');
    });
    test('debouncer drops duplicate reads within the window', () {
      final d = ScanDebouncer(window: const Duration(seconds: 3));
      final t0 = DateTime(2026);
      expect(d.accept('A', t0), isTrue);
      expect(d.accept('A', t0.add(const Duration(seconds: 1))), isFalse);
      expect(d.accept('B', t0.add(const Duration(seconds: 1))), isTrue);
      expect(d.accept('B', t0.add(const Duration(seconds: 5))), isTrue);
    });
  });

  group('stop selection', () {
    final stops = Trip.fromJson(fixture('trip_detail.json')).stops;
    test('cannot board at the last stop; destination must follow boarding', () {
      expect(StopSelection.canBoardAt(stops, stops.length - 1), isFalse);
      var s = const StopSelection().board(stops, 1);
      expect(s.boardingId, stops[1].stop.id);
      expect(s.canAlightAt(stops, 0), isFalse);
      expect(s.canAlightAt(stops, 1), isFalse);
      s = s.alight(stops, 3);
      expect(s.destinationId, stops[3].stop.id);
      // Moving boarding past the destination clears the destination.
      s = s.board(stops, 4);
      expect(s.destinationId, isNull);
    });
    test('sanitize drops invalid deep-link ids', () {
      final s = StopSelection(boardingId: stops.last.stop.id, destinationId: stops.first.stop.id).sanitize(stops);
      expect(s.boardingId, isNull);
      expect(s.destinationId, isNull);
      final ok = StopSelection(boardingId: stops[0].stop.id, destinationId: stops[2].stop.id).sanitize(stops);
      expect(ok.complete, isTrue);
    });
    test('respects boarding_allowed flags', () {
      final noBoard = [
        RouteStop(routeStopId: 'a', sequence: 1, distanceM: 0, boardingAllowed: false, alightingAllowed: true, stop: stops[0].stop),
        ...stops.skip(1),
      ];
      expect(StopSelection.canBoardAt(noBoard, 0), isFalse);
    });
  });
}
