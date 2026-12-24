import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartbus/core/config/env.dart';
import 'package:smartbus/core/models/account.dart';
import 'package:smartbus/core/providers/app_providers.dart';
import 'package:smartbus/core/services/api_exception.dart';
import 'package:smartbus/core/services/app_storage.dart';
import 'package:smartbus/core/services/token_source.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

enum AuthStatus { unknown, signedOut, signedIn }

class AuthState {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.profile,
    this.passengerView = false,
    this.onboardingSeen = false,
  });

  final AuthStatus status;
  final Profile? profile;

  /// Conductors may switch to the passenger experience.
  final bool passengerView;
  final bool onboardingSeen;

  bool get isSignedIn => status == AuthStatus.signedIn;
  bool get isConductor => profile?.isConductor ?? false;
  bool get showConductorHome => isConductor && !passengerView;

  AuthState copyWith({
    AuthStatus? status,
    Profile? profile,
    bool clearProfile = false,
    bool? passengerView,
    bool? onboardingSeen,
  }) =>
      AuthState(
        status: status ?? this.status,
        profile: clearProfile ? null : (profile ?? this.profile),
        passengerView: passengerView ?? this.passengerView,
        onboardingSeen: onboardingSeen ?? this.onboardingSeen,
      );
}

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    // Sign out locally whenever an authenticated call returns 401.
    ref.read(apiClientProvider).onUnauthorized = () {
      if (state.isSignedIn) unawaited(signOut());
    };
    return const AuthState();
  }

  TokenSource get _tokens => ref.read(tokenSourceProvider);
  KeyValueStore get _store => ref.read(keyValueStoreProvider);

  /// Restores a persisted session. Throws [ApiException] on network failure
  /// so the splash can offer a retry.
  Future<void> restore() async {
    final seen = await _store.read(StorageKeys.onboardingSeen) == '1';
    final preferPassenger =
        await _store.read(StorageKeys.preferPassengerView) == '1';
    final token = await _tokens.currentToken();
    if (token == null || token.isEmpty ||
        (!_tokens.usesSupabase && await _tokens.devTokenExpired())) {
      await _tokens.clear();
      state = AuthState(
          status: AuthStatus.signedOut, onboardingSeen: seen);
      return;
    }
    try {
      final profile = await ref.read(profileRepositoryProvider).profile();
      state = AuthState(
        status: AuthStatus.signedIn,
        profile: profile,
        onboardingSeen: seen,
        passengerView: profile.isConductor && preferPassenger,
      );
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await _tokens.clear();
        state = AuthState(status: AuthStatus.signedOut, onboardingSeen: seen);
        return;
      }
      rethrow;
    }
  }

  Future<void> markOnboardingSeen() async {
    await _store.write(StorageKeys.onboardingSeen, '1');
    state = state.copyWith(onboardingSeen: true);
  }

  Future<void> signIn(String email, String password) async {
    if (_tokens.usesSupabase) {
      try {
        await sb.Supabase.instance.client.auth
            .signInWithPassword(email: email.trim(), password: password);
      } on sb.AuthException catch (e) {
        throw ApiException(code: 'auth_error', message: e.message);
      }
    } else {
      _ensureDevMode();
      final token = await ref
          .read(profileRepositoryProvider)
          .devLogin(email.trim(), password);
      await _tokens.saveDevToken(token.accessToken, token.expiresAt);
    }
    await _loadProfile();
  }

  /// Registration is passenger-only; roles are never offered.
  Future<void> register({
    required String email,
    required String password,
    String? fullName,
    String? phone,
  }) async {
    if (_tokens.usesSupabase) {
      try {
        final res = await sb.Supabase.instance.client.auth.signUp(
          email: email.trim(),
          password: password,
          data: {
            if (fullName != null && fullName.isNotEmpty) 'full_name': fullName,
            if (phone != null && phone.isNotEmpty) 'phone': phone,
          },
        );
        if (res.session == null) {
          throw const ApiException(
            code: 'confirm_email',
            message:
                'Check your inbox to confirm your email, then sign in.',
          );
        }
      } on sb.AuthException catch (e) {
        throw ApiException(code: 'auth_error', message: e.message);
      }
    } else {
      _ensureDevMode();
      final token = await ref.read(profileRepositoryProvider).devRegister(
          email: email.trim(),
          password: password,
          fullName: fullName,
          phone: phone);
      await _tokens.saveDevToken(token.accessToken, token.expiresAt);
    }
    await _loadProfile();
  }

  Future<void> sendPasswordReset(String email) async {
    if (!_tokens.usesSupabase) {
      throw const ApiException(
        code: 'reset_unavailable',
        message: 'Password reset is not available here. Ask an admin to reset it.',
      );
    }
    try {
      await sb.Supabase.instance.client.auth.resetPasswordForEmail(email.trim());
    } on sb.AuthException catch (e) {
      throw ApiException(code: 'auth_error', message: e.message);
    }
  }

  Future<void> refreshProfile() => _loadProfile();

  Future<void> _loadProfile() async {
    final profile = await ref.read(profileRepositoryProvider).profile();
    final preferPassenger =
        await _store.read(StorageKeys.preferPassengerView) == '1';
    state = state.copyWith(
      status: AuthStatus.signedIn,
      profile: profile,
      passengerView: profile.isConductor && preferPassenger,
    );
  }

  void updateProfile(Profile p) => state = state.copyWith(profile: p);

  Future<void> setPassengerView(bool value) async {
    await _store.write(StorageKeys.preferPassengerView, value ? '1' : '0');
    state = state.copyWith(passengerView: value);
  }

  Future<void> signOut() async {
    if (_tokens.usesSupabase) {
      try {
        await sb.Supabase.instance.client.auth.signOut();
      } catch (_) {}
    }
    await _tokens.clear();
    await _store.delete(StorageKeys.preferPassengerView);
    state = AuthState(
      status: AuthStatus.signedOut,
      onboardingSeen: state.onboardingSeen,
    );
  }

  void _ensureDevMode() {
    if (_tokens.authMode == 'supabase' && !Env.hasSupabase) {
      throw const ApiException(
        code: 'auth_unconfigured',
        message:
            'This build is missing SUPABASE_URL / SUPABASE_ANON_KEY, so sign-in is unavailable.',
      );
    }
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
