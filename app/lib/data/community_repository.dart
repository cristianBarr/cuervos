import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/community_models.dart';
import 'api_client.dart';

/// El endpoint de La Tribuna respondió algo que no se puede leer como post.
///
/// Pasa cuando se apunta a una URL equivocada (por ejemplo, un mock donde
/// `/community/posts` cae en la ruta de noticias) o si la API cambia el
/// contrato. Se lanza solamente si NINGÚN item se pudo leer: si hay uno solo
/// sano, se muestran los sanos y se avisa por consola.
class CommunityParseException implements Exception {
  CommunityParseException(this.mensaje);

  final String mensaje;

  @override
  String toString() => mensaje;
}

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

    final crudos = data['items'] as List<dynamic>? ?? const [];
    final items = <CommunityPost>[];
    final errores = <String>[];

    for (final crudo in crudos) {
      try {
        items.add(CommunityPost.fromJson(crudo as Map<String, dynamic>));
      } catch (e) {
        errores.add('$e');
        _loguearCrudo('post', crudo, e);
      }
    }

    // Si el endpoint mandó items pero no se pudo leer ninguno, no es "no hay
    // datos": es un payload con otra forma. Mejor un error con detalle que una
    // pantalla vacía que parece un problema de contenido.
    if (items.isEmpty && errores.isNotEmpty) {
      throw CommunityParseException(
        'No pudimos leer los posts de La Tribuna: ${errores.length} item(s) '
        'con formato inesperado. Primer error: ${errores.first}',
      );
    }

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
      'room_id': ?roomId,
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
    final salas = <CommunityRoom>[];
    final errores = <String>[];

    for (final crudo in data) {
      try {
        salas.add(CommunityRoom.fromJson(crudo as Map<String, dynamic>));
      } catch (e) {
        errores.add('$e');
        _loguearCrudo('sala', crudo, e);
      }
    }

    if (salas.isEmpty && errores.isNotEmpty) {
      throw CommunityParseException(
        'No pudimos leer las salas: ${errores.first}',
      );
    }
    return salas;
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

  /// Deja en consola el item crudo que no se pudo parsear.
  ///
  /// Sin esto, en web release un error minificado (`type 'minified:vH' is not
  /// a subtype of type 'String'`) no dice absolutamente nada sobre qué llegó.
  /// Con el JSON crudo se ve en un segundo si el endpoint devolvió otra cosa.
  void _loguearCrudo(String que, Object? crudo, Object error) {
    debugPrint('[La Tribuna] no se pudo leer un $que: $error');
    try {
      debugPrint('[La Tribuna] payload crudo: ${jsonEncode(crudo)}');
    } catch (_) {
      debugPrint('[La Tribuna] payload crudo (no serializable): $crudo');
    }
  }
}

class SponsorRepository {
  SponsorRepository({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  /// La API devuelve un auspiciante o `null` (no una lista).
  Future<Sponsor?> active() async {
    final data = await _api.getJson('/sponsors/active');
    if (data == null) return null;
    if (data is List) {
      // Contrato distinto al esperado: se avisa y se toma el primero, así el
      // banner funciona igual en vez de tirar la pantalla.
      debugPrint('[Auspiciantes] se esperaba un objeto y llegó una lista; '
          'uso el primero.');
      if (data.isEmpty) return null;
      return Sponsor.fromJson(data.first as Map<String, dynamic>);
    }
    return Sponsor.fromJson(data as Map<String, dynamic>);
  }
}
