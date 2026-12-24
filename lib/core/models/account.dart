import 'package:smartbus/core/models/json.dart';

class Profile {
  const Profile({
    required this.id,
    this.fullName,
    this.email,
    this.phone,
    this.roles = const ['passenger'],
    this.createdAt,
  });

  final String id;
  final String? fullName;
  final String? email;
  final String? phone;
  final List<String> roles;
  final DateTime? createdAt;

  bool get isConductor => roles.contains('conductor');
  bool get isAdmin => roles.contains('admin');

  String get displayName {
    final n = fullName?.trim() ?? '';
    if (n.isNotEmpty) return n;
    final e = email ?? '';
    return e.contains('@') ? e.split('@').first : 'Traveller';
  }

  String get firstName => displayName.split(' ').first;

  factory Profile.fromJson(Object? raw) {
    final j = asJson(raw);
    return Profile(
      id: str(j['id']),
      fullName: strOrNull(j['full_name']),
      email: strOrNull(j['email']),
      phone: strOrNull(j['phone']),
      roles: strList(j['roles']),
      createdAt: dt(j['created_at']),
    );
  }
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    this.body,
    this.data = const {},
    this.read = false,
    this.createdAt,
  });
  final String id;
  final String kind;
  final String title;
  final String? body;
  final Json data;
  final bool read;
  final DateTime? createdAt;

  factory AppNotification.fromJson(Object? raw) {
    final j = asJson(raw);
    return AppNotification(
      id: str(j['id']),
      kind: str(j['kind']),
      title: str(j['title']),
      body: strOrNull(j['body']),
      data: asJson(j['data']),
      read: boolean(j['read']),
      createdAt: dt(j['created_at']),
    );
  }
}

class NotificationPage {
  const NotificationPage({this.items = const [], this.unread = 0});
  final List<AppNotification> items;
  final int unread;

  factory NotificationPage.fromJson(Object? raw) {
    final j = asJson(raw);
    return NotificationPage(
      items: asJsonList(j['items']).map(AppNotification.fromJson).toList(),
      unread: integer(j['unread']),
    );
  }
}

class AuthToken {
  const AuthToken({required this.accessToken, this.expiresAt, this.userId});
  final String accessToken;
  final DateTime? expiresAt;
  final String? userId;

  factory AuthToken.fromJson(Object? raw) {
    final j = asJson(raw);
    return AuthToken(
      accessToken: str(j['access_token']),
      expiresAt: dt(j['expires_at']),
      userId: strOrNull(j['user_id']),
    );
  }
}

/// `GET /config`.
class RemoteConfig {
  const RemoteConfig({
    this.authMode = 'dev',
    this.paymentsMode = 'disabled',
    this.paymentsProvider = 'razorpay',
    this.razorpayKeyId,
    this.tileUrl = '',
    this.attribution = '',
    this.trackingIntervalSeconds = 15,
    this.staleAfterSeconds = 120,
    this.horizonDays = 30,
    this.maxPassengers = 10,
    this.supportPhone,
    this.supportEmail,
    this.timezone = 'Asia/Kolkata',
  });

  final String authMode;
  final String paymentsMode;
  final String paymentsProvider;
  final String? razorpayKeyId;
  final String tileUrl;
  final String attribution;
  final int trackingIntervalSeconds;
  final int staleAfterSeconds;
  final int horizonDays;
  final int maxPassengers;
  final String? supportPhone;
  final String? supportEmail;
  final String timezone;

  bool get isDevAuth => authMode == 'dev';
  bool get isSupabaseAuth => authMode == 'supabase';
  bool get paymentsDisabled => paymentsMode == 'disabled';

  factory RemoteConfig.fromJson(Object? raw) {
    final j = asJson(raw);
    final p = asJson(j['payments']);
    final m = asJson(j['map']);
    final t = asJson(j['tracking']);
    final b = asJson(j['booking']);
    final s = asJson(j['support']);
    return RemoteConfig(
      authMode: str(j['auth_mode'], 'dev'),
      paymentsMode: str(p['mode'], 'disabled'),
      paymentsProvider: str(p['provider'], 'razorpay'),
      razorpayKeyId: strOrNull(p['key_id']),
      tileUrl: str(m['tile_url']),
      attribution: str(m['attribution']),
      trackingIntervalSeconds: integer(t['update_interval_seconds'], 15),
      staleAfterSeconds: integer(t['stale_after_seconds'], 120),
      horizonDays: integer(b['horizon_days'], 30),
      maxPassengers: integer(b['max_passengers'], 10),
      supportPhone: strOrNull(s['phone']),
      supportEmail: strOrNull(s['email']),
      timezone: str(j['timezone'], 'Asia/Kolkata'),
    );
  }
}
