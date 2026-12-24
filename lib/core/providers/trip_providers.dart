import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartbus/core/models/trip.dart';
import 'package:smartbus/core/providers/app_providers.dart';

final tripDetailProvider = FutureProvider.autoDispose.family<Trip, String>(
    (ref, id) => ref.read(catalogRepositoryProvider).trip(id));
