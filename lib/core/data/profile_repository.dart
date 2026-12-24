import 'package:smartbus/core/models/account.dart';
import 'package:smartbus/core/services/api_client.dart';

class ProfileRepository {
  ProfileRepository(this._api);
  final ApiClient _api;

  Future<AuthToken> devLogin(String email, String password) async =>
      AuthToken.fromJson(await _api.post('/dev-auth/login',
          body: {'email': email, 'password': password}));

  Future<AuthToken> devRegister({
    required String email,
    required String password,
    String? fullName,
    String? phone,
  }) async =>
      AuthToken.fromJson(await _api.post('/dev-auth/register', body: {
        'email': email,
        'password': password,
        if (fullName != null && fullName.isNotEmpty) 'full_name': fullName,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
      }));

  Future<Profile> profile() async => Profile.fromJson(await _api.get('/profile'));

  Future<Profile> updateProfile({String? fullName, String? phone}) async =>
      Profile.fromJson(await _api.patch('/profile', body: {
        'full_name': ?fullName,
        if (phone != null) 'phone': phone.isEmpty ? null : phone,
      }));

  Future<NotificationPage> notifications() async => NotificationPage.fromJson(
      await _api.get('/notifications', query: {'page_size': 50}));

  Future<void> markAllRead() async {
    await _api.post('/notifications/read-all');
  }
}
