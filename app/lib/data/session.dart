import 'package:shared_preferences/shared_preferences.dart';

/// Sesión del usuario: token JWT y nombre, persistidos en el teléfono.
class Session {
  Session._();

  static final Session instance = Session._();

  String? token;
  String? userName;

  bool get isLoggedIn => token != null && token!.isNotEmpty;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString('token');
    userName = prefs.getString('user_name');
  }

  Future<void> save(String newToken, String name) async {
    token = newToken;
    userName = name;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', newToken);
    await prefs.setString('user_name', name);
  }

  Future<void> clear() async {
    token = null;
    userName = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user_name');
  }
}
