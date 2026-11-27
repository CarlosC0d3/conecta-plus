import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class ApiClient {
  ApiClient({
    http.Client? httpClient,
    TokenStore? tokenStore,
    String? baseUrl,
  }) : _http = httpClient ?? http.Client(),
       _tokenStore = tokenStore ?? SecureTokenStore(),
       _baseUrl = (baseUrl ?? _defaultBaseUrl()).replaceFirst(RegExp(r'/$'), '');

  final http.Client _http;
  final TokenStore _tokenStore;
  final String _baseUrl;

  static String _defaultBaseUrl() {
    const override = String.fromEnvironment('API_BASE_URL');
    if (override.isNotEmpty) return override;
    if (kIsWeb) return 'http://localhost:8080/api';
    return defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:8080/api'
        : 'http://localhost:8080/api';
  }

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String fullName,
    required DateTime birthDate,
    required String city,
  }) async {
    final response = _mapObject(await _request(
      'POST',
      '/auth/register',
      body: {
        'email': email.trim(),
        'password': password,
        'fullName': fullName.trim(),
        'birthDate': _dateOnly(birthDate),
        'city': city.trim(),
        'state': 'SE',
      },
      authenticated: false,
    ));
    await _storeResponseToken(response);
    return response;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = _mapObject(await _request(
      'POST',
      '/auth/login',
      body: {'email': email.trim(), 'password': password},
      authenticated: false,
    ));
    await _storeResponseToken(response);
    return response;
  }

  Future<Map<String, dynamic>> forgotPassword(String email) async =>
      _mapObject(await _request(
        'POST',
        '/auth/forgot-password',
        body: {'email': email.trim()},
        authenticated: false,
      ));

  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String resetCode,
    required String newPassword,
  }) async =>
      _mapObject(await _request(
        'POST',
        '/auth/reset-password',
        body: {
          'email': email.trim(),
          'resetCode': resetCode.trim(),
          'newPassword': newPassword,
        },
        authenticated: false,
      ));

  Future<List<Map<String, dynamic>>> favorites() async => _mapList(await _request('GET', '/favorites'));
  Future<void> addFavorite(String id) async { await _request('PUT', '/favorites/$id'); }
  Future<void> removeFavorite(String id) async { await _request('DELETE', '/favorites/$id'); }

  Future<Map<String, dynamic>> currentProfile() async =>
      _mapObject(await _request('GET', '/auth/me'));

  Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> profile,
  ) async => _mapObject(await _request('PUT', '/profile', body: profile));

  Future<List<Map<String, dynamic>>> matches() async =>
      _mapList(await _request('GET', '/matches'));

  Future<List<Map<String, dynamic>>> connections() async =>
      _mapList(await _request('GET', '/connections'));

  Future<Map<String, dynamic>> requestConnection(
    String recipientId, {
    String? message,
  }) async =>
      _mapObject(await _request(
        'POST',
        '/connections',
        body: {
          'recipientId': recipientId,
          if (message != null && message.isNotEmpty) 'message': message,
        },
      ));

  Future<Map<String, dynamic>> respondToConnection(
    String connectionId,
    String status,
  ) async => _mapObject(await _request(
    'PATCH',
    '/connections/$connectionId',
    body: {'status': status},
  ));

  Future<List<Map<String, dynamic>>> interactionHistory() async =>
      _mapList(await _request('GET', '/connections/history'));

  Future<List<Map<String, dynamic>>> messages(String connectionId) async =>
      _mapList(await _request('GET', '/connections/$connectionId/messages'));

  Future<Map<String, dynamic>> sendMessage(
    String connectionId,
    String content,
  ) async => _mapObject(await _request(
    'POST',
    '/connections/$connectionId/messages',
    body: {'content': content},
  ));

  Future<List<Map<String, dynamic>>> notifications() async =>
      _mapList(await _request('GET', '/notifications'));

  Future<void> markNotificationRead(String id) async {
    await _request('PATCH', '/notifications/$id/read');
  }

  Future<void> review({
    required String connectionId,
    required int rating,
    String comment = '',
  }) async {
    await _request(
      'POST',
      '/reviews',
      body: {
        'connectionId': connectionId,
        'rating': rating,
        'comment': comment,
      },
    );
  }

  Future<List<Map<String, dynamic>>> users({
    String? query,
    String? city,
    String? role,
    String? skill,
  }) async {
    final queryParams = <String, String>{};
    if (query != null && query.isNotEmpty) queryParams['q'] = query;
    if (city != null && city.isNotEmpty && city != 'all') queryParams['city'] = city;
    if (role != null && role.isNotEmpty && role != 'all') queryParams['role'] = role;
    if (skill != null && skill.isNotEmpty && skill != 'all') queryParams['skill'] = skill;

    final uri = Uri(path: '/users', queryParameters: queryParams.isEmpty ? null : queryParams);
    return _mapList(await _request('GET', uri.toString()));
  }

  Future<Map<String, dynamic>> userById(String id) async =>
      _mapObject(await _request('GET', '/users/$id'));

  Future<Map<String, dynamic>> blockUser(String targetUserId) async =>
      _mapObject(await _request('POST', '/moderation/block', body: {'targetUserId': targetUserId}));

  Future<void> unblockUser(String targetUserId) async {
    await _request('DELETE', '/moderation/block/$targetUserId');
  }

  Future<List<Map<String, dynamic>>> blockedUsers() async =>
      _mapList(await _request('GET', '/moderation/blocked'));

  Future<List<Map<String, dynamic>>> listBlocks() async => blockedUsers();

  Future<Map<String, dynamic>> reportUser({
    required String reportedUserId,
    required String reason,
    String details = '',
  }) async =>
      _mapObject(await _request('POST', '/moderation/report', body: {
        'reportedUserId': reportedUserId,
        'reason': reason,
        'details': details,
      }));

  Future<Map<String, dynamic>> getSettings() async =>
      _mapObject(await _request('GET', '/settings'));

  Future<Map<String, dynamic>> updateSettings(Map<String, dynamic> settings) async =>
      _mapObject(await _request('PUT', '/settings', body: settings));

  Future<void> markAllNotificationsRead() async {
    await _request('POST', '/notifications/read-all');
  }

  Future<void> logout() => _tokenStore.clear();

  Future<bool> hasSession() async =>
      (await _tokenStore.read())?.isNotEmpty ?? false;

  Future<dynamic> _request(
    String method,
    String path, {
    Object? body,
    bool authenticated = true,
  }) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) headers['Content-Type'] = 'application/json';
    if (authenticated) {
      final token = await _tokenStore.read();
      if (token == null || token.isEmpty) {
        throw const ApiException('Entre na sua conta para continuar.');
      }
      headers['Authorization'] = 'Bearer $token';
    }

    final uri = Uri.parse('$_baseUrl$path');
    final encodedBody = body == null ? null : jsonEncode(body);
    late http.Response response;
    try {
      switch (method) {
        case 'GET':
          response = await _http.get(uri, headers: headers);
        case 'POST':
          response = await _http.post(uri, headers: headers, body: encodedBody);
        case 'PUT':
          response = await _http.put(uri, headers: headers, body: encodedBody);
        case 'PATCH':
          response = await _http.patch(uri, headers: headers, body: encodedBody);
        case 'DELETE':
          response = await _http.delete(uri, headers: headers, body: encodedBody);
        default:
          throw ArgumentError.value(method, 'method', 'Método HTTP não suportado.');
      }
    } on http.ClientException {
      throw const ApiException(
        'Não foi possível conectar ao Conecta+. Confira se a API está iniciada e tente novamente.',
      );
    }

    final dynamic decoded = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map<String, dynamic>
          ? decoded['message']?.toString()
          : null;
      throw ApiException(
        message ?? 'Não foi possível concluir a solicitação (${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }
    if (decoded is Map<String, dynamic> || decoded is List) return decoded;
    throw const ApiException('A API retornou uma resposta inválida.');
  }

  Future<void> _storeResponseToken(Map<String, dynamic> response) async {
    final token = response['token'];
    if (token is! String || token.isEmpty) {
      throw const ApiException('A API não retornou uma sessão válida.');
    }
    await _tokenStore.write(token);
  }

  List<Map<String, dynamic>> _mapList(dynamic response) {
    if (response is List) {
      return response.whereType<Map<String, dynamic>>().toList();
    }
    throw const ApiException('A API retornou uma lista inválida.');
  }

  Map<String, dynamic> _mapObject(dynamic response) {
    if (response is Map<String, dynamic>) return response;
    throw const ApiException('A API retornou um objeto inválido.');
  }

  String _dateOnly(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  void close() => _http.close();
}

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

abstract interface class TokenStore {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> clear();
}

class SecureTokenStore implements TokenStore {
  SecureTokenStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _tokenKey = 'conecta_plus_access_token';
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _tokenKey);

  @override
  Future<void> write(String token) => _storage.write(key: _tokenKey, value: token);

  @override
  Future<void> clear() => _storage.delete(key: _tokenKey);
}
