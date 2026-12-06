// Tests del cliente HTTP. Usan un MockClient, así que no tocan la red.
import 'dart:convert';

import 'package:cuervos/data/api_client.dart';
import 'package:cuervos/data/session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  tearDown(() {
    // Session es un singleton: si un test deja un token, contamina al resto.
    Session.instance.token = null;
  });

  test('GET arma la URL con el prefijo de la API y la query', () async {
    late Uri capturada;
    final cliente = MockClient((request) async {
      capturada = request.url;
      return http.Response('[]', 200);
    });

    await ApiClient(client: cliente).getJson('/matches', query: {'limit': '5'});

    expect(capturada.path, '/api/v1/matches');
    expect(capturada.queryParameters['limit'], '5');
    expect(capturada.host, 'api.cuervos.app');
  });

  test('manda el token cuando hay sesión', () async {
    late Map<String, String> cabeceras;
    final cliente = MockClient((request) async {
      cabeceras = request.headers;
      return http.Response('{}', 200);
    });

    Session.instance.token = 'jwt-de-prueba';
    await ApiClient(client: cliente).getJson('/auth/me');

    expect(cabeceras['Authorization'], 'Bearer jwt-de-prueba');
  });

  test('no manda Authorization si no hay sesión', () async {
    late Map<String, String> cabeceras;
    final cliente = MockClient((request) async {
      cabeceras = request.headers;
      return http.Response('{}', 200);
    });

    await ApiClient(client: cliente).getJson('/matches');

    expect(cabeceras.containsKey('Authorization'), isFalse);
  });

  test('POST manda JSON y devuelve el body ya parseado', () async {
    late http.Request capturada;
    final cliente = MockClient((request) async {
      capturada = request;
      return http.Response(jsonEncode({'id': 7}), 201);
    });

    final respuesta =
        await ApiClient(client: cliente).postJson('/posts', {'title': 'Hola'});

    expect(capturada.method, 'POST');
    expect(capturada.headers['Content-Type'], contains('application/json'));
    expect(jsonDecode(capturada.body)['title'], 'Hola');
    expect((respuesta as Map)['id'], 7);
  });

  test('postForm manda x-www-form-urlencoded', () async {
    late http.Request capturada;
    final cliente = MockClient((request) async {
      capturada = request;
      return http.Response(jsonEncode({'access_token': 'x'}), 200);
    });

    await ApiClient(client: cliente)
        .postForm('/auth/login', {'username': 'a@b.com', 'password': 'secreto'});

    expect(capturada.headers['Content-Type'], contains('x-www-form-urlencoded'));
    expect(capturada.bodyFields['username'], 'a@b.com');
  });

  test('error con detail lanza ApiException con ese mensaje', () async {
    final cliente = MockClient((_) async => http.Response(
          jsonEncode({'detail': 'Credenciales inválidas'}),
          401,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ));

    await expectLater(
      ApiClient(client: cliente).getJson('/auth/me'),
      throwsA(isA<ApiException>()
          .having((e) => e.statusCode, 'statusCode', 401)
          .having((e) => e.message, 'message', 'Credenciales inválidas')),
    );
  });

  test('si el servidor manda latin1 igual se lee el mensaje', () async {
    // Sin charset, el paquete http decodifica como latin1: el cliente tiene
    // que caer a latin1 en vez de perder el texto del error.
    final cliente = MockClient((_) async =>
        http.Response(jsonEncode({'detail': 'Turno ya reservado'}), 409));

    await expectLater(
      ApiClient(client: cliente).postJson('/matches/1/reserve', {}),
      throwsA(isA<ApiException>()
          .having((e) => e.statusCode, 'statusCode', 409)
          .having((e) => e.message, 'message', 'Turno ya reservado')),
    );
  });

  test('error sin JSON usa un mensaje genérico con el código', () async {
    final cliente = MockClient((_) async =>
        http.Response('<html>Internal Server Error</html>', 500));

    await expectLater(
      ApiClient(client: cliente).getJson('/posts'),
      throwsA(isA<ApiException>()
          .having((e) => e.statusCode, 'statusCode', 500)
          .having((e) => e.message, 'message', 'Error 500')),
    );
  });

  test('respuesta vacía (204) devuelve null', () async {
    final cliente = MockClient((_) async => http.Response('', 204));

    final respuesta = await ApiClient(client: cliente).delete('/community/posts/1');

    expect(respuesta, isNull);
  });
}
