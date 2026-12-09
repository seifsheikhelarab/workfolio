import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiException implements Exception {
  ApiException(this.statusCode, this.code, this.message);

  final int statusCode;
  final String code;
  final String message;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  static const String baseUrl = String.fromEnvironment(
    'WORKFOLIO_API_URL',
    defaultValue: 'https://workfolio-server.seifsheikhelarab.workers.dev',
  );
  static const String _tokenKey = 'auth_token';

  final http.Client _client = http.Client();
  String? _token;

  bool get isAuthenticated => _token != null;

  Future<void> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
  }

  Future<void> _storeToken(String? token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    if (token == null) {
      await prefs.remove(_tokenKey);
    } else {
      await prefs.setString(_tokenKey, token);
    }
  }

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) async {
    final headers = <String, String>{
      if (body != null) 'content-type': 'application/json',
      if (authenticated && _token != null)
        'authorization': 'Bearer $_token',
    };
    final encoded = body == null ? null : jsonEncode(body);
    final uri = _uri(path);
    final response = switch (method) {
      'GET' => await _client.get(uri, headers: headers),
      'POST' => await _client.post(uri, headers: headers, body: encoded),
      'PATCH' => await _client.patch(uri, headers: headers, body: encoded),
      'PUT' => await _client.put(uri, headers: headers, body: encoded),
      'DELETE' => await _client.delete(uri, headers: headers),
      _ => throw ArgumentError('Unsupported method $method'),
    };

    final text = utf8.decode(response.bodyBytes);
    final decoded = text.isEmpty ? <String, dynamic>{} : jsonDecode(text);
    if (response.statusCode >= 400) {
      final map = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
      final error = map['error'];
      final code = error is Map
          ? error['code'] as String?
          : map['code'] as String?;
      final message = error is Map
          ? error['message'] as String?
          : map['message'] as String?;
      if (response.statusCode == 401 && authenticated) {
        await _storeToken(null);
      }
      throw ApiException(
        response.statusCode,
        code ?? 'request_failed',
        message ?? 'Request failed (${response.statusCode})',
      );
    }
    return decoded is Map<String, dynamic> ? decoded : {'data': decoded};
  }

  Future<Map<String, dynamic>> signIn({
    required String email,
    required String password,
  }) async {
    final data = await _request(
      'POST',
      '/api/auth/sign-in/email',
      body: {'email': email, 'password': password},
      authenticated: false,
    );
    await _storeToken(data['token'] as String?);
    return data;
  }

  Future<Map<String, dynamic>> signUp({
    required String email,
    required String password,
    required String name,
    required String accountType,
  }) async {
    final data = await _request(
      'POST',
      '/api/auth/sign-up/email',
      body: {
        'email': email,
        'password': password,
        'name': name,
        'accountType': accountType,
      },
      authenticated: false,
    );
    await _storeToken(data['token'] as String?);
    return data;
  }

  Future<void> signOut() async {
    try {
      await _request('POST', '/api/auth/sign-out');
    } finally {
      await _storeToken(null);
    }
  }

  Future<Map<String, dynamic>> me() => _request('GET', '/api/v1/me');

  Future<Map<String, dynamic>> onboarding(Map<String, dynamic> body) =>
      _request('POST', '/api/v1/me/onboarding', body: body);

  Future<Map<String, dynamic>> feed({String? cursor, String? filter}) {
    final query = <String, String>{
      if (cursor != null) 'cursor': cursor,
      if (filter != null) 'filter': filter,
    };
    final suffix = query.isEmpty
        ? ''
        : '?${query.entries.map((entry) => '${entry.key}=${Uri.encodeQueryComponent(entry.value)}').join('&')}';
    return _request('GET', '/api/v1/posts$suffix');
  }

  Future<Map<String, dynamic>> togglePostLike(String postId) =>
      _request('POST', '/api/v1/posts/$postId/like');

  Future<Map<String, dynamic>> togglePostSave(String postId) =>
      _request('POST', '/api/v1/posts/$postId/save');

  Future<Map<String, dynamic>> togglePostRepost(String postId) =>
      _request('POST', '/api/v1/posts/$postId/repost');

  Future<Map<String, dynamic>> togglePostInterest(String postId) =>
      _request('POST', '/api/v1/posts/$postId/interest');

  Future<Map<String, dynamic>> reportPost(String postId, String reason) =>
      _request('POST', '/api/v1/posts/$postId/report', body: {'reason': reason});

  Future<Map<String, dynamic>> postComments(String postId) =>
      _request('GET', '/api/v1/posts/$postId/comments');

  Future<Map<String, dynamic>> addComment(String postId, String body) =>
      _request('POST', '/api/v1/posts/$postId/comments', body: {'body': body});

  Future<Map<String, dynamic>> reactToComment(
    String commentId,
    String type,
  ) => _request('POST', '/api/v1/comments/$commentId/reaction', body: {
    'type': type,
  });

  Future<Map<String, dynamic>> notifications() =>
      _request('GET', '/api/v1/notifications');

  Future<void> markNotificationsRead() async {
    await _request('POST', '/api/v1/notifications/read-all');
  }

  Future<Map<String, dynamic>> createPost({
    required String body,
    String kind = 'text',
    List<String> tags = const [],
  }) => _request('POST', '/api/v1/posts', body: {
    'body': body,
    'kind': kind,
    'tags': tags,
  });

  Future<Map<String, dynamic>> addPortfolio({
    required String title,
    required String description,
    String? imageKey,
  }) => _request('POST', '/api/v1/me/portfolio', body: {
    'title': title,
    'description': description,
    if (imageKey != null) 'imageKey': imageKey,
  });

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> body) =>
      _request('PATCH', '/api/v1/me/profile', body: body);

  Future<Map<String, dynamic>> updateUser({String? name}) =>
      _request('POST', '/api/auth/update-user', body: {
        if (name != null) 'name': name,
      });

  Future<Map<String, dynamic>> updateSettings(Map<String, dynamic> body) =>
      _request('PATCH', '/api/v1/me/settings', body: body);

  Future<Map<String, dynamic>> submitVerification(
    Map<String, dynamic> body,
  ) => _request('POST', '/api/v1/me/verification', body: body);

  Future<Map<String, dynamic>> myVerification() =>
      _request('GET', '/api/v1/me/verification');

  Future<String> uploadBytes({
    required String area,
    required String contentType,
    required List<int> bytes,
  }) async {
    final presigned = await _request(
      'POST',
      '/api/v1/uploads/presign',
      body: {'area': area, 'contentType': contentType},
    );
    final uploadUrl = presigned['uploadUrl'] as String;
    final key = presigned['key'] as String;
    final response = await _client.put(
      Uri.parse(uploadUrl),
      headers: {'content-type': contentType},
      body: bytes,
    );
    if (response.statusCode >= 300) {
      throw ApiException(
        response.statusCode,
        'upload_failed',
        'Could not upload the file',
      );
    }
    return key;
  }
}
