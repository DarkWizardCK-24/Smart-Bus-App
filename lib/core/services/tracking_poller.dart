import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/trip.dart';

/// Polls tracking while the owning screen is visible (route current and app
/// resumed). Never invents a position: only reports what the API returns.
class TrackingPoller with WidgetsBindingObserver {
  TrackingPoller({
    required this.fetch,
    required this.interval,
    required this.isVisible,
    required this.onUpdate,
    this.onError,
  });

  final Future<TrackingState> Function() fetch;
  final Duration interval;
  final bool Function() isVisible;
  final void Function(TrackingState state, DateTime fetchedAt) onUpdate;
  final void Function(Object error)? onError;

  Timer? _timer;
  bool _inFlight = false;
  bool _resumed = true;

  void start() {
    WidgetsBinding.instance.addObserver(this);
    tick();
    _timer = Timer.periodic(interval, (_) => tick());
  }

  Future<void> tick() async {
    if (_inFlight || !_resumed || !isVisible()) return;
    _inFlight = true;
    try {
      final s = await fetch();
      onUpdate(s, DateTime.now());
    } catch (e) {
      onError?.call(e);
    } finally {
      _inFlight = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _resumed = state == AppLifecycleState.resumed;
    if (_resumed) tick();
  }

  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
  }
}
