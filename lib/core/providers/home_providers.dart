import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartbus/core/models/catalog.dart';
import 'package:smartbus/core/providers/app_providers.dart';

final popularRoutesProvider = FutureProvider.autoDispose<List<PopularRoute>>(
    (ref) => ref.read(catalogRepositoryProvider).popularRoutes());

final frequentRoutesProvider = FutureProvider.autoDispose<List<PopularRoute>>(
    (ref) => ref.read(catalogRepositoryProvider).frequentRoutes());
