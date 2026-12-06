/// Configuración de la app.
///
/// La URL de la API se puede inyectar al compilar:
///   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
///
/// El valor por defecto es el dominio propio (api.cuervos.app) y NO la URL del
/// host de turno (onrender.com, IP del VPS de DonWeb). Es a propósito:
///
///   Render hoy, VPS mañana, o al revés. Si el AAB apuntara al host, cambiar de
///   proveedor obligaría a compilar y publicar otra versión en Play. Apuntando
///   al dominio, la migración se resuelve cambiando un registro DNS y no se
///   toca la app.
///
/// Para desarrollo local hay que pasar el --dart-define (ver docs/08-RUNBOOK.md)
/// o la app intentará hablar con producción.
class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.cuervos.app',
  );

  /// Dominio público de la API. Se usa para avisar si un build quedó apuntando
  /// a una dirección que no es la de producción.
  static const String productionApiHost = 'api.cuervos.app';

  static const String apiPrefix = '/api/v1';

  /// ID de San Lorenzo en la base (seed_teams.py).
  static const int sanLorenzoTeamId = 1;

  /// true si este build habla con la API de producción.
  static bool get isProductionApi => apiBaseUrl.contains(productionApiHost);
}
