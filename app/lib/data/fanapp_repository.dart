import '../models/models.dart';
import 'api_client.dart';

/// Repositorio: única puerta de entrada a los datos.
///
/// Los widgets no llaman a [ApiClient] directamente. Si mañana cambia la API
/// o se agrega caché, se toca solo esta clase.
class FanAppRepository {
  FanAppRepository({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  Future<List<MatchItem>> getMatches({int? teamId, int limit = 50}) async {
    final data = await _api.getJson('/matches', query: {
      'limit': '$limit',
      if (teamId != null) 'team_id': '$teamId',
    }) as List<dynamic>;
    return data
        .map((e) => MatchItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Standing>> getStandings() async {
    final data = await _api.getJson('/standings') as List<dynamic>;
    return data
        .map((e) => Standing.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Post>> getPosts({int limit = 20, String? category}) async {
    final data = await _api.getJson('/posts', query: {
      'limit': '$limit',
      if (category != null) 'category': category,
    }) as Map<String, dynamic>;
    final items = data['items'] as List<dynamic>? ?? const [];
    return items
        .map((e) => Post.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Player>> getPlayers({int? teamId}) async {
    final data = await _api.getJson('/players', query: {
      if (teamId != null) 'team_id': '$teamId',
    }) as List<dynamic>;
    return data
        .map((e) => Player.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
