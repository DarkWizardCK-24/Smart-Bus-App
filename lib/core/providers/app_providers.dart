import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartbus/core/config/env.dart';
import 'package:smartbus/core/data/booking_repository.dart';
import 'package:smartbus/core/data/catalog_repository.dart';
import 'package:smartbus/core/data/conductor_repository.dart';
import 'package:smartbus/core/data/profile_repository.dart';
import 'package:smartbus/core/models/account.dart';
import 'package:smartbus/core/services/api_client.dart';
import 'package:smartbus/core/services/token_source.dart';

/// Base API client. The auth layer installs the token reader.
final apiClientProvider = Provider<ApiClient>((ref) {
  final tokens = ref.watch(tokenSourceProvider);
  return ApiClient(baseUrl: Env.apiRoot, readToken: tokens.currentToken);
});

/// Remote `/config`; loaded once at startup (splash retries on failure).
final remoteConfigProvider = FutureProvider<RemoteConfig>((ref) async {
  final api = ref.watch(apiClientProvider);
  final json = await api.get('/config');
  final config = RemoteConfig.fromJson(json);
  ref.read(tokenSourceProvider).authMode = config.authMode;
  return config;
});

/// Synchronous access after the splash has loaded the config.
final configProvider = Provider<RemoteConfig>((ref) {
  return ref.watch(remoteConfigProvider).value ?? const RemoteConfig();
});

final catalogRepositoryProvider =
    Provider((ref) => CatalogRepository(ref.watch(apiClientProvider)));

final bookingRepositoryProvider =
    Provider((ref) => BookingRepository(ref.watch(apiClientProvider)));

final profileRepositoryProvider =
    Provider((ref) => ProfileRepository(ref.watch(apiClientProvider)));

final conductorRepositoryProvider =
    Provider((ref) => ConductorRepository(ref.watch(apiClientProvider)));
