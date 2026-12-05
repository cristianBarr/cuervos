import 'api_client.dart';
import 'session.dart';

class AuthRepository {
  AuthRepository({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  Future<void> login(String email, String password) async {
    final data = await _api.postForm('/auth/login', {
      'username': email,
      'password': password,
    }) as Map<String, dynamic>;

    final token = data['access_token'] as String;
    Session.instance.token = token;

    final me = await _api.getJson('/auth/me') as Map<String, dynamic>;
    final name = (me['full_name'] as String?)?.trim();
    await Session.instance.save(
      token,
      (name == null || name.isEmpty) ? email.split('@').first : name,
    );
  }

  Future<void> register(String email, String password, String fullName) async {
    await _api.postJson('/auth/register', {
      'email': email,
      'password': password,
      'full_name': fullName,
    });
    await login(email, password);
  }

  Future<void> logout() => Session.instance.clear();

  Future<void> deleteAccount() async {
    await _api.delete('/auth/me');
    await Session.instance.clear();
  }
}
