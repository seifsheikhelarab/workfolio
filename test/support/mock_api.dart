import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:workfolio/data/api_client.dart';

/// Installs a [MockClient] on the [ApiClient] singleton with canned JSON.
///
/// Unmatched endpoints answer `{}` with status 200 so local-only flows keep
/// working without a network. Call it from `setUp`; every install replaces the
/// previous client. Pass [requests] to record every outgoing request.
void installMockApi({
  List<Map<String, dynamic>> jobs = const [],
  List<Map<String, dynamic>> posts = const [],
  List<Map<String, dynamic>> conversations = const [],
  List<Map<String, dynamic>> freelancers = const [],
  Map<String, dynamic> me = const {},
  Map<String, dynamic> search = const {},
  List<Map<String, dynamic>> trending = const [],
  Map<String, dynamic> profile = const {},
  List<Map<String, dynamic>> blockedUsers = const [],
  List<Map<String, dynamic>> savedProfiles = const [],
  List<Map<String, dynamic>> savedPosts = const [],
  String translatedText = 'Translated post',
  List<http.Request>? requests,
}) {
  http.Response json(Object body, [int status = 200]) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json'},
  );

  ApiClient.instance.httpClient = MockClient((request) async {
    requests?.add(request);
    final path = request.url.path;

    final profileAction = RegExp(
      r'^/api/v1/profiles/([^/]+)/(save|block|report|reviews)$',
    ).firstMatch(path);
    if (profileAction != null) {
      return json(switch (profileAction.group(2)) {
        'save' => {'saved': true},
        'block' => {'blocked': request.method != 'DELETE'},
        'report' => {'id': 'report-1', 'status': 'open'},
        _ => {'id': 'review-1', 'rating': 5, 'body': ''},
      });
    }

    final translate = RegExp(
      r'^/api/v1/posts/([^/]+)/translate$',
    ).firstMatch(path);
    if (translate != null) {
      return json({
        'postId': translate.group(1),
        'targetLanguage': 'ar',
        'translatedText': translatedText,
      });
    }

    final profileDetail = RegExp(
      r'^/api/v1/profiles/([^/]+)$',
    ).firstMatch(path);
    if (profileDetail != null) return json(profile);

    final Object body = switch (path) {
      '/api/v1/jobs' => {'items': jobs, 'nextCursor': null},
      '/api/v1/posts' => {'items': posts, 'nextCursor': null},
      '/api/v1/messages/conversations' => {'data': conversations},
      '/api/v1/freelancers' => {'items': freelancers, 'nextCursor': null},
      '/api/v1/search' => search,
      '/api/v1/trending/skills' => {'items': trending},
      '/api/v1/me/blocked-users' => blockedUsers,
      '/api/v1/me/saved-profiles' => savedProfiles,
      '/api/v1/me/saved-posts' => {'items': savedPosts, 'nextCursor': null},
      '/api/auth/sign-in/email' => {'token': 'test-token'},
      '/api/v1/me' => me,
      _ when path.endsWith('/messages') => {'items': const []},
      _ => const <String, Object>{},
    };
    return json(body);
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

Map<String, dynamic> searchFixture({
  List<Map<String, dynamic>> professionals = const [],
  List<Map<String, dynamic>> companies = const [],
  List<Map<String, dynamic>> jobs = const [],
  List<Map<String, dynamic>> projects = const [],
  List<Map<String, dynamic>> posts = const [],
}) => {
  'category': 'all',
  'q': '',
  'professionals': professionals,
  'companies': companies,
  'jobs': jobs,
  'projects': projects,
  'posts': posts,
};

Map<String, dynamic> professionalFixture({
  String id = 'user-sara',
  String name = 'Sara Mohamed',
  String headline = 'Brand designer',
  List<String> skills = const ['Branding'],
}) => {
  'user': {'id': id, 'name': name},
  'profile': {'headline': headline, 'skills': skills},
};

Map<String, dynamic> companyFixture({
  String id = 'org-nile',
  String name = 'Nile Labs',
  String industry = 'Design',
  String location = 'Cairo',
}) => {
  'id': id,
  'name': name,
  'slug': name.toLowerCase().replaceAll(' ', '-'),
  'legalName': '$name LLC',
  'industry': industry,
  'about': 'We build things.',
  'website': 'https://example.com',
  'location': location,
  'logoKey': null,
  'logoUrl': null,
  'verificationStatus': 'verified',
};

Map<String, dynamic> profileDetailFixture({
  String id = 'user-sara',
  String name = 'Sara Mohamed',
  String headline = 'Brand designer',
  double rating = 4.5,
  int ratingCount = 2,
  bool isSaved = false,
  bool isFollowing = false,
}) => {
  'user': {'id': id, 'name': name},
  'profile': {
    'headline': headline,
    'location': 'Cairo',
    'bio': 'I design brands.',
    'availability': 'Available',
    'skills': ['Branding', 'UI'],
    'categories': ['Design'],
    'verificationStatus': 'verified',
  },
  'portfolio': const <Map<String, dynamic>>[],
  'pinnedPosts': const <Map<String, dynamic>>[],
  'counts': {'followers': 3, 'following': 2, 'posts': 5},
  'rating': rating,
  'ratingCount': ratingCount,
  'completedProjects': 1,
  'isFollowing': isFollowing,
  'isSaved': isSaved,
  'isMe': false,
};

Map<String, dynamic> blockedUserFixture({
  String id = 'user-blocked',
  String name = 'Blocked Person',
}) => {
  'id': id,
  'name': name,
  'image': null,
  'headline': 'Designer',
  'blockedAt': '2026-01-01T00:00:00.000Z',
};
