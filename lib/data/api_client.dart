import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../domain/client_repository.dart';

class ApiClient {
  ApiClient(
    String address, {
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
  }) : _base = Uri.tryParse(address),
       _client = client ?? http.Client();

  final Uri? _base;
  final http.Client _client;
  final Duration timeout;

  Future<Object?> request(
    String method,
    String path,
    int expected, {
    Map<String, Object?>? body,
  }) async {
    final base = _base;
    if (base == null ||
        !['http', 'https'].contains(base.scheme) ||
        base.host.isEmpty ||
        base.host.contains('%') ||
        base.userInfo.isNotEmpty ||
        base.hasQuery ||
        base.hasFragment ||
        base.port < 1 ||
        base.port > 65535 ||
        !['', '/'].contains(base.path)) {
      throw ClientFailure.configuration;
    }
    final request = http.Request(method, base.resolve('/api/v1/$path'))
      ..followRedirects = false;
    request.headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.bodyBytes = utf8.encode(jsonEncode(body));
    }
    try {
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);
      final status = response.statusCode;
      if (status >= 500) throw ClientFailure.server;
      if (status == expected && status == 204) return null;
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (status == expected) return data;
      final code = data is Map ? data['code'] : null;
      if (status == 409 && code == 'EMAIL_ALREADY_EXISTS') {
        throw const ClientValidationException(
          ClientField.email,
          'Cette adresse e-mail est déjà utilisée.',
        );
      }
      if (status == 404 && code == 'CLIENT_NOT_FOUND')
        throw ClientFailure.missing;
      if (status == 422 &&
          (code == 'INVALID_FIELD' || code == 'INVALID_REQUEST')) {
        if (data['field'] == 'email') {
          throw const ClientValidationException(
            ClientField.email,
            'Adresse e-mail invalide.',
          );
        }
        throw ClientFailure.invalid;
      }
      throw ClientFailure.response;
    } on TimeoutException {
      throw ClientFailure.timeout;
    } on http.ClientException {
      throw ClientFailure.network;
    } on IOException {
      throw ClientFailure.network;
    } on FormatException {
      throw ClientFailure.response;
    }
  }

  void close() => _client.close();
}
