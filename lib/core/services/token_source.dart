import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartbus/core/config/env.dart';
import 'package:smartbus/core/services/app_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supplies the bearer token for API calls: the Supabase session's access
/// token in `supabase` mode, otherwise the token from the dev sign-in.
class TokenSource {
  TokenSource(this._store);
  final KeyValueStore _store;

  String authMode = 'dev';
  String? _devToken;
  bool _loaded = false;

  bool get usesSupabase => authMode == 'supabase' && Env.hasSupabase;

  Future<String?> currentToken() async {
    if (usesSupabase) {
      try {
        return Supabase.instance.client.auth.currentSession?.accessToken;
      } catch (_) {
        return null;
      }
    }
    if (!_loaded) {
      _devToken = await _store.read(StorageKeys.devToken);
      _loaded = true;
    }
    return _devToken;
  }

  Future<void> saveDevToken(String token, DateTime? expiresAt) async {
    _devToken = token;
    _loaded = true;
    await _store.write(StorageKeys.devToken, token);
    if (expiresAt != null) {
      await _store.write(
          StorageKeys.devTokenExpiry, expiresAt.toUtc().toIso8601String());
    }
  }

  Future<bool> devTokenExpired() async {
    final raw = await _store.read(StorageKeys.devTokenExpiry);
    final exp = raw == null ? null : DateTime.tryParse(raw);
    return exp != null && exp.isBefore(DateTime.now().toUtc());
  }

  Future<void> clear() async {
    _devToken = null;
    _loaded = true;
    await _store.delete(StorageKeys.devToken);
    await _store.delete(StorageKeys.devTokenExpiry);
  }
}

final tokenSourceProvider =
    Provider<TokenSource>((ref) => TokenSource(ref.watch(keyValueStoreProvider)));
