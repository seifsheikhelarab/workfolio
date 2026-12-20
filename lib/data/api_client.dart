import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'event_stream_transport.dart';
import 'token_store.dart';

String contentTypeForImage(List<int> bytes) {
  if (bytes.length >= 4 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4e &&
      bytes[3] == 0x47) {
    return 'image/png';
  }
  if (bytes.length >= 4 &&
      bytes[0] == 0x47 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x38) {
    return 'image/gif';
  }
  if (bytes.length >= 12 &&
      bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46 &&
      bytes[8] == 0x57 &&
      bytes[9] == 0x45 &&
      bytes[10] == 0x42 &&
      bytes[11] == 0x50) {
    return 'image/webp';
  }
  return 'image/jpeg';
}

class ApiException implements Exception {
  ApiException(this.statusCode, this.code, this.message);

  final int statusCode;
  final String code;
  final String message;

  @override
  String toString() => message;
}

/// Content type for a legal or identity document upload.
String contentTypeForDocument(String name, List<int> bytes) {
  final lower = name.toLowerCase();
  if (lower.endsWith('.pdf')) return 'application/pdf';
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.gif')) return 'image/gif';
  if (lower.endsWith('.webp')) return 'image/webp';
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
  return contentTypeForImage(bytes);
}

class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  static const String baseUrl = String.fromEnvironment(
    'WORKFOLIO_API_URL',
    defaultValue: 'https://workfolio-server.seifsheikhelarab.workers.dev',
  );
  http.Client _client = http.Client();
  TokenStore _tokenStore = const SharedPreferencesTokenStore();
  String? _token;
  String? _lastAuthToken;

  /// How long one HTTP attempt may take before it counts as a timeout.
  @visibleForTesting
  Duration requestTimeout = const Duration(seconds: 15);

  /// Replaces the HTTP client, e.g. with a `MockClient` in widget tests.
  @visibleForTesting
  set httpClient(http.Client client) => _client = client;

  /// Replaces token persistence. `main` installs [TokenStore.platform];
  /// tests keep the SharedPreferences fallback so no platform channel runs.
  set tokenStore(TokenStore store) => _tokenStore = store;

  void Function()? onUnauthorized;

  bool get isAuthenticated => _token != null;

  Future<void> restoreSession() async {
    _token = await _tokenStore.read();
  }

  Future<void> _storeToken(String? token, {bool persist = true}) async {
    _token = token;
    if (token == null || !persist) {
      await _tokenStore.clear();
    } else {
      await _tokenStore.write(token);
    }
  }

  /// Drops the in-memory and persisted session token.
  Future<void> clearSession() => _storeToken(null);

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Future<http.Response> _dispatch(
    String method,
    Uri uri,
    Map<String, String> headers,
    String? encoded,
  ) => switch (method) {
    'GET' => _client.get(uri, headers: headers),
    'POST' => _client.post(uri, headers: headers, body: encoded),
    'PATCH' => _client.patch(uri, headers: headers, body: encoded),
    'PUT' => _client.put(uri, headers: headers, body: encoded),
    'DELETE' => _client.delete(uri, headers: headers),
    _ => throw ArgumentError('Unsupported method $method'),
  };

  /// Sends one request with a timeout, retrying a GET once on network errors
  /// because GET is idempotent.
  Future<http.Response> _send(
    String method,
    Uri uri,
    Map<String, String> headers,
    String? encoded,
  ) async {
    for (var attempt = 1; ; attempt++) {
      try {
        return await _dispatch(
          method,
          uri,
          headers,
          encoded,
        ).timeout(requestTimeout);
      } on TimeoutException {
        if (method == 'GET' && attempt < 2) continue;
        throw ApiException(
          0,
          'timeout',
          'The server did not answer in time. Check your connection and try '
              'again.',
        );
      } on http.ClientException {
        if (method == 'GET' && attempt < 2) continue;
        throw ApiException(
          0,
          'network_error',
          'Could not reach the server. Check your connection and try again.',
        );
      }
    }
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) async {
    final headers = <String, String>{
      if (body != null) 'content-type': 'application/json',
      if (authenticated && _token != null) 'authorization': 'Bearer $_token',
    };
    final encoded = body == null ? null : jsonEncode(body);
    final response = await _send(method, _uri(path), headers, encoded);

    final text = utf8.decode(response.bodyBytes);
    _lastAuthToken = response.headers['set-auth-token'];
    final decoded = text.isEmpty ? <String, dynamic>{} : jsonDecode(text);
    if (response.statusCode >= 400) {
      final map = decoded is Map<String, dynamic>
          ? decoded
          : <String, dynamic>{};
      final error = map['error'];
      final code = error is Map
          ? error['code'] as String?
          : map['code'] as String?;
      final message = error is Map
          ? error['message'] as String?
          : map['message'] as String?;
      if (response.statusCode == 401 && authenticated) {
        await _storeToken(null);
        onUnauthorized?.call();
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
    bool remember = true,
  }) async {
    final data = await _request(
      'POST',
      '/api/auth/sign-in/email',
      body: {'email': email, 'password': password},
      authenticated: false,
    );
    await _storeToken(
      _lastAuthToken ?? data['token'] as String?,
      persist: remember,
    );
    return data;
  }

  Future<Map<String, dynamic>> socialSignInWithIdToken({
    required String provider,
    required String idToken,
  }) async {
    final data = await _request(
      'POST',
      '/api/auth/sign-in/social',
      body: {
        'provider': provider,
        'idToken': {'token': idToken},
      },
      authenticated: false,
    );
    await _storeToken(_lastAuthToken ?? data['token'] as String?);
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
    await _storeToken(_lastAuthToken ?? data['token'] as String?);
    return data;
  }

  Future<void> signOut() async {
    try {
      await _request('POST', '/api/auth/sign-out');
    } finally {
      await _storeToken(null);
    }
  }

  Future<Map<String, dynamic>> requestPasswordReset({
    required String email,
    String? redirectTo,
  }) => _request(
    'POST',
    '/api/auth/request-password-reset',
    body: {'email': email, if (redirectTo != null) 'redirectTo': redirectTo},
    authenticated: false,
  );

  Future<Map<String, dynamic>> resetPassword({
    required String token,
    required String newPassword,
  }) => _request(
    'POST',
    '/api/auth/reset-password',
    body: {'token': token, 'newPassword': newPassword},
    authenticated: false,
  );

  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
    bool revokeOtherSessions = true,
  }) => _request(
    'POST',
    '/api/auth/change-password',
    body: {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
      'revokeOtherSessions': revokeOtherSessions,
    },
  );

  Future<Map<String, dynamic>> sendVerificationEmail({
    required String email,
    String? callbackURL,
  }) => _request(
    'POST',
    '/api/auth/send-verification-email',
    body: {'email': email, if (callbackURL != null) 'callbackURL': callbackURL},
    authenticated: false,
  );

  Future<Map<String, dynamic>> verifyEmail({
    required String token,
    String? callbackURL,
  }) {
    final query = <String, String>{
      'token': token,
      if (callbackURL != null) 'callbackURL': callbackURL,
    };
    final suffix = query.entries
        .map((entry) => '${entry.key}=${Uri.encodeQueryComponent(entry.value)}')
        .join('&');
    return _request(
      'GET',
      '/api/auth/verify-email?$suffix',
      authenticated: false,
    );
  }

  Future<Map<String, dynamic>> me() => _request('GET', '/api/v1/me');

  Future<Map<String, dynamic>> onboarding(Map<String, dynamic> body) =>
      _request('POST', '/api/v1/me/onboarding', body: body);

  Future<Map<String, dynamic>> acceptConsents(
    List<Map<String, String>> consents,
  ) => _request('POST', '/api/v1/me/consents', body: {'consents': consents});

  Future<Map<String, dynamic>> deleteAccount({String? password}) => _request(
    'POST',
    '/api/v1/me/delete-account',
    body: {if (password != null) 'password': password},
  );

  Future<Map<String, dynamic>> feed({
    String? cursor,
    String? filter,
    String? q,
  }) {
    final query = <String, String>{
      if (cursor != null) 'cursor': cursor,
      if (filter != null) 'filter': filter,
      if (q != null && q.isNotEmpty) 'q': q,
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
      _request(
        'POST',
        '/api/v1/posts/$postId/report',
        body: {'reason': reason},
      );

  Future<Map<String, dynamic>> translatePost(
    String postId,
    String targetLanguage,
  ) => _request(
    'POST',
    '/api/v1/posts/$postId/translate',
    body: {'targetLanguage': targetLanguage},
  );

  Future<Map<String, dynamic>> savedPosts({String? cursor}) {
    final suffix = cursor == null
        ? ''
        : '?cursor=${Uri.encodeQueryComponent(cursor)}';
    return _request('GET', '/api/v1/me/saved-posts$suffix');
  }

  Future<Map<String, dynamic>> postComments(String postId) =>
      _request('GET', '/api/v1/posts/$postId/comments');

  Future<Map<String, dynamic>> addComment(
    String postId,
    String body, {
    String? parentCommentId,
  }) => _request(
    'POST',
    '/api/v1/posts/$postId/comments',
    body: {
      'body': body,
      if (parentCommentId != null) 'parentCommentId': parentCommentId,
    },
  );

  Future<Map<String, dynamic>> reactToComment(String commentId, String type) =>
      _request(
        'POST',
        '/api/v1/comments/$commentId/reaction',
        body: {'type': type},
      );

  // Messaging.

  Future<Map<String, dynamic>> conversations({
    String? cursor,
    int? limit,
  }) => _request(
    'GET',
    '/api/v1/messages/conversations'
        '${_query({if (cursor != null) 'cursor': cursor, if (limit != null) 'limit': '$limit'})}',
  );

  Future<Map<String, dynamic>> createConversation(String userId) => _request(
    'POST',
    '/api/v1/messages/conversations',
    body: {'userId': userId},
  );

  Future<Map<String, dynamic>> conversationMessages(
    String id, {
    String? cursor,
    int? limit,
  }) => _request(
    'GET',
    '/api/v1/messages/conversations/$id/messages'
        '${_query({if (cursor != null) 'cursor': cursor, if (limit != null) 'limit': '$limit'})}',
  );

  Future<Map<String, dynamic>> sendMessage(
    String id, {
    String body = '',
    String kind = 'text',
    String? offerId,
  }) => _request(
    'POST',
    '/api/v1/messages/conversations/$id/messages',
    body: {
      if (body.isNotEmpty) 'body': body,
      'kind': kind,
      if (offerId != null) 'offerId': offerId,
    },
  );

  Future<Map<String, dynamic>> reportConversation(
    String id, {
    String reason = '',
  }) => _request(
    'POST',
    '/api/v1/messages/conversations/$id/report',
    body: {'reason': reason},
  );

  Future<void> readConversation(String id) async {
    await _request('POST', '/api/v1/messages/conversations/$id/read');
  }

  Future<Map<String, dynamic>> consultations() =>
      _request('GET', '/api/v1/consultations');

  Future<Map<String, dynamic>> createConsultation({
    required String category,
    required String subject,
    required String question,
  }) => _request(
    'POST',
    '/api/v1/consultations',
    body: {'category': category, 'subject': subject, 'question': question},
  );

  Future<Map<String, dynamic>> adminConsultations({String? status}) => _request(
    'GET',
    '/api/v1/admin/consultations${_query({if (status != null) 'status': status})}',
  );

  Future<Map<String, dynamic>> answerConsultation(String id, String response) =>
      _request(
        'PATCH',
        '/api/v1/admin/consultations/$id',
        body: {'response': response},
      );

  // Admin moderation queues. Every route lives under /api/v1/admin and the
  // server answers 403 for non-admins.

  static List<Map<String, dynamic>> _rowsOf(Map<String, dynamic> data) =>
      (data['data'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>();

  Future<List<Map<String, dynamic>>> adminVerifications({
    String? status,
  }) async => _rowsOf(
    await _request(
      'GET',
      '/api/v1/admin/verification${_query({if (status != null) 'status': status})}',
    ),
  );

  Future<Map<String, dynamic>> adminReviewVerification(
    String id, {
    required String status,
    String note = '',
  }) => _request(
    'PATCH',
    '/api/v1/admin/verification/$id',
    body: {'status': status, if (note.isNotEmpty) 'note': note},
  );

  Future<List<Map<String, dynamic>>> adminReports({
    String? status,
  }) async => _rowsOf(
    await _request(
      'GET',
      '/api/v1/admin/reports${_query({if (status != null) 'status': status})}',
    ),
  );

  Future<Map<String, dynamic>> adminResolveReport(
    String id, {
    required String status,
    String action = 'none',
    String note = '',
    int? expiresInDays,
  }) => _request(
    'PATCH',
    '/api/v1/admin/reports/$id',
    body: {
      'status': status,
      'action': action,
      'note': note,
      if (expiresInDays != null) 'expiresInDays': expiresInDays,
    },
  );

  Future<List<Map<String, dynamic>>> adminFeedback({
    String? status,
  }) async => _rowsOf(
    await _request(
      'GET',
      '/api/v1/admin/feedback${_query({if (status != null) 'status': status})}',
    ),
  );

  Future<Map<String, dynamic>> adminTriageFeedback(
    String id, {
    required String status,
    String note = '',
  }) => _request(
    'PATCH',
    '/api/v1/admin/feedback/$id',
    body: {'status': status, if (note.isNotEmpty) 'note': note},
  );

  Future<Map<String, dynamic>> adminModerateUser(
    String id, {
    required String action,
    String reason = '',
    int? expiresInDays,
  }) => _request(
    'PATCH',
    '/api/v1/admin/users/$id/moderation',
    body: {
      'action': action,
      'reason': reason,
      if (expiresInDays != null) 'expiresInDays': expiresInDays,
    },
  );

  Future<List<Map<String, dynamic>>> adminSafetyAlerts({
    String? status,
  }) async => _rowsOf(
    await _request(
      'GET',
      '/api/v1/admin/safety-alerts${_query({if (status != null) 'status': status})}',
    ),
  );

  Future<List<Map<String, dynamic>>> adminSafetyAlertMessages(
    String id,
  ) async => _list(
    await _request('GET', '/api/v1/admin/safety-alerts/$id/messages'),
    'items',
  );

  Future<Map<String, dynamic>> adminResolveSafetyAlert(
    String id,
    String status,
  ) => _request(
    'PATCH',
    '/api/v1/admin/safety-alerts/$id',
    body: {'status': status},
  );

  Future<List<Map<String, dynamic>>> adminDisputes({
    String? status,
  }) async => _rowsOf(
    await _request(
      'GET',
      '/api/v1/admin/disputes${_query({if (status != null) 'status': status})}',
    ),
  );

  Future<Map<String, dynamic>> adminDispute(String id) =>
      _request('GET', '/api/v1/admin/disputes/$id');

  Future<Map<String, dynamic>> adminResolveDispute(
    String id, {
    required String outcome,
    int? releaseMinor,
    int? refundMinor,
    String note = '',
  }) => _request(
    'PATCH',
    '/api/v1/admin/disputes/$id',
    body: {
      'outcome': outcome,
      if (releaseMinor != null) 'releaseMinor': releaseMinor,
      if (refundMinor != null) 'refundMinor': refundMinor,
      'note': note,
    },
  );

  Future<List<Map<String, dynamic>>> adminPayouts({
    String? status,
  }) async => _rowsOf(
    await _request(
      'GET',
      '/api/v1/admin/payouts${_query({if (status != null) 'status': status})}',
    ),
  );

  Future<Map<String, dynamic>> adminProcessPayout(
    String id, {
    required String status,
    String note = '',
  }) => _request(
    'PATCH',
    '/api/v1/admin/payouts/$id',
    body: {'status': status, 'note': note},
  );
  Future<List<Map<String, dynamic>>> freelancers({
    String? specialty,
    String? q,
  }) async {
    final query = <String, String>{
      if (specialty != null) 'specialty': specialty,
      if (q != null && q.isNotEmpty) 'q': q,
    };
    final suffix = query.isEmpty
        ? ''
        : '?${query.entries.map((entry) => '${entry.key}=${Uri.encodeQueryComponent(entry.value)}').join('&')}';
    final data = await _request('GET', '/api/v1/freelancers$suffix');
    return (data['items'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> search({
    String q = '',
    String category = 'all',
    int? limit,
  }) {
    final query = <String, String>{
      if (q.isNotEmpty) 'q': q,
      if (category != 'all') 'category': category,
      if (limit != null) 'limit': '$limit',
    };
    final suffix = query.isEmpty
        ? ''
        : '?${query.entries.map((entry) => '${entry.key}=${Uri.encodeQueryComponent(entry.value)}').join('&')}';
    return _request('GET', '/api/v1/search$suffix');
  }

  Future<List<Map<String, dynamic>>> trendingSkills({int? limit}) async {
    final suffix = limit == null ? '' : '?limit=$limit';
    final data = await _request('GET', '/api/v1/trending/skills$suffix');
    return (data['items'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
  }

  static List<Map<String, dynamic>> _itemsOf(Map<String, dynamic> data) =>
      (data['data'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>();

  String _query(Map<String, String> query) => query.isEmpty
      ? ''
      : '?${query.entries.map((entry) => '${entry.key}=${Uri.encodeQueryComponent(entry.value)}').join('&')}';

  Future<Map<String, dynamic>> jobs({
    String? q,
    String? workMode,
    String? employmentType,
    String? cursor,
  }) {
    final query = <String, String>{
      if (q != null && q.isNotEmpty) 'q': q,
      if (workMode != null) 'workMode': workMode,
      if (employmentType != null) 'employmentType': employmentType,
      if (cursor != null) 'cursor': cursor,
    };
    final suffix = _query(query);
    return _request('GET', '/api/v1/jobs$suffix');
  }

  Future<Map<String, dynamic>> job(String id) =>
      _request('GET', '/api/v1/jobs/$id');

  Future<Map<String, dynamic>> createJob(Map<String, dynamic> body) =>
      _request('POST', '/api/v1/jobs', body: body);

  Future<Map<String, dynamic>> updateJob(
    String id,
    Map<String, dynamic> body,
  ) => _request('PATCH', '/api/v1/jobs/$id', body: body);

  Future<void> deleteJob(String id) async {
    await _request('DELETE', '/api/v1/jobs/$id');
  }

  Future<Map<String, dynamic>> toggleJobSave(String jobId) =>
      _request('POST', '/api/v1/jobs/$jobId/save');

  Future<Map<String, dynamic>> applyToJob(String jobId, {String note = ''}) =>
      _request('POST', '/api/v1/jobs/$jobId/apply', body: {'note': note});

  Future<Map<String, dynamic>> withdrawJobApplication(String jobId) =>
      _request('POST', '/api/v1/jobs/$jobId/apply/withdraw');

  Future<List<Map<String, dynamic>>> jobApplications(String jobId) async =>
      _itemsOf(await _request('GET', '/api/v1/jobs/$jobId/applications'));

  Future<Map<String, dynamic>> updateJobApplication(
    String jobId,
    String applicationId,
    String status,
  ) => _request(
    'PATCH',
    '/api/v1/jobs/$jobId/applications/$applicationId',
    body: {'status': status},
  );

  Future<Map<String, dynamic>> opportunityQuota() =>
      _request('GET', '/api/v1/me/opportunity-quota');

  Future<List<Map<String, dynamic>>> myJobs() async =>
      _itemsOf(await _request('GET', '/api/v1/me/jobs'));

  Future<List<Map<String, dynamic>>> myJobApplications() async =>
      _itemsOf(await _request('GET', '/api/v1/me/applications'));

  Future<List<Map<String, dynamic>>> savedJobs() async =>
      _itemsOf(await _request('GET', '/api/v1/me/saved-jobs'));

  Future<Map<String, dynamic>> projects({
    String? q,
    String? specialty,
    String? workMode,
    String? status,
    String? cursor,
  }) => _request(
    'GET',
    '/api/v1/projects${_query({if (q != null && q.isNotEmpty) 'q': q, if (specialty != null && specialty.isNotEmpty) 'specialty': specialty, if (workMode != null) 'workMode': workMode, if (status != null) 'status': status, if (cursor != null) 'cursor': cursor})}',
  );

  Future<Map<String, dynamic>> createProject(Map<String, dynamic> body) =>
      _request('POST', '/api/v1/projects', body: body);

  Future<Map<String, dynamic>> project(String id) =>
      _request('GET', '/api/v1/projects/$id');

  Future<Map<String, dynamic>> updateProject(
    String id,
    Map<String, dynamic> body,
  ) => _request('PATCH', '/api/v1/projects/$id', body: body);

  Future<void> deleteProject(String id) async {
    await _request('DELETE', '/api/v1/projects/$id');
  }

  Future<Map<String, dynamic>> toggleProjectInterest(String id) =>
      _request('POST', '/api/v1/projects/$id/interest');

  Future<Map<String, dynamic>> toggleProjectSave(String id) =>
      _request('POST', '/api/v1/projects/$id/save');

  Future<Map<String, dynamic>> applyToProject(
    String id, {
    required String proposal,
  }) => _request(
    'POST',
    '/api/v1/projects/$id/apply',
    body: {'proposal': proposal},
  );

  Future<Map<String, dynamic>> withdrawProjectApplication(String id) =>
      _request('POST', '/api/v1/projects/$id/apply/withdraw');

  Future<List<Map<String, dynamic>>> projectApplications(
    String projectId,
  ) async => _itemsOf(
    await _request('GET', '/api/v1/projects/$projectId/applications'),
  );

  Future<Map<String, dynamic>> updateProjectApplication(
    String projectId,
    String applicationId,
    String status,
  ) => _request(
    'PATCH',
    '/api/v1/projects/$projectId/applications/$applicationId',
    body: {'status': status},
  );

  Future<List<Map<String, dynamic>>> myProjects() async =>
      _itemsOf(await _request('GET', '/api/v1/me/projects'));

  Future<List<Map<String, dynamic>>> savedProjects() async =>
      _itemsOf(await _request('GET', '/api/v1/me/saved-projects'));

  Future<List<Map<String, dynamic>>> myProjectApplications() async =>
      _itemsOf(await _request('GET', '/api/v1/me/project-applications'));

  static List<Map<String, dynamic>> _list(
    Map<String, dynamic> data,
    String key,
  ) => (data[key] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>();

  // Offers.

  Future<Map<String, dynamic>> createOffer(Map<String, dynamic> body) =>
      _request('POST', '/api/v1/offers', body: body);

  Future<Map<String, dynamic>> offers({
    String? cursor,
    String? box,
  }) => _request(
    'GET',
    '/api/v1/offers${_query({if (cursor != null) 'cursor': cursor, if (box != null) 'box': box})}',
  );

  Future<Map<String, dynamic>> offer(String id) =>
      _request('GET', '/api/v1/offers/$id');

  Future<Map<String, dynamic>> updateOffer(
    String id,
    Map<String, dynamic> body,
  ) => _request('PATCH', '/api/v1/offers/$id', body: body);

  Future<Map<String, dynamic>> sendOffer(String id) =>
      _request('POST', '/api/v1/offers/$id/send');

  Future<Map<String, dynamic>> acceptOffer(String id) =>
      _request('POST', '/api/v1/offers/$id/accept');

  Future<Map<String, dynamic>> declineOffer(String id) =>
      _request('POST', '/api/v1/offers/$id/decline');

  Future<Map<String, dynamic>> withdrawOffer(String id) =>
      _request('POST', '/api/v1/offers/$id/withdraw');

  // Workspaces.

  Future<List<Map<String, dynamic>>> workspaces() async =>
      _list(await _request('GET', '/api/v1/workspaces'), 'items');

  Future<Map<String, dynamic>> workspace(String id) =>
      _request('GET', '/api/v1/workspaces/$id');

  Future<Map<String, dynamic>> submitDeliverable(
    String workspaceId, {
    required List<String> fileKeys,
    String note = '',
  }) => _request(
    'POST',
    '/api/v1/workspaces/$workspaceId/deliverables',
    body: {'fileKeys': fileKeys, 'note': note},
  );

  Future<Map<String, dynamic>> approveDeliverable(
    String workspaceId,
    String deliverableId,
  ) => _request(
    'POST',
    '/api/v1/workspaces/$workspaceId/deliverables/$deliverableId/approve',
  );

  Future<Map<String, dynamic>> requestRevision(
    String workspaceId,
    String deliverableId, {
    String reviewNote = '',
  }) => _request(
    'POST',
    '/api/v1/workspaces/$workspaceId/deliverables/$deliverableId/request-revision',
    body: {'reviewNote': reviewNote},
  );

  Future<Map<String, dynamic>> deliverableDownload(
    String workspaceId,
    String deliverableId,
    String key,
  ) => _request(
    'GET',
    '/api/v1/workspaces/$workspaceId/deliverables/$deliverableId/download?key=${Uri.encodeQueryComponent(key)}',
  );

  Future<Map<String, dynamic>> requestDeadlineExtension(
    String workspaceId, {
    required DateTime proposedDeadline,
    String reason = '',
  }) => _request(
    'POST',
    '/api/v1/workspaces/$workspaceId/deadline-extensions',
    body: {
      'proposedDeadline': proposedDeadline.toUtc().toIso8601String(),
      'reason': reason,
    },
  );

  Future<Map<String, dynamic>> respondToDeadlineExtension(
    String workspaceId,
    String extensionId,
    String status,
  ) => _request(
    'PATCH',
    '/api/v1/workspaces/$workspaceId/deadline-extensions/$extensionId',
    body: {'status': status},
  );

  // Disputes.

  Future<Map<String, dynamic>> openDispute(
    String workspaceId, {
    required String reason,
    required String description,
  }) => _request(
    'POST',
    '/api/v1/workspaces/$workspaceId/disputes',
    body: {'reason': reason, 'description': description},
  );

  Future<List<Map<String, dynamic>>> disputes() async =>
      _list(await _request('GET', '/api/v1/disputes'), 'items');

  Future<Map<String, dynamic>> dispute(String id) =>
      _request('GET', '/api/v1/disputes/$id');

  Future<Map<String, dynamic>> addDisputeEvidence(
    String disputeId, {
    required String fileKey,
    String note = '',
  }) => _request(
    'POST',
    '/api/v1/disputes/$disputeId/evidence',
    body: {'fileKey': fileKey, 'note': note},
  );

  // Payments and payouts.

  Future<Map<String, dynamic>> paymentConfig() =>
      _request('GET', '/api/v1/payments/config');

  Future<Map<String, dynamic>> startWorkspaceCheckout(
    String workspaceId, {
    String? successUrl,
    String? cancelUrl,
  }) => _request(
    'POST',
    '/api/v1/payments/checkout',
    body: {
      'workspaceId': workspaceId,
      if (successUrl != null) 'successUrl': successUrl,
      if (cancelUrl != null) 'cancelUrl': cancelUrl,
    },
  );

  Future<Map<String, dynamic>> paymentSummary() =>
      _request('GET', '/api/v1/payments/summary');

  Future<Map<String, dynamic>> paymentTransactions({
    String? cursor,
    int? limit,
  }) => _request(
    'GET',
    '/api/v1/payments/transactions${_query({if (cursor != null) 'cursor': cursor, if (limit != null) 'limit': '$limit'})}',
  );

  Future<List<Map<String, dynamic>>> payoutMethods() async =>
      _list(await _request('GET', '/api/v1/payments/payout-methods'), 'items');

  Future<Map<String, dynamic>> createPayoutMethod(Map<String, dynamic> body) =>
      _request('POST', '/api/v1/payments/payout-methods', body: body);

  Future<Map<String, dynamic>> deletePayoutMethod(String id) =>
      _request('DELETE', '/api/v1/payments/payout-methods/$id');

  Future<List<Map<String, dynamic>>> payouts() async =>
      _list(await _request('GET', '/api/v1/payments/payouts'), 'items');

  Future<Map<String, dynamic>> requestPayout({
    required String methodId,
    required int amountMinor,
    String note = '',
  }) => _request(
    'POST',
    '/api/v1/payments/payouts',
    body: {'methodId': methodId, 'amountMinor': amountMinor, 'note': note},
  );

  Future<Map<String, dynamic>> workspacePayments(String workspaceId) =>
      _request('GET', '/api/v1/workspaces/$workspaceId/payments');

  // Company subscriptions.

  Future<Map<String, dynamic>> organizationSubscription(
    String organizationId,
  ) => _request('GET', '/api/v1/organizations/$organizationId/subscription');

  Future<Map<String, dynamic>> startSubscriptionCheckout(
    String organizationId,
  ) => _request(
    'POST',
    '/api/v1/organizations/$organizationId/subscription/checkout',
  );

  Future<Map<String, dynamic>> sponsorJob(
    String jobId, {
    String? successUrl,
    String? cancelUrl,
  }) => _request(
    'POST',
    '/api/v1/jobs/$jobId/sponsor',
    body: {
      if (successUrl != null) 'successUrl': successUrl,
      if (cancelUrl != null) 'cancelUrl': cancelUrl,
    },
  );

  // Business Suite recruitment and team contracts.

  Future<Map<String, dynamic>> recruitmentPipeline(
    String organizationId, {
    String? stage,
    String? cursor,
  }) => _request(
    'GET',
    '/api/v1/organizations/$organizationId/recruitment${_query({if (stage != null) 'stage': stage, if (cursor != null) 'cursor': cursor})}',
  );

  Future<Map<String, dynamic>> advancePipelineStage(
    String organizationId,
    String applicationId,
    String stage,
  ) => _request(
    'PATCH',
    '/api/v1/organizations/$organizationId/recruitment/$applicationId',
    body: {'stage': stage},
  );

  Future<List<Map<String, dynamic>>> organizationRecommendations(
    String organizationId, {
    List<String> skills = const [],
    String? category,
    String? availability,
    int? limit,
  }) async => _list(
    await _request(
      'GET',
      '/api/v1/organizations/$organizationId/recommendations${_query({if (skills.isNotEmpty) 'skills': skills.join(','), if (category != null) 'category': category, if (availability != null) 'availability': availability, if (limit != null) 'limit': '$limit'})}',
    ),
    'items',
  );

  Future<List<Map<String, dynamic>>> teamRequests(
    String organizationId,
  ) async => _list(
    await _request(
      'GET',
      '/api/v1/organizations/$organizationId/team-requests',
    ),
    'items',
  );

  Future<Map<String, dynamic>> createTeamRequest(
    String organizationId,
    Map<String, dynamic> body,
  ) => _request(
    'POST',
    '/api/v1/organizations/$organizationId/team-requests',
    body: body,
  );

  Future<List<Map<String, dynamic>>> teamRequestRecommendations(
    String organizationId,
    String requestId, {
    int? limit,
  }) async => _list(
    await _request(
      'GET',
      '/api/v1/organizations/$organizationId/team-requests/$requestId/recommendations${_query({if (limit != null) 'limit': '$limit'})}',
    ),
    'items',
  );

  Future<Map<String, dynamic>> teamRequestBriefUrl(
    String organizationId,
    String requestId,
    String key,
  ) => _request(
    'GET',
    '/api/v1/organizations/$organizationId/team-requests/$requestId/briefs?key=${Uri.encodeQueryComponent(key)}',
  );

  Future<List<Map<String, dynamic>>> teamContracts(
    String organizationId,
  ) async {
    final data = await _request(
      'GET',
      '/api/v1/organizations/$organizationId/team-contracts',
    );
    return (data['data'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> createTeamContract(
    String organizationId,
    Map<String, dynamic> body,
  ) => _request(
    'POST',
    '/api/v1/organizations/$organizationId/team-contracts',
    body: body,
  );

  Future<Map<String, dynamic>> sendTeamContract(
    String organizationId,
    String contractId,
  ) => _request(
    'POST',
    '/api/v1/organizations/$organizationId/team-contracts/$contractId/send',
  );

  Future<Map<String, dynamic>> cancelTeamContract(
    String organizationId,
    String contractId,
  ) => _request(
    'POST',
    '/api/v1/organizations/$organizationId/team-contracts/$contractId/cancel',
  );

  Future<List<Map<String, dynamic>>> myTeamContracts() async =>
      _list(await _request('GET', '/api/v1/me/team-contracts'), 'items');

  Future<Map<String, dynamic>> respondToTeamContract(
    String contractId, {
    required bool accept,
  }) => _request(
    'POST',
    '/api/v1/team-contracts/$contractId/respond',
    body: {'accept': accept},
  );

  Future<Map<String, dynamic>> notifications({
    String? cursor,
    int? limit,
  }) => _request(
    'GET',
    '/api/v1/notifications'
        '${_query({if (cursor != null) 'cursor': cursor, if (limit != null) 'limit': '$limit'})}',
  );

  Future<Map<String, dynamic>> markNotificationRead(String id) =>
      _request('POST', '/api/v1/notifications/$id/read');

  Future<void> markNotificationsRead() async {
    await _request('POST', '/api/v1/notifications/read-all');
  }

  // Push devices.

  Future<List<Map<String, dynamic>>> devices() async =>
      _itemsOf(await _request('GET', '/api/v1/me/devices'));

  Future<Map<String, dynamic>> registerDevice({
    required String token,
    required String platform,
  }) => _request(
    'POST',
    '/api/v1/me/devices',
    body: {'token': token, 'platform': platform},
  );

  Future<void> unregisterDevice(String token) async {
    await _request(
      'DELETE',
      '/api/v1/me/devices/${Uri.encodeComponent(token)}',
    );
  }

  /// Opens the server-sent events stream with the session bearer token.
  Stream<List<int>> openEvents() => openEventStream(_uri('/api/v1/events'), {
    'accept': 'text/event-stream',
    'cache-control': 'no-cache',
    if (_token != null) 'authorization': 'Bearer $_token',
  }, _client);

  Future<Map<String, dynamic>> toggleFollow(String userId) =>
      _request('POST', '/api/v1/profiles/$userId/follow');

  Future<Map<String, dynamic>> publicProfile(String id) =>
      _request('GET', '/api/v1/profiles/$id');

  Future<Map<String, dynamic>> toggleProfileSave(String userId) =>
      _request('POST', '/api/v1/profiles/$userId/save');

  Future<Map<String, dynamic>> blockProfile(String userId) =>
      _request('POST', '/api/v1/profiles/$userId/block');

  Future<Map<String, dynamic>> unblockProfile(String userId) =>
      _request('DELETE', '/api/v1/profiles/$userId/block');

  Future<Map<String, dynamic>> reportProfile(String userId, String reason) =>
      _request(
        'POST',
        '/api/v1/profiles/$userId/report',
        body: {'reason': reason},
      );

  Future<Map<String, dynamic>> reviewProfile(
    String userId, {
    required int rating,
    String body = '',
  }) => _request(
    'POST',
    '/api/v1/profiles/$userId/reviews',
    body: {'rating': rating, 'body': body},
  );

  Future<List<Map<String, dynamic>>> blockedUsers() async {
    final data = await _request('GET', '/api/v1/me/blocked-users');
    return (data['data'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> savedProfiles() async {
    final data = await _request('GET', '/api/v1/me/saved-profiles');
    return (data['data'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> createPost({
    required String body,
    String kind = 'text',
    List<String> tags = const [],
  }) => _request(
    'POST',
    '/api/v1/posts',
    body: {'body': body, 'kind': kind, 'tags': tags},
  );

  Future<Map<String, dynamic>> myPortfolio() =>
      _request('GET', '/api/v1/me/portfolio');

  Future<Map<String, dynamic>> addPortfolio({
    required String title,
    required String description,
    String? imageKey,
  }) => _request(
    'POST',
    '/api/v1/me/portfolio',
    body: {
      'title': title,
      'description': description,
      if (imageKey != null) 'imageKey': imageKey,
    },
  );

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> body) =>
      _request('PATCH', '/api/v1/me/profile', body: body);

  Future<Map<String, dynamic>> updateUser({String? name}) => _request(
    'POST',
    '/api/auth/update-user',
    body: {if (name != null) 'name': name},
  );

  Future<Map<String, dynamic>> updateSettings(Map<String, dynamic> body) =>
      _request('PATCH', '/api/v1/me/settings', body: body);

  Future<Map<String, dynamic>> submitVerification(Map<String, dynamic> body) =>
      _request('POST', '/api/v1/me/verification', body: body);

  Future<List<Map<String, dynamic>>> myVerification() async {
    final data = await _request('GET', '/api/v1/me/verification');
    return (data['data'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> updateCompanyProfile(
    String organizationId,
    Map<String, dynamic> body,
  ) => _request(
    'PATCH',
    '/api/v1/organizations/$organizationId/company',
    body: body,
  );

  Future<Map<String, dynamic>> sendFeedback({
    required String type,
    required String subject,
    required String body,
  }) => _request(
    'POST',
    '/api/v1/feedback',
    body: {'type': type, 'subject': subject, 'body': body},
  );

  Future<String> uploadBytes({
    required String area,
    required String contentType,
    required List<int> bytes,
  }) async {
    final presigned = await _request(
      'POST',
      '/api/v1/uploads/presign',
      body: {'area': area, 'contentType': contentType, 'size': bytes.length},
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
