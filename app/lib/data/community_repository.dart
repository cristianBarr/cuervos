import '../models/community_models.dart';
import 'api_client.dart';

class CommunityPage {
  const CommunityPage({required this.total, required this.items});

  final int total;
  final List<CommunityPost> items;
}

class CommunityRepository {
  CommunityRepository({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  Future<CommunityPage> list({int limit = 20, int offset = 0, int? roomId}) async {
    final data = await _api.getJson('/community/posts', query: {
      'limit': '$limit',
      'offset': '$offset',
      if (roomId != null) 'room_id': '$roomId',
    }) as Map<String, dynamic>;
    final items = (data['items'] as List<dynamic>? ?? const [])
        .map((e) => CommunityPost.fromJson(e as Map<String, dynamic>))
        .toList();
    return CommunityPage(total: data['total'] as int? ?? items.length, items: items);
  }

  Future<CommunityPost> create({
    required String body,
    String kind = 'general',
    int? roomId,
    String? plan,
    String? place,
    DateTime? scheduledAt,
    String? requirements,
    String? contribution,
  }) async {
    final data = await _api.postJson('/community/posts', {
      'body': body,
      'kind': kind,
      if (roomId != null) 'room_id': roomId,
      if (plan != null && plan.isNotEmpty) 'plan': plan,
      if (place != null && place.isNotEmpty) 'place': place,
      if (scheduledAt != null)
        'scheduled_at': scheduledAt.toUtc().toIso8601String(),
      if (requirements != null && requirements.isNotEmpty)
        'requirements': requirements,
      if (contribution != null && contribution.isNotEmpty)
        'contribution': contribution,
    }) as Map<String, dynamic>;
    return CommunityPost.fromJson(data);
  }

  Future<Map<String, dynamic>> toggleLike(int postId) async {
    return await _api.postJson('/community/posts/$postId/like', const {})
        as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> toggleAttend(int postId) async {
    return await _api.postJson('/community/posts/$postId/attend', const {})
        as Map<String, dynamic>;
  }

  Future<void> report(int postId, String reason) async {
    await _api.postJson('/community/posts/$postId/report', {'reason': reason});
  }

  Future<List<CommunityRoom>> rooms() async {
    final data = await _api.getJson('/community/rooms') as List<dynamic>;
    return data
        .map((e) => CommunityRoom.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<CommunityRoom> createRoom({
    required String name,
    String? description,
    String category = 'general',
  }) async {
    final data = await _api.postJson('/community/rooms', {
      'name': name,
      if (description != null && description.isNotEmpty)
        'description': description,
      'category': category,
    }) as Map<String, dynamic>;
    return CommunityRoom.fromJson(data);
  }
}

class SponsorRepository {
  SponsorRepository({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  Future<Sponsor?> active() async {
    final data = await _api.getJson('/sponsors/active');
    if (data == null) return null;
    return Sponsor.fromJson(data as Map<String, dynamic>);
  }
}
