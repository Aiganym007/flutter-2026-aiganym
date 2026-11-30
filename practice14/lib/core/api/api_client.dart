import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../env.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient({http.Client? client, this._readToken, String? host})
    : _client = client ?? http.Client(),
      _host = host ?? Env.host;

  static const _timeout = Duration(seconds: 10);
  final http.Client _client;
  final Future<String?> Function()? _readToken;
  final String _host;

  String get _base {
    final local = _host.startsWith('10.0.2.2') || _host.startsWith('localhost');
    return '${local ? 'http' : 'https'}://$_host';
  }

  Future<Map<String, String>> _headers() async => {
    'Accept': 'application/json',
    if (await _readToken?.call() case final t?) 'Authorization': 'Bearer $t',
  };

  Uri _uri(String path) => Uri.parse('$_base$path');

  Future<Object?> getJson(String path) =>
      _send(() async => _client.get(_uri(path), headers: await _headers()));

  Future<Object?> postJson(String path, Map<String, Object?> body) => _send(
    () async => _client.post(
      _uri(path),
      headers: {...await _headers(), 'Content-Type': 'application/json'},
      body: jsonEncode(body),
    ),
  );

  Future<Object?> _send(Future<http.Response> Function() request) async {
    try {
      final res = await request().timeout(_timeout);
      final code = res.statusCode;
      if (code < 200 || code >= 300) {
        throw switch (code) {
          404 => NotFoundException(),
          >= 500 => ServerException(code),
          _ => HttpStatusException(code),
        };
      }
      return jsonDecode(res.body);
    } on SocketException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const RequestTimeoutException();
    } on FormatException {
      throw const BadResponseException();
    }
  }
}
