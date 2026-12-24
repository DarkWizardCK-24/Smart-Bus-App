import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/env.dart';
import 'package:smartbus/core/models/ticket.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Watches one ticket's status: Supabase Realtime on the `tickets` row when
/// SUPABASE_URL is configured, otherwise polling every [pollEvery]. Also
/// re-checks when the app resumes.
class TicketStatusWatcher with WidgetsBindingObserver {
  TicketStatusWatcher({
    required this.ticketId,
    required this.fetchStatus,
    required this.onStatus,
    this.pollEvery = const Duration(seconds: 5),
  });

  final String ticketId;
  final Future<TicketStatusSnapshot> Function() fetchStatus;
  final void Function(TicketStatusSnapshot s) onStatus;
  final Duration pollEvery;

  Timer? _timer;
  RealtimeChannel? _channel;
  bool _busy = false;

  bool get usesRealtime => _channel != null;

  void start() {
    WidgetsBinding.instance.addObserver(this);
    if (Env.hasSupabase && _subscribe()) {
      // Realtime pushes changes; still re-check occasionally as a safety net.
      _timer = Timer.periodic(const Duration(seconds: 60), (_) => check());
    } else {
      _timer = Timer.periodic(pollEvery, (_) => check());
    }
  }

  bool _subscribe() {
    try {
      final client = Supabase.instance.client;
      _channel = client
          .channel('ticket-$ticketId')
          .onPostgresChanges(
            event: PostgresChangeEvent.update,
            schema: 'public',
            table: 'tickets',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'id',
              value: ticketId,
            ),
            callback: (_) => check(),
          )
          .subscribe();
      return true;
    } catch (_) {
      _channel = null;
      return false;
    }
  }

  Future<void> check() async {
    if (_busy) return;
    _busy = true;
    try {
      onStatus(await fetchStatus());
    } catch (_) {
      // Offline: the next tick (or resume) tries again.
    } finally {
      _busy = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) check();
  }

  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    final ch = _channel;
    if (ch != null) {
      try {
        Supabase.instance.client.removeChannel(ch);
      } catch (_) {}
    }
  }
}
