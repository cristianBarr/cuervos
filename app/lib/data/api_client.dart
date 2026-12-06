import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config.dart';
import 'session.dart';

/// Error de la API con código HTTP y mensaje legible.
class ApiException implements Exception {
  ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => message;
}

/// Cliente HTTP único de la app.
///
/// Centraliza la URL base, el token JWT, el parseo de JSON y los errores.
class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Map<String, String> get _headers {
    final token = Session.instance.token;
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Uri _uri(String path, Map<String, String>? query) {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}${AppConfig.apiPrefix}$path');
    return query == null || query.isEmpty
        ? uri
        : uri.replace(queryParameters: query);
  }

  /// Decodifica el cuerpo como UTF-8 y, si el servidor mandó otra cosa (un
  /// proxy con latin1, por ejemplo), cae a latin1 en vez de perder el mensaje
  /// de error.
  String _texto(http.Response response) {
    try {
      return utf8.decode(response.bodyBytes);
    } on FormatException {
      return latin1.decode(response.bodyBytes);
    }
  }

  dynamic _decode(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.bodyBytes.isEmpty) return null;
      return jsonDecode(_texto(response));
    }

    var message = 'Error ${response.statusCode}';
    try {
      final body = jsonDecode(_texto(response));
      if (body is Map<String, dynamic> && body['detail'] != null) {
        message = body['detail'].toString();
      }
    } catch (_) {
      // El cuerpo no era JSON: se usa el mensaje genérico.
    }
    throw ApiException(response.statusCode, message);
  }

  Future<dynamic> getJson(String path, {Map<String, String>? query}) async {
    final response = await _client
        .get(_uri(path, query), headers: _headers)
        .timeout(const Duration(seconds: 15));
    return _decode(response);
  }

  Future<dynamic> postJson(String path, Map<String, dynamic> body) async {
    final response = await _client
        .post(_uri(path, null), headers: _headers, body: jsonEncode(body))
        .timeout(const Duration(seconds: 15));
    return _decode(response);
  }

  Future<dynamic> postForm(String path, Map<String, String> form) async {
    final response = await _client
        .post(
          _uri(path, null),
          headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
            ...?_authHeader,
          },
          body: form,
        )
        .timeout(const Duration(seconds: 15));
    return _decode(response);
  }

  Map<String, String>? get _authHeader {
    final token = Session.instance.token;
    if (token == null || token.isEmpty) return null;
    return {'Authorization': 'Bearer $token'};
  }

  Future<dynamic> delete(String path) async {
    final response = await _client
        .delete(_uri(path, null), headers: _headers)
        .timeout(const Duration(seconds: 15));
    return _decode(response);
  }
}
