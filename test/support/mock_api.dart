import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:workfolio/data/api_client.dart';

/// Installs a [MockClient] on the [ApiClient] singleton with canned JSON.
///
/// Unmatched endpoints answer `{}` with status 200 so local-only flows keep
/// working without a network. Call it from `setUp`; every install replaces the
/// previous client.
void installMockApi({
  List<Map<String, dynamic>> jobs = const [],
  List<Map<String, dynamic>> posts = const [],
  List<Map<String, dynamic>> conversations = const [],
  List<Map<String, dynamic>> freelancers = const [],
  Map<String, dynamic> me = const {},
}) {
  ApiClient.instance.httpClient = MockClient((request) async {
    final path = request.url.path;
    final Object body = switch (path) {
      '/api/v1/jobs' => {'items': jobs, 'nextCursor': null},
      '/api/v1/posts' => {'items': posts, 'nextCursor': null},
      '/api/v1/messages/conversations' => {'data': conversations},
      '/api/v1/freelancers' => {'items': freelancers, 'nextCursor': null},
      '/api/auth/sign-in/email' => {'token': 'test-token'},
      '/api/v1/me' => me,
      _ when path.endsWith('/messages') => {'items': const []},
      _ => const <String, Object>{},
    };
    return http.Response(
      jsonEncode(body),
      200,
      headers: {'content-type': 'application/json'},
    );
  });
}

Map<String, dynamic> jobFixture({
  required String title,
  String companyName = 'Nile Labs',
  String location = 'Cairo',
  String employmentType = 'full_time',
  String salaryText = '15k EGP',
}) => {
  'id': 'job-$title',
  'title': title,
  'companyName': companyName,
  'location': location,
  'employmentType': employmentType,
  'salaryText': salaryText,
  'workMode': 'remote',
  'viewer': {'saved': false, 'applied': false},
};

Map<String, dynamic> postFixture({
  required String author,
  String body = 'A post from the feed',
}) => {
  'id': 'post-$author',
  'authorId': 'user-$author',
  'author': {'id': 'user-$author', 'name': author, 'headline': 'Designer'},
  'body': body,
  'kind': 'text',
  'tags': const <String>[],
  'createdAt': '2026-01-01T00:00:00.000Z',
  'counts': {'likes': 0, 'comments': 0, 'reposts': 0},
  'viewer': {
    'liked': false,
    'saved': false,
    'reposted': false,
    'interested': false,
  },
};

Map<String, dynamic> conversationFixture({
  required String id,
  required String name,
}) => {
  'id': id,
  'otherUser': {'id': 'user-$id', 'name': name},
  'lastMessage': {'body': 'Hello there'},
  'updatedAt': '2026-01-01T00:00:00.000Z',
};
