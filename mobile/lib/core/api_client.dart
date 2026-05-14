import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';

class ApiClient {
  ApiClient({http.Client? httpClient}) : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;

  Uri _uri(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  Future<List<dynamic>> getList(String path) async {
    final response = await _httpClient.get(_uri(path));
    return _decodeList(response);
  }

  Future<Map<String, dynamic>> getMap(String path) async {
    final response = await _httpClient.get(_uri(path));
    return _decodeMap(response);
  }

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) async {
    final response = await _httpClient.post(
      _uri(path),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return _decodeMap(response);
  }

  Future<Map<String, dynamic>> put(String path, Map<String, dynamic> body) async {
    final response = await _httpClient.put(
      _uri(path),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return _decodeMap(response);
  }

  List<dynamic> _decodeList(http.Response response) {
    _throwForError(response);
    final decoded = jsonDecode(response.body);
    if (decoded is List<dynamic>) {
      return decoded;
    }
    throw const ApiException('La API no devolvio una lista valida.');
  }

  Map<String, dynamic> _decodeMap(http.Response response) {
    _throwForError(response);
    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    throw const ApiException('La API no devolvio un objeto valido.');
  }

  void _throwForError(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    throw ApiException(
      'Error ${response.statusCode}: ${response.reasonPhrase ?? response.body}',
    );
  }
}

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
