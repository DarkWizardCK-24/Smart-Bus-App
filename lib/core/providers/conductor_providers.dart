import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartbus/core/models/conductor.dart';
import 'package:smartbus/core/providers/app_providers.dart';

final conductorDashboardProvider = FutureProvider.autoDispose<ConductorDashboard>(
    (ref) => ref.read(conductorRepositoryProvider).dashboard());

/// Scan history carries ticket number and journey, which the dashboard's
/// `recent_scans` items omit.
final recentScansProvider = FutureProvider.autoDispose<List<Scan>>(
    (ref) => ref.read(conductorRepositoryProvider).scanHistory());
