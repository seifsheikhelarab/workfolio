import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:workfolio/data/api_client.dart';

/// Installs a [MockClient] on the [ApiClient] singleton with canned JSON.
///
/// Unmatched endpoints answer `{}` with status 200 so local-only flows keep
/// working without a network. Call it from `setUp`; every install replaces the
/// previous client. Pass [requests] to record every outgoing request and
/// [handler] to override any request (for errors such as 429).
void installMockApi({
  List<Map<String, dynamic>> jobs = const [],
  List<Map<String, dynamic>> projects = const [],
  List<Map<String, dynamic>> myJobs = const [],
  List<Map<String, dynamic>> myProjects = const [],
  List<Map<String, dynamic>> jobApplications = const [],
  List<Map<String, dynamic>> projectApplications = const [],
  List<Map<String, dynamic>> savedJobs = const [],
  List<Map<String, dynamic>> savedProjects = const [],
  Map<String, dynamic> opportunityQuota = const {
    'limit': 5,
    'used': 0,
    'remainingWeeklyOffers': 5,
  },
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
  Future<http.Response>? Function(http.Request request)? handler,
}) {
  http.Response json(Object body, [int status = 200]) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json'},
  );

  Map<String, dynamic> bodyOf(http.Request request) {
    if (request.body.isEmpty) return const {};
    final decoded = jsonDecode(request.body);
    return decoded is Map<String, dynamic> ? decoded : const {};
  }

  Map<String, dynamic>? find(List<Map<String, dynamic>> items, String id) {
    for (final item in items) {
      if (item['id'] == id) return item;
    }
    return null;
  }

  final savedJobIds = <String>{
    for (final job in savedJobs)
      if (job['id'] is String) job['id'] as String,
  };
  final savedProjectIds = <String>{
    for (final project in savedProjects)
      if (project['id'] is String) project['id'] as String,
  };
  final interestedProjectIds = <String>{};

  ApiClient.instance.httpClient = MockClient((request) async {
    requests?.add(request);
    final override = await handler?.call(request);
    if (override != null) return override;
    final path = request.url.path;
    final method = request.method;

    final profileAction = RegExp(
      r'^/api/v1/profiles/([^/]+)/(save|block|report|reviews)$',
    ).firstMatch(path);
    if (profileAction != null) {
      return json(switch (profileAction.group(2)) {
        'save' => {'saved': true},
        'block' => {'blocked': method != 'DELETE'},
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

    // Opportunity publishing.
    if (method == 'POST' && path == '/api/v1/jobs') {
      final body = bodyOf(request);
      return json({
        ...body,
        'id': 'job-new',
        'status': 'open',
        'viewer': {'saved': false, 'applied': false, 'applicationStatus': null},
      }, 201);
    }
    if (method == 'POST' && path == '/api/v1/projects') {
      final body = bodyOf(request);
      return json({
        ...body,
        'id': 'project-new',
        'status': 'open',
        'ownerName': 'Example Company',
        'interested': false,
        'interestCount': 0,
        'viewer': {'saved': false, 'applied': false, 'applicationStatus': null},
      }, 201);
    }

    // Job actions.
    final jobAction = RegExp(
      r'^/api/v1/jobs/([^/]+)/(save|apply|applications(?:/([^/]+))?)$',
    ).firstMatch(path);
    if (jobAction != null) {
      final id = jobAction.group(1)!;
      final action = jobAction.group(2)!;
      if (action == 'save' && method == 'POST') {
        final saved = !savedJobIds.contains(id);
        if (saved) {
          savedJobIds.add(id);
        } else {
          savedJobIds.remove(id);
        }
        return json({'saved': saved});
      }
      if (action == 'apply' && method == 'POST') {
        return json({'id': 'application-1', 'status': 'pending'}, 201);
      }
      if (action == 'applications' && method == 'GET') {
        return json(jobApplications);
      }
      if (action.startsWith('applications/') && method == 'PATCH') {
        return json({
          'id': jobAction.group(3),
          'jobId': id,
          'userId': 'user-applicant',
          'status': bodyOf(request)['status'],
        });
      }
    }
    final jobWithdraw = RegExp(
      r'^/api/v1/jobs/([^/]+)/apply/withdraw$',
    ).firstMatch(path);
    if (jobWithdraw != null && method == 'POST') {
      return json({
        'id': 'application-1',
        'jobId': jobWithdraw.group(1),
        'status': 'withdrawn',
      });
    }

    // Project actions.
    final projectAction = RegExp(
      r'^/api/v1/projects/([^/]+)/(save|interest|apply|applications(?:/([^/]+))?)$',
    ).firstMatch(path);
    if (projectAction != null) {
      final id = projectAction.group(1)!;
      final action = projectAction.group(2)!;
      if (action == 'save' && method == 'POST') {
        final saved = !savedProjectIds.contains(id);
        if (saved) {
          savedProjectIds.add(id);
        } else {
          savedProjectIds.remove(id);
        }
        return json({'saved': saved});
      }
      if (action == 'interest' && method == 'POST') {
        final interested = !interestedProjectIds.contains(id);
        if (interested) {
          interestedProjectIds.add(id);
        } else {
          interestedProjectIds.remove(id);
        }
        return json({'interested': interested});
      }
      if (action == 'apply' && method == 'POST') {
        return json({
          'id': 'project-application-1',
          'projectId': id,
          'status': 'pending',
        }, 201);
      }
      if (action == 'applications' && method == 'GET') {
        return json(projectApplications);
      }
      if (action.startsWith('applications/') && method == 'PATCH') {
        return json({
          'id': projectAction.group(3),
          'projectId': id,
          'userId': 'user-applicant',
          'status': bodyOf(request)['status'],
        });
      }
    }
    final projectWithdraw = RegExp(
      r'^/api/v1/projects/([^/]+)/apply/withdraw$',
    ).firstMatch(path);
    if (projectWithdraw != null && method == 'POST') {
      return json({
        'id': 'project-application-1',
        'projectId': projectWithdraw.group(1),
        'status': 'withdrawn',
      });
    }

    // Individual listings.
    final jobDetail = RegExp(r'^/api/v1/jobs/([^/]+)$').firstMatch(path);
    if (jobDetail != null) {
      final id = jobDetail.group(1)!;
      final item = find(jobs, id) ?? find(myJobs, id);
      if (method == 'PATCH') {
        return json({if (item != null) ...item, ...bodyOf(request), 'id': id});
      }
      if (method == 'DELETE') return json({'ok': true});
      if (item != null) return json(item);
    }
    final projectDetail = RegExp(
      r'^/api/v1/projects/([^/]+)$',
    ).firstMatch(path);
    if (projectDetail != null) {
      final id = projectDetail.group(1)!;
      final item = find(projects, id) ?? find(myProjects, id);
      if (method == 'PATCH') {
        return json({if (item != null) ...item, ...bodyOf(request), 'id': id});
      }
      if (method == 'DELETE') return json({'ok': true});
      if (item != null) return json(item);
    }

    final Object body = switch (path) {
      '/api/v1/jobs' => {'items': jobs, 'nextCursor': null},
      '/api/v1/projects' => {'items': projects, 'nextCursor': null},
      '/api/v1/me/jobs' => myJobs,
      '/api/v1/me/projects' => myProjects,
      '/api/v1/me/saved-jobs' => savedJobs,
      '/api/v1/me/saved-projects' => savedProjects,
      '/api/v1/me/applications' => const <Object>[],
      '/api/v1/me/project-applications' => const <Object>[],
      '/api/v1/me/opportunity-quota' => opportunityQuota,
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
  String id = '',
  String companyName = 'Nile Labs',
  String location = 'Cairo',
  String employmentType = 'full_time',
  String salaryText = '15k EGP',
  String description = 'A design role',
  bool saved = false,
  bool applied = false,
  String? applicationStatus,
}) => {
  'id': id.isEmpty ? 'job-$title' : id,
  'title': title,
  'companyName': companyName,
  'location': location,
  'employmentType': employmentType,
  'salaryText': salaryText,
  'workMode': 'remote',
  'category': 'Graphic design',
  'skills': const ['Figma'],
  'compensationMinor': 1500000,
  'salaryPeriod': 'Monthly',
  'experience': 'Mid',
  'requirements': 'Portfolio',
  'description': description,
  'deadline': '2027-01-01T00:00:00.000Z',
  'status': 'open',
  'viewer': {
    'saved': saved,
    'applied': applied,
    'applicationStatus': applicationStatus,
  },
};

Map<String, dynamic> projectFixture({
  required String title,
  String id = '',
  String ownerName = 'Nile Labs',
  String specialty = 'Branding',
  String description = 'Design a brand identity',
  bool saved = false,
  bool applied = false,
  bool interested = false,
  int interestCount = 0,
  String? applicationStatus,
}) => {
  'id': id.isEmpty ? 'project-$title' : id,
  'ownerId': 'user-owner',
  'ownerName': ownerName,
  'title': title,
  'specialty': specialty,
  'category': specialty,
  'description': description,
  'budgetText': '10k EGP',
  'skills': const ['Branding'],
  'compensationMinor': 1000000,
  'deadline': '2027-01-01T00:00:00.000Z',
  'workMode': 'remote',
  'location': 'Cairo',
  'deliverables': 'Design files',
  'requirements': 'Portfolio',
  'experience': 'Mid',
  'status': 'open',
  'interested': interested,
  'interestCount': interestCount,
  'viewer': {
    'saved': saved,
    'applied': applied,
    'applicationStatus': applicationStatus,
  },
};

Map<String, dynamic> applicationFixture({
  required String id,
  String name = 'Sara Mohamed',
  String status = 'pending',
  String note = 'I would love to help',
}) => {
  'id': id,
  'jobId': 'job-1',
  'projectId': 'project-1',
  'userId': 'user-sara',
  'status': status,
  'note': note,
  'proposal': note,
  'createdAt': '2026-01-01T00:00:00.000Z',
  'updatedAt': '2026-01-01T00:00:00.000Z',
  'applicant': {
    'id': 'user-sara',
    'name': name,
    'email': 'sara@example.com',
    'headline': 'Brand designer',
  },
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
