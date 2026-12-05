/// Configuración de la app.
///
/// La URL de la API se inyecta al compilar:
///   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  static const String apiPrefix = '/api/v1';

  /// ID de San Lorenzo en la base (seed_teams.py).
  static const int sanLorenzoTeamId = 1;
}
