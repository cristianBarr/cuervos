// Tests de La Tribuna: parseo tolerante y diagnóstico cuando el payload no es
// el esperado.
//
// El caso que originó este archivo: /community/posts devolvía NOTICIAS (por un
// bug de ruteo del mock) y la app moría con
// "type 'minified:vH' is not a subtype of type 'String'" sin decir nada.
import 'dart:convert';

import 'package:cuervos/data/api_client.dart';
import 'package:cuervos/data/community_repository.dart';
import 'package:cuervos/models/community_models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// JSON mínimo de un post de comunidad válido.
Map<String, dynamic> postJson({
  int id = 1,
  String author = 'Cristian',
  String body = 'Nos juntamos en la puerta 5.',
}) =>
    {
      'id': id,
      'author_name': author,
      'body': body,
      'kind': 'general',
      'likes_count': 3,
      'liked_by_me': false,
      'created_at': '2026-12-05T20:10:00Z',
    };

CommunityRepository repoQueDevuelve(Object? payload) => CommunityRepository(
      api: ApiClient(
        client: MockClient((_) async => http.Response(
              jsonEncode(payload),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            )),
      ),
    );

void main() {
  late List<String> logs;
  late DebugPrintCallback debugPrintOriginal;

  setUp(() {
    logs = <String>[];
    debugPrintOriginal = debugPrint;
    debugPrint = (String? mensaje, {int? wrapWidth}) {
      if (mensaje != null) logs.add(mensaje);
    };
  });

  tearDown(() {
    debugPrint = debugPrintOriginal;
  });

  group('CommunityPost.fromJson', () {
    test('una juntada sin plan, contribución ni requisitos se parsea igual',
        () {
      final post = CommunityPost.fromJson({
        'id': 4,
        'author_name': 'Sofi',
        'body': 'Sala nueva: elecciones del club.',
        'kind': 'juntada',
        'likes_count': 5,
        'liked_by_me': false,
        'created_at': '2026-12-04T10:00:00Z',
        'place': 'Online',
        'scheduled_at': '2026-12-10T18:00:00Z',
      });

      expect(post.isJuntada, isTrue);
      expect(post.place, 'Online');
      expect(post.scheduledAt, isNotNull);
      expect(post.plan, isNull);
      expect(post.contribution, isNull);
      expect(post.requirements, isNull);
    });

    test('body nulo no revienta: queda vacío', () {
      final json = postJson()..['body'] = null;
      expect(CommunityPost.fromJson(json).body, '');
    });

    test('sin author_name cae al valor por defecto', () {
      final json = postJson()..remove('author_name');
      expect(CommunityPost.fromJson(json).authorName, 'Hincha');
    });

    test('una sala sin nombre no revienta', () {
      final sala = CommunityRoom.fromJson({'id': 7, 'category': 'partido'});
      expect(sala.name, '');
      expect(sala.postsCount, 0);
    });
  });

  group('CommunityRepository.list', () {
    test('parsea una lista sana', () async {
      final page = await repoQueDevuelve({
        'total': 2,
        'items': [postJson(id: 1), postJson(id: 2)],
      }).list();

      expect(page.items, hasLength(2));
      expect(page.total, 2);
    });

    test('un item roto no tira abajo a los demás', () async {
      final page = await repoQueDevuelve({
        'total': 2,
        'items': [
          postJson(id: 1),
          {'id': 2, 'author_name': 'Roto'}, // sin created_at
        ],
      }).list();

      expect(page.items, hasLength(1));
      expect(page.items.single.id, 1);
      // El crudo queda en consola para poder diagnosticar.
      expect(logs.any((l) => l.contains('no se pudo leer un post')), isTrue);
      expect(logs.any((l) => l.contains('"author_name":"Roto"')), isTrue);
    });

    test('si NINGÚN item se puede leer, avisa con detalle en vez de vaciar',
        () async {
      // Payload con forma de noticia: exactamente lo que pasaba con el mock.
      final repo = repoQueDevuelve({
        'items': [
          {
            'id': 1,
            'title': 'San Lorenzo se prepara para el clásico',
            'slug': 'prepara-clasico',
            'body': 'El plantel entrenó a puertas abiertas.',
            'published_at': '2026-12-05T18:00:00Z',
          },
        ],
      });

      await expectLater(
        repo.list(),
        throwsA(isA<CommunityParseException>().having(
          (e) => e.toString(),
          'mensaje',
          allOf(contains('No pudimos leer los posts'), contains('formato')),
        )),
      );

      // Y el body crudo tiene que haber quedado logueado.
      expect(logs.any((l) => l.contains('payload crudo')), isTrue);
      expect(logs.any((l) => l.contains('"title":"San Lorenzo')), isTrue);
    });

    test('una lista vacía es válida y no lanza', () async {
      final page = await repoQueDevuelve({'total': 0, 'items': []}).list();
      expect(page.items, isEmpty);
      expect(logs, isEmpty);
    });
  });

  group('CommunityRepository.rooms', () {
    test('parsea las salas', () async {
      final salas = await CommunityRepository(
        api: ApiClient(
          client: MockClient((_) async => http.Response(
                jsonEncode([
                  {'id': 1, 'name': 'Post partido', 'posts_count': 12},
                  {'id': 2, 'name': 'Elecciones', 'posts_count': 5},
                ]),
                200,
                headers: {'content-type': 'application/json; charset=utf-8'},
              )),
        ),
      ).rooms();

      expect(salas, hasLength(2));
      expect(salas.first.name, 'Post partido');
    });
  });

  group('SponsorRepository', () {
    SponsorRepository repoCon(Object? payload) => SponsorRepository(
          api: ApiClient(
            client: MockClient((_) async => http.Response(
                  jsonEncode(payload),
                  200,
                  headers: {'content-type': 'application/json; charset=utf-8'},
                )),
          ),
        );

    test('lee un auspiciante', () async {
      final sponsor = await repoCon({
        'id': 1,
        'name': 'Panadería Boedo',
        'cta_label': 'Ver más',
      }).active();

      expect(sponsor?.name, 'Panadería Boedo');
      expect(sponsor?.ctaLabel, 'Ver más');
    });

    test('sin auspiciante devuelve null', () async {
      expect(await repoCon(null).active(), isNull);
    });

    test('si llega una lista se toma el primero y se avisa', () async {
      final sponsor = await repoCon([
        {'id': 1, 'name': 'Panadería Boedo', 'cta_label': 'Ver más'},
      ]).active();

      expect(sponsor?.name, 'Panadería Boedo');
      expect(logs.any((l) => l.contains('se esperaba un objeto')), isTrue);
    });
  });
}
