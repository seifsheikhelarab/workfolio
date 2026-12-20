import 'dart:convert';
import 'dart:math' as math;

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
  List<Map<String, dynamic>> myJobApplications = const [],
  List<Map<String, dynamic>> myProjectApplications = const [],
  List<Map<String, dynamic>> savedJobs = const [],
  List<Map<String, dynamic>> savedProjects = const [],
  Map<String, dynamic> opportunityQuota = const {
    'limit': 5,
    'used': 0,
    'remainingWeeklyOffers': 5,
  },
  List<Map<String, dynamic>> posts = const [],
  List<Map<String, dynamic>> conversations = const [],
  List<Map<String, dynamic>> conversationMessages = const [],
  Map<String, List<Map<String, dynamic>>> threads = const {},
  int messagePageSize = 50,
  int? conversationPageSize,
  List<Map<String, dynamic>> notifications = const [],
  int notificationPageSize = 30,
  Map<String, List<Map<String, dynamic>>> postComments = const {},
  String commentAuthor = 'Example User',
  List<Map<String, dynamic>> devices = const [],
  List<Map<String, dynamic>> freelancers = const [],
  Map<String, dynamic> me = const {},
  Map<String, dynamic> search = const {},
  List<Map<String, dynamic>> trending = const [],
  Map<String, dynamic> profile = const {},
  List<Map<String, dynamic>> blockedUsers = const [],
  List<Map<String, dynamic>> savedProfiles = const [],
  List<Map<String, dynamic>> savedPosts = const [],
  List<Map<String, dynamic>> offers = const [],
  List<Map<String, dynamic>> workspaces = const [],
  List<Map<String, dynamic>> disputes = const [],
  Map<String, dynamic> paymentConfig = const {
    'provider': 'stripe',
    'currency': 'EGP',
    'commissionBps': 600,
    'checkoutEnabled': true,
    'payoutMethodTypes': ['bank', 'wallet'],
  },
  Map<String, dynamic> paymentSummary = const {
    'currency': 'EGP',
    'commissionBps': 600,
    'earnings': {
      'creditedMinor': 0,
      'reservedMinor': 0,
      'paidOutMinor': 0,
      'availableMinor': 0,
    },
    'spending': {'fundedMinor': 0, 'refundedMinor': 0, 'heldMinor': 0},
    'platformFeeMinor': 0,
  },
  List<Map<String, dynamic>> paymentTransactions = const [],
  int? transactionPageSize,
  List<Map<String, dynamic>> payoutMethods = const [],
  List<Map<String, dynamic>> payouts = const [],
  Map<String, dynamic> subscription = const {
    'status': 'none',
    'active': false,
    'plan': null,
    'startsAt': null,
    'expiresAt': null,
    'amountMinor': null,
  },
  Map<String, List<Map<String, dynamic>>> workspaceTransactions = const {},
  Map<String, dynamic> recruitment = const {
    'counts': {
      'applications': 0,
      'shortlisted': 0,
      'interviews': 0,
      'offers': 0,
      'hired': 0,
    },
    'items': <Map<String, dynamic>>[],
    'nextCursor': null,
  },
  List<Map<String, dynamic>> recommendations = const [],
  List<Map<String, dynamic>> teamRequests = const [],
  List<Map<String, dynamic>> teamContracts = const [],
  List<Map<String, dynamic>> myTeamContracts = const [],
  List<Map<String, dynamic>> adminVerifications = const [],
  List<Map<String, dynamic>> adminReports = const [],
  List<Map<String, dynamic>> adminFeedback = const [],
  List<Map<String, dynamic>> adminSafetyAlerts = const [],
  Map<String, List<Map<String, dynamic>>> safetyAlertMessages = const {},
  List<Map<String, dynamic>> adminDisputes = const [],
  List<Map<String, dynamic>> adminPayouts = const [],
  List<Map<String, dynamic>> adminConsultations = const [],
  bool subscriptionRequired = false,
  String checkoutUrl = 'https://checkout.example.test/session',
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

  List<Map<String, dynamic>> listOf(Map<String, dynamic> owner, String key) {
    final items = [
      for (final item in (owner[key] as List<dynamic>? ?? const []))
        Map<String, dynamic>.from(item as Map),
    ];
    owner[key] = items;
    return items;
  }

  http.Response notFound(String message) => json({
    'error': {'code': 'not_found', 'message': message},
  }, 404);

  final savedJobIds = <String>{
    for (final job in savedJobs)
      if (job['id'] is String) job['id'] as String,
  };
  final savedProjectIds = <String>{
    for (final project in savedProjects)
      if (project['id'] is String) project['id'] as String,
  };
  final interestedProjectIds = <String>{};
  final offerItems = [
    for (final offer in offers) Map<String, dynamic>.from(offer),
  ];
  final workspaceItems = [
    for (final workspace in workspaces) Map<String, dynamic>.from(workspace),
  ];
  final disputeItems = [
    for (final dispute in disputes) Map<String, dynamic>.from(dispute),
  ];
  final payoutMethodItems = [
    for (final method in payoutMethods) Map<String, dynamic>.from(method),
  ];
  final payoutItems = [
    for (final payout in payouts) Map<String, dynamic>.from(payout),
  ];
  final pipelineCounts = <String, int>{
    for (final stage in const [
      'applications',
      'shortlisted',
      'interviews',
      'offers',
      'hired',
    ])
      stage: ((recruitment['counts'] as Map?)?[stage] as num?)?.toInt() ?? 0,
  };
  final pipelineItems = [
    for (final item in (recruitment['items'] as List<dynamic>? ?? const []))
      Map<String, dynamic>.from(item as Map),
  ];
  final teamRequestItems = [
    for (final item in teamRequests) Map<String, dynamic>.from(item),
  ];
  final teamContractItems = [
    for (final item in teamContracts) Map<String, dynamic>.from(item),
  ];
  final myTeamContractItems = [
    for (final item in myTeamContracts) Map<String, dynamic>.from(item),
  ];
  final adminVerificationItems = [
    for (final item in adminVerifications) Map<String, dynamic>.from(item),
  ];
  final adminReportItems = [
    for (final item in adminReports) Map<String, dynamic>.from(item),
  ];
  final adminFeedbackItems = [
    for (final item in adminFeedback) Map<String, dynamic>.from(item),
  ];
  final adminSafetyAlertItems = [
    for (final item in adminSafetyAlerts) Map<String, dynamic>.from(item),
  ];
  final adminDisputeItems = [
    for (final item in adminDisputes) Map<String, dynamic>.from(item),
  ];
  final adminPayoutItems = [
    for (final item in adminPayouts) Map<String, dynamic>.from(item),
  ];
  final adminConsultationItems = [
    for (final item in adminConsultations) Map<String, dynamic>.from(item),
  ];
  final conversationItems = [
    for (final item in conversations) Map<String, dynamic>.from(item),
  ];
  final threadItems = <String, List<Map<String, dynamic>>>{
    for (final entry in threads.entries)
      entry.key: [
        for (final item in entry.value) Map<String, dynamic>.from(item),
      ],
  };
  final notificationItems = [
    for (final item in notifications) Map<String, dynamic>.from(item),
  ];
  final commentItems = <String, List<Map<String, dynamic>>>{
    for (final entry in postComments.entries)
      entry.key: [
        for (final item in entry.value) Map<String, dynamic>.from(item),
      ],
  };
  final deviceItems = [
    for (final item in devices) Map<String, dynamic>.from(item),
  ];
  var sequence = 0;

  ApiClient.instance.httpClient = MockClient((request) async {
    requests?.add(request);
    final override = await handler?.call(request);
    if (override != null) return override;
    final path = request.url.path;
    final method = request.method;

    // Presigned object uploads go straight to the storage host.
    if (request.url.host == 'uploads.example.test') {
      return http.Response('', method == 'PUT' ? 200 : 404);
    }
    if (method == 'POST' && path == '/api/v1/uploads/presign') {
      final body = bodyOf(request);
      final area = body['area'] as String? ?? 'deliverable';
      final key = '$area/file-${++sequence}';
      return json({
        'uploadUrl': 'https://uploads.example.test/$key',
        'key': key,
      });
    }

    // Messaging.
    if (path == '/api/v1/messages/conversations') {
      if (method == 'POST') {
        final userId = bodyOf(request)['userId'] as String? ?? '';
        for (final item in conversationItems) {
          final other = item['otherUser'] as Map?;
          if (other?['id'] == userId) return json(item);
        }
        var name = 'Workfolio user';
        for (final item
            in (search['professionals'] as List<dynamic>? ?? const [])) {
          final person = (item as Map)['user'] as Map?;
          if (person == null) continue;
          if (person['id'] == userId && person['name'] is String) {
            name = person['name'] as String;
          }
        }
        final created = conversationFixture(
          id: 'conversation-${++sequence}',
          name: name,
          otherUserId: userId,
        );
        conversationItems.insert(0, created);
        return json(created);
      }
      if (method == 'GET') {
        if (conversationPageSize == null) {
          return json({'data': conversationItems});
        }
        final offset =
            int.tryParse(request.url.queryParameters['cursor'] ?? '') ?? 0;
        final start = math.min(offset, conversationItems.length);
        final end = math.min(
          start + conversationPageSize,
          conversationItems.length,
        );
        return json({
          'data': conversationItems.sublist(start, end),
          'nextCursor': end < conversationItems.length ? '$end' : null,
        });
      }
    }
    final threadRoute = RegExp(
      r'^/api/v1/messages/conversations/([^/]+)/messages$',
    ).firstMatch(path);
    if (threadRoute != null) {
      final id = threadRoute.group(1)!;
      final thread = threadItems.putIfAbsent(
        id,
        () => [
          for (final item in conversationMessages)
            Map<String, dynamic>.from(item),
        ],
      );
      if (method == 'GET') {
        final cursor = request.url.queryParameters['cursor'];
        final requestedEnd = cursor == null
            ? thread.length
            : int.tryParse(cursor.replaceFirst('messages-', '')) ??
                  thread.length;
        final end = math.min(math.max(requestedEnd, 0), thread.length);
        final start = math.max(0, end - messagePageSize);
        return json({
          'items': thread.sublist(start, end),
          'nextCursor': start > 0 ? 'messages-$start' : null,
        });
      }
      if (method == 'POST') {
        final body = bodyOf(request);
        final row = messageFixture(
          id: 'message-${++sequence}',
          conversationId: id,
          body: body['body'] as String? ?? '',
          mine: true,
          kind: body['kind'] as String? ?? 'text',
          offerId: body['offerId'] as String?,
        );
        thread.add(row);
        return json(row, 201);
      }
    }
    final conversationRead = RegExp(
      r'^/api/v1/messages/conversations/([^/]+)/read$',
    ).firstMatch(path);
    if (conversationRead != null && method == 'POST') {
      return json({'ok': true});
    }
    final conversationReport = RegExp(
      r'^/api/v1/messages/conversations/([^/]+)/report$',
    ).firstMatch(path);
    if (conversationReport != null && method == 'POST') {
      return json({
        'id': 'report-1',
        'alertId': 'alert-1',
        'status': 'open',
      }, 201);
    }

    // Notifications.
    if (path == '/api/v1/notifications' && method == 'GET') {
      final offset =
          int.tryParse(request.url.queryParameters['cursor'] ?? '') ?? 0;
      final limit =
          int.tryParse(request.url.queryParameters['limit'] ?? '') ??
          notificationPageSize;
      final start = math.min(offset, notificationItems.length);
      final end = math.min(start + limit, notificationItems.length);
      return json({
        'items': notificationItems.sublist(start, end),
        'nextCursor': end < notificationItems.length ? '$end' : null,
        'unread': notificationItems
            .where((item) => item['readAt'] == null)
            .length,
      });
    }
    final notificationRead = RegExp(
      r'^/api/v1/notifications/([^/]+)/read$',
    ).firstMatch(path);
    if (notificationRead != null && method == 'POST') {
      final item = find(notificationItems, notificationRead.group(1)!);
      if (item == null) return notFound('Notification not found');
      item['readAt'] ??= '2026-12-20T00:00:00.000Z';
      return json({
        'ok': true,
        'unread': notificationItems
            .where((entry) => entry['readAt'] == null)
            .length,
      });
    }
    if (path == '/api/v1/notifications/read-all' && method == 'POST') {
      for (final item in notificationItems) {
        item['readAt'] ??= '2026-12-20T00:00:00.000Z';
      }
      return json({'ok': true});
    }

    // Push devices.
    if (path == '/api/v1/me/devices') {
      if (method == 'GET') return json(deviceItems);
      if (method == 'POST') {
        final body = bodyOf(request);
        final token = body['token'] as String? ?? '';
        final row = deviceFixture(
          token: token,
          platform: body['platform'] as String? ?? 'android',
        );
        final index = deviceItems.indexWhere((item) => item['token'] == token);
        if (index >= 0) {
          deviceItems[index] = row;
        } else {
          deviceItems.insert(0, row);
        }
        return json(row, 201);
      }
    }
    final deviceDelete = RegExp(r'^/api/v1/me/devices/(.+)$').firstMatch(path);
    if (deviceDelete != null && method == 'DELETE') {
      var token = deviceDelete.group(1)!;
      if (token.contains('%')) token = Uri.decodeComponent(token);
      final index = deviceItems.indexWhere((item) => item['token'] == token);
      if (index < 0) return notFound('Device not found');
      deviceItems.removeAt(index);
      return json({'ok': true});
    }

    // Post comments.
    final commentsRoute = RegExp(
      r'^/api/v1/posts/([^/]+)/comments$',
    ).firstMatch(path);
    if (commentsRoute != null) {
      final postId = commentsRoute.group(1)!;
      final items = commentItems.putIfAbsent(postId, () => []);
      if (method == 'GET') return json({'items': items});
      if (method == 'POST') {
        final body = bodyOf(request);
        final row = <String, dynamic>{
          'id': 'comment-${++sequence}',
          'postId': postId,
          'author': {'id': 'user-me', 'name': commentAuthor},
          'body': body['body'] as String? ?? '',
          'parentCommentId': body['parentCommentId'],
          'reactions': <String, int>{},
          'myReaction': null,
          'createdAt': '2026-12-20T00:00:00.000Z',
        };
        items.add(row);
        return json(row, 201);
      }
    }
    final commentReaction = RegExp(
      r'^/api/v1/comments/([^/]+)/reaction$',
    ).firstMatch(path);
    if (commentReaction != null && method == 'POST') {
      final id = commentReaction.group(1)!;
      for (final items in commentItems.values) {
        for (final item in items) {
          if (item['id'] != id) continue;
          final type = bodyOf(request)['type'] as String? ?? 'like';
          final reactions = Map<String, int>.from(
            item['reactions'] as Map? ?? const {},
          );
          if (type.isEmpty) {
            final previous = item['myReaction'] as String?;
            if (previous != null) {
              final left = (reactions[previous] ?? 1) - 1;
              if (left <= 0) {
                reactions.remove(previous);
              } else {
                reactions[previous] = left;
              }
            }
            item['myReaction'] = null;
          } else {
            reactions[type] = (reactions[type] ?? 0) + 1;
            item['myReaction'] = type;
          }
          item['reactions'] = reactions;
          return json(item);
        }
      }
      return notFound('Comment not found');
    }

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
    final sponsorJob = RegExp(
      r'^/api/v1/jobs/([^/]+)/sponsor$',
    ).firstMatch(path);
    if (sponsorJob != null && method == 'POST') {
      final id = sponsorJob.group(1)!;
      final job = find(myJobs, id) ?? find(jobs, id);
      if (job == null) return notFound('Job not found');
      job['sponsored'] = true;
      job['sponsoredAt'] = '2026-12-20T00:00:00.000Z';
      job['sponsoredUntil'] = '2027-01-19T00:00:00.000Z';
      return json(
        checkoutFixture(amountMinor: 500000, checkoutUrl: checkoutUrl),
        201,
      );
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

    // Offers.
    final offerAction = RegExp(
      r'^/api/v1/offers/([^/]+)/(send|accept|decline|withdraw)$',
    ).firstMatch(path);
    if (offerAction != null && method == 'POST') {
      final offer = find(offerItems, offerAction.group(1)!);
      if (offer == null) return notFound('Offer not found');
      final action = offerAction.group(2);
      if (action == 'send') {
        offer['status'] = 'sent';
        offer['sentAt'] = '2026-12-20T00:00:00.000Z';
      } else if (action == 'accept') {
        offer['status'] = 'accepted';
        offer['respondedAt'] = '2026-12-20T00:00:00.000Z';
        if (workspaceItems.isEmpty) {
          workspaceItems.add(
            workspaceFixture(
              id: 'workspace-from-offer',
              title: offer['title'] as String? ?? 'Workspace',
              clientId: offer['senderId'] as String? ?? 'user-me',
              freelancerId: offer['recipientId'] as String? ?? 'user-sara',
            ),
          );
        }
        return json({'offer': offer, 'workspace': workspaceItems.first});
      } else if (action == 'decline') {
        offer['status'] = 'declined';
        offer['respondedAt'] = '2026-12-20T00:00:00.000Z';
      } else {
        offer['status'] = 'withdrawn';
        offer['respondedAt'] = '2026-12-20T00:00:00.000Z';
      }
      return json(offer);
    }
    if (method == 'POST' && path == '/api/v1/offers') {
      final body = bodyOf(request);
      final row = offerFixture(
        id: 'offer-new-${++sequence}',
        title: body['title'] as String? ?? 'Official offer',
        recipientId: body['recipientId'] as String? ?? 'user-sara',
        status: 'draft',
        amountMinor: (body['amountMinor'] as num?)?.toInt() ?? 0,
        deadline: body['deadline'] as String? ?? '2027-01-01T00:00:00.000Z',
        description: body['description'] as String? ?? '',
        deliverables: body['deliverables'] as String? ?? '',
        terms: body['terms'] as String? ?? '',
      );
      offerItems.insert(0, row);
      return json(row, 201);
    }
    if (method == 'GET' && path == '/api/v1/offers') {
      return json({'items': offerItems, 'nextCursor': null});
    }
    final offerDetail = RegExp(r'^/api/v1/offers/([^/]+)$').firstMatch(path);
    if (offerDetail != null) {
      final offer = find(offerItems, offerDetail.group(1)!);
      if (offer == null) return notFound('Offer not found');
      if (method == 'PATCH') offer.addAll(bodyOf(request));
      return json(offer);
    }

    // Workspaces.
    final deliverableAction = RegExp(
      r'^/api/v1/workspaces/([^/]+)/deliverables/([^/]+)/(approve|request-revision|download)$',
    ).firstMatch(path);
    if (deliverableAction != null) {
      final workspace = find(workspaceItems, deliverableAction.group(1)!);
      if (workspace == null) return notFound('Workspace not found');
      final deliverable = find(
        listOf(workspace, 'deliverables'),
        deliverableAction.group(2)!,
      );
      if (deliverable == null) return notFound('Deliverable not found');
      final action = deliverableAction.group(3);
      if (action == 'download') {
        final key = request.url.queryParameters['key'] ?? '';
        return json({
          'url': 'https://files.example.test/$key',
          'expiresIn': 3600,
        });
      }
      if (action == 'approve') {
        deliverable['status'] = 'approved';
        deliverable['reviewedAt'] = '2026-12-20T00:00:00.000Z';
        workspace['workStatus'] = 'completed';
      } else {
        deliverable['status'] = 'revision_requested';
        deliverable['reviewNote'] = bodyOf(request)['reviewNote'] ?? '';
        deliverable['reviewedAt'] = '2026-12-20T00:00:00.000Z';
        workspace['workStatus'] = 'revision_requested';
      }
      return json(deliverable);
    }
    final submitDeliverable = RegExp(
      r'^/api/v1/workspaces/([^/]+)/deliverables$',
    ).firstMatch(path);
    if (submitDeliverable != null && method == 'POST') {
      final workspace = find(workspaceItems, submitDeliverable.group(1)!);
      if (workspace == null) return notFound('Workspace not found');
      final body = bodyOf(request);
      final row = <String, dynamic>{
        'id': 'deliverable-new-${++sequence}',
        'workspaceId': workspace['id'],
        'submittedById': 'user-me',
        'note': body['note'] as String? ?? '',
        'fileKeys': body['fileKeys'] as List<dynamic>? ?? const [],
        'status': 'submitted',
        'reviewNote': null,
        'createdAt': '2026-12-20T00:00:00.000Z',
        'reviewedAt': null,
      };
      listOf(workspace, 'deliverables').insert(0, row);
      workspace['workStatus'] = 'submitted';
      return json(row, 201);
    }
    final extensionAction = RegExp(
      r'^/api/v1/workspaces/([^/]+)/deadline-extensions/([^/]+)$',
    ).firstMatch(path);
    if (extensionAction != null && method == 'PATCH') {
      final workspace = find(workspaceItems, extensionAction.group(1)!);
      if (workspace == null) return notFound('Workspace not found');
      final extension = find(
        listOf(workspace, 'extensions'),
        extensionAction.group(2)!,
      );
      if (extension == null) return notFound('Extension not found');
      extension['status'] = bodyOf(request)['status'] ?? 'approved';
      extension['respondedAt'] = '2026-12-20T00:00:00.000Z';
      if (extension['status'] == 'approved') {
        workspace['deadline'] = extension['proposedDeadline'];
      }
      return json(extension);
    }
    final extensionRequest = RegExp(
      r'^/api/v1/workspaces/([^/]+)/deadline-extensions$',
    ).firstMatch(path);
    if (extensionRequest != null && method == 'POST') {
      final workspace = find(workspaceItems, extensionRequest.group(1)!);
      if (workspace == null) return notFound('Workspace not found');
      final body = bodyOf(request);
      final row = <String, dynamic>{
        'id': 'extension-new-${++sequence}',
        'workspaceId': workspace['id'],
        'requestedById': 'user-me',
        'proposedDeadline':
            body['proposedDeadline'] ?? '2027-02-01T00:00:00.000Z',
        'reason': body['reason'] as String? ?? '',
        'status': 'pending',
        'respondedById': null,
        'createdAt': '2026-12-20T00:00:00.000Z',
        'respondedAt': null,
      };
      listOf(workspace, 'extensions').insert(0, row);
      return json(row, 201);
    }
    if (path == '/api/v1/workspaces' && method == 'GET') {
      return json({'items': workspaceItems});
    }
    final workspaceDetail = RegExp(
      r'^/api/v1/workspaces/([^/]+)$',
    ).firstMatch(path);
    if (workspaceDetail != null && method == 'GET') {
      final workspace = find(workspaceItems, workspaceDetail.group(1)!);
      if (workspace == null) return notFound('Workspace not found');
      workspace['deliverables'] = listOf(workspace, 'deliverables');
      workspace['extensions'] = listOf(workspace, 'extensions');
      return json(workspace);
    }

    // Disputes.
    final openDispute = RegExp(
      r'^/api/v1/workspaces/([^/]+)/disputes$',
    ).firstMatch(path);
    if (openDispute != null && method == 'POST') {
      final workspace = find(workspaceItems, openDispute.group(1)!);
      if (workspace == null) return notFound('Workspace not found');
      final body = bodyOf(request);
      final row = disputeFixture(
        id: 'dispute-new-${++sequence}',
        workspaceId: workspace['id'] as String,
        workspaceTitle: workspace['title'] as String? ?? '',
        reason: body['reason'] as String? ?? '',
        description: body['description'] as String? ?? '',
      );
      disputeItems.insert(0, row);
      workspace['workStatus'] = 'disputed';
      return json(row, 201);
    }
    if (path == '/api/v1/disputes' && method == 'GET') {
      return json({'items': disputeItems});
    }
    final evidenceAction = RegExp(
      r'^/api/v1/disputes/([^/]+)/evidence$',
    ).firstMatch(path);
    if (evidenceAction != null && method == 'POST') {
      final dispute = find(disputeItems, evidenceAction.group(1)!);
      if (dispute == null) return notFound('Dispute not found');
      final body = bodyOf(request);
      final fileKey = body['fileKey'] as String? ?? '';
      final row = <String, dynamic>{
        'id': 'evidence-new-${++sequence}',
        'disputeId': dispute['id'],
        'submittedById': 'user-me',
        'submittedByName': 'Me',
        'note': body['note'] as String? ?? '',
        'fileKey': fileKey,
        'downloadUrl': 'https://files.example.test/$fileKey',
        'createdAt': '2026-12-20T00:00:00.000Z',
      };
      listOf(dispute, 'evidence').add(row);
      return json(row, 201);
    }
    final disputeDetail = RegExp(
      r'^/api/v1/disputes/([^/]+)$',
    ).firstMatch(path);
    if (disputeDetail != null && method == 'GET') {
      final dispute = find(disputeItems, disputeDetail.group(1)!);
      if (dispute == null) return notFound('Dispute not found');
      dispute['evidence'] = listOf(dispute, 'evidence');
      return json(dispute);
    }

    // Payments, payouts and subscriptions.
    if (method == 'GET' && path == '/api/v1/payments/config') {
      return json(paymentConfig);
    }
    if (method == 'POST' && path == '/api/v1/payments/checkout') {
      final workspace = find(
        workspaceItems,
        bodyOf(request)['workspaceId'] as String? ?? '',
      );
      return json(
        checkoutFixture(
          amountMinor: (workspace?['amountMinor'] as num?)?.toInt() ?? 1000000,
          checkoutUrl: checkoutUrl,
        ),
        201,
      );
    }
    if (method == 'GET' && path == '/api/v1/payments/summary') {
      return json(paymentSummary);
    }
    if (method == 'GET' && path == '/api/v1/payments/transactions') {
      if (transactionPageSize == null) {
        return json({'items': paymentTransactions, 'nextCursor': null});
      }
      final offset =
          int.tryParse(request.url.queryParameters['cursor'] ?? '') ?? 0;
      final start = math.min(offset, paymentTransactions.length);
      final end = math.min(
        start + transactionPageSize,
        paymentTransactions.length,
      );
      return json({
        'items': paymentTransactions.sublist(start, end),
        'nextCursor': end < paymentTransactions.length ? '$end' : null,
      });
    }
    if (path == '/api/v1/payments/payout-methods') {
      if (method == 'GET') return json({'items': payoutMethodItems});
      if (method == 'POST') {
        final body = bodyOf(request);
        final account = body['accountNumber'] as String? ?? '';
        final row = payoutMethodFixture(
          id: 'method-created-${++sequence}',
          type: body['type'] as String? ?? 'bank',
          label: body['label'] as String? ?? '',
          bankName: body['bankName'] as String? ?? '',
          accountName: body['accountName'] as String? ?? '',
          accountLast4: account.length < 4
              ? account
              : account.substring(account.length - 4),
          walletProvider: body['walletProvider'] as String? ?? '',
          isDefault: body['isDefault'] as bool? ?? payoutMethodItems.isEmpty,
        );
        payoutMethodItems.insert(0, row);
        return json(row, 201);
      }
    }
    final payoutMethodDelete = RegExp(
      r'^/api/v1/payments/payout-methods/([^/]+)$',
    ).firstMatch(path);
    if (payoutMethodDelete != null && method == 'DELETE') {
      final id = payoutMethodDelete.group(1)!;
      final index = payoutMethodItems.indexWhere((item) => item['id'] == id);
      if (index < 0) return notFound('Payout method not found');
      payoutMethodItems.removeAt(index);
      return json({'id': id, 'deleted': true});
    }
    if (path == '/api/v1/payments/payouts') {
      if (method == 'GET') return json({'items': payoutItems});
      if (method == 'POST') {
        final body = bodyOf(request);
        final row = payoutFixture(
          id: 'payout-created-${++sequence}',
          methodId: body['methodId'] as String? ?? '',
          amountMinor: (body['amountMinor'] as num?)?.toInt() ?? 0,
          note: body['note'] as String? ?? '',
        );
        payoutItems.insert(0, row);
        return json(row, 201);
      }
    }
    final workspacePayments = RegExp(
      r'^/api/v1/workspaces/([^/]+)/payments$',
    ).firstMatch(path);
    if (workspacePayments != null && method == 'GET') {
      final id = workspacePayments.group(1)!;
      final workspace = find(workspaceItems, id);
      if (workspace == null) return notFound('Workspace not found');
      return json({
        'paymentStatus': workspace['paymentStatus'] ?? 'unfunded',
        'items': workspaceTransactions[id] ?? const [],
      });
    }
    final organizationSubscription = RegExp(
      r'^/api/v1/organizations/([^/]+)/subscription$',
    ).firstMatch(path);
    if (organizationSubscription != null && method == 'GET') {
      return json(subscription);
    }
    final organizationSubscriptionCheckout = RegExp(
      r'^/api/v1/organizations/([^/]+)/subscription/checkout$',
    ).firstMatch(path);
    if (organizationSubscriptionCheckout != null && method == 'POST') {
      return json(
        checkoutFixture(
          amountMinor:
              (subscription['amountMinor'] as num?)?.toInt() ?? 2500000,
          checkoutUrl: checkoutUrl,
        ),
        201,
      );
    }

    // Business Suite recruitment and team contracts.
    http.Response? suiteRequired() {
      if (!subscriptionRequired) return null;
      return json({
        'error': {
          'code': 'subscription_required',
          'message': 'An active Business Suite Pro subscription is required.',
        },
      }, 403);
    }

    final recruitmentRoute = RegExp(
      r'^/api/v1/organizations/([^/]+)/recruitment(?:/([^/]+))?$',
    ).firstMatch(path);
    if (recruitmentRoute != null) {
      final blocked = suiteRequired();
      if (blocked != null) return blocked;
      final applicationId = recruitmentRoute.group(2);
      if (applicationId == null && method == 'GET') {
        final stage = request.url.queryParameters['stage'];
        return json({
          'counts': pipelineCounts,
          'items': [
            for (final item in pipelineItems)
              if (stage == null || item['stage'] == stage) item,
          ],
          'nextCursor': null,
        });
      }
      if (applicationId != null && method == 'PATCH') {
        final item = find(pipelineItems, applicationId);
        if (item == null) return notFound('Application not found');
        final stage =
            bodyOf(request)['stage'] as String? ??
            item['stage'] as String? ??
            'applications';
        final previous = item['stage'] as String? ?? 'applications';
        if (previous != stage) {
          final left = (pipelineCounts[previous] ?? 1) - 1;
          pipelineCounts[previous] = left < 0 ? 0 : left;
          pipelineCounts[stage] = (pipelineCounts[stage] ?? 0) + 1;
        }
        item['stage'] = stage;
        item['pipelineUpdatedAt'] = '2026-12-20T00:00:00.000Z';
        return json({
          'id': applicationId,
          'stage': stage,
          'pipelineUpdatedAt': item['pipelineUpdatedAt'],
        });
      }
    }

    final recommendationRoute = RegExp(
      r'^/api/v1/organizations/([^/]+)/recommendations$',
    ).firstMatch(path);
    if (recommendationRoute != null && method == 'GET') {
      final blocked = suiteRequired();
      if (blocked != null) return blocked;
      return json({'items': recommendations});
    }

    final teamRequestAction = RegExp(
      r'^/api/v1/organizations/([^/]+)/team-requests(?:/([^/]+)(?:/(recommendations|briefs))?)?$',
    ).firstMatch(path);
    if (teamRequestAction != null) {
      final blocked = suiteRequired();
      if (blocked != null) return blocked;
      final requestId = teamRequestAction.group(2);
      final action = teamRequestAction.group(3);
      if (requestId == null && method == 'GET') {
        return json({'items': teamRequestItems, 'nextCursor': null});
      }
      if (requestId == null && method == 'POST') {
        final body = bodyOf(request);
        final row = teamRequestFixture(
          id: 'team-request-${++sequence}',
          title: body['title'] as String? ?? 'Team request',
          description: body['description'] as String? ?? '',
          roles: (body['roles'] as List<dynamic>? ?? const []).cast<String>(),
          briefKeys: (body['briefKeys'] as List<dynamic>? ?? const [])
              .cast<String>(),
        );
        teamRequestItems.insert(0, row);
        return json(row, 201);
      }
      if (requestId != null && action == 'recommendations' && method == 'GET') {
        return json({'items': recommendations});
      }
      if (requestId != null && action == 'briefs' && method == 'GET') {
        final key = request.url.queryParameters['key'] ?? '';
        return json({
          'url': 'https://files.example.test/$key',
          'expiresIn': 3600,
        });
      }
    }

    final teamContractAction = RegExp(
      r'^/api/v1/organizations/([^/]+)/team-contracts(?:/([^/]+)/(send|cancel))?$',
    ).firstMatch(path);
    if (teamContractAction != null) {
      final blocked = suiteRequired();
      if (blocked != null) return blocked;
      final contractId = teamContractAction.group(2);
      final action = teamContractAction.group(3);
      if (contractId == null && method == 'GET') {
        return json(teamContractItems);
      }
      if (contractId == null && method == 'POST') {
        final body = bodyOf(request);
        final participants = [
          for (final item
              in (body['participants'] as List<dynamic>? ?? const []))
            teamParticipantFixture(
              userId: (item as Map)['userId'] as String? ?? '',
              name: item['name'] as String? ?? 'Freelancer',
              roleTitle: item['roleTitle'] as String? ?? '',
              amountMinor: (item['amountMinor'] as num?)?.toInt() ?? 0,
            ),
        ];
        final row = teamContractFixture(
          id: 'team-contract-${++sequence}',
          title: body['title'] as String? ?? 'Team contract',
          scope: body['scope'] as String? ?? '',
          terms: body['terms'] as String? ?? '',
          deadline: body['deadline'] as String? ?? '2027-01-01T00:00:00.000Z',
          amountMinor: participants.fold<int>(
            0,
            (sum, item) => sum + (item['amountMinor'] as int),
          ),
          participants: participants,
        );
        teamContractItems.insert(0, row);
        return json(row, 201);
      }
      final contract = find(teamContractItems, contractId!);
      if (contract == null) return notFound('Contract not found');
      if (action == 'send') {
        contract['status'] = 'sent';
        contract['sentAt'] = '2026-12-20T00:00:00.000Z';
      } else {
        contract['status'] = 'cancelled';
      }
      return json(contract);
    }

    if (path == '/api/v1/me/team-contracts' && method == 'GET') {
      return json({'items': myTeamContractItems});
    }
    final respondContract = RegExp(
      r'^/api/v1/team-contracts/([^/]+)/respond$',
    ).firstMatch(path);
    if (respondContract != null && method == 'POST') {
      final id = respondContract.group(1)!;
      Map<String, dynamic>? row;
      for (final item in myTeamContractItems) {
        if ((item['contract'] as Map?)?['id'] == id) row = item;
      }
      if (row == null) return notFound('Contract not found');
      final accept = bodyOf(request)['accept'] == true;
      final participant = row['participant'] as Map<String, dynamic>;
      participant['status'] = accept ? 'accepted' : 'declined';
      participant['respondedAt'] = '2026-12-20T00:00:00.000Z';
      final contract = row['contract'] as Map<String, dynamic>;
      contract['status'] = accept ? 'accepted' : 'declined';
      return json({
        'contractId': id,
        'contractStatus': contract['status'],
        'participantStatus': participant['status'],
      });
    }

    // Admin moderation queues.
    if (path.startsWith('/api/v1/admin/')) {
      final status = request.url.queryParameters['status'];
      List<Map<String, dynamic>> withStatus(List<Map<String, dynamic>> items) =>
          status == null
          ? items
          : [
              for (final item in items)
                if (item['status'] == status) item,
            ];

      if (path == '/api/v1/admin/verification' && method == 'GET') {
        return json(withStatus(adminVerificationItems));
      }
      final verificationAction = RegExp(
        r'^/api/v1/admin/verification/([^/]+)$',
      ).firstMatch(path);
      if (verificationAction != null && method == 'PATCH') {
        final item = find(adminVerificationItems, verificationAction.group(1)!);
        if (item == null) return notFound('Request not found');
        final body = bodyOf(request);
        item['status'] = body['status'];
        item['reviewNote'] = body['note'];
        item['reviewedAt'] = '2026-12-20T00:00:00.000Z';
        return json(item);
      }

      if (path == '/api/v1/admin/reports' && method == 'GET') {
        return json(withStatus(adminReportItems));
      }
      final reportAction = RegExp(
        r'^/api/v1/admin/reports/([^/]+)$',
      ).firstMatch(path);
      if (reportAction != null && method == 'PATCH') {
        final item = find(adminReportItems, reportAction.group(1)!);
        if (item == null) return notFound('Report not found');
        final body = bodyOf(request);
        item['status'] = body['status'];
        item['action'] = body['action'];
        item['note'] = body['note'];
        item['reviewedAt'] = '2026-12-20T00:00:00.000Z';
        return json({
          'id': item['id'],
          'status': item['status'],
          'action': item['action'],
        });
      }

      if (path == '/api/v1/admin/feedback' && method == 'GET') {
        return json(withStatus(adminFeedbackItems));
      }
      final feedbackAction = RegExp(
        r'^/api/v1/admin/feedback/([^/]+)$',
      ).firstMatch(path);
      if (feedbackAction != null && method == 'PATCH') {
        final item = find(adminFeedbackItems, feedbackAction.group(1)!);
        if (item == null) return notFound('Feedback not found');
        final body = bodyOf(request);
        item['status'] = body['status'];
        item['reviewNote'] = body['note'];
        item['reviewedAt'] = '2026-12-20T00:00:00.000Z';
        return json(item);
      }

      final userModeration = RegExp(
        r'^/api/v1/admin/users/([^/]+)/moderation$',
      ).firstMatch(path);
      if (userModeration != null && method == 'PATCH') {
        final body = bodyOf(request);
        final banned = body['action'] == 'ban';
        return json({
          'id': userModeration.group(1),
          'banned': banned,
          'banReason': banned ? body['reason'] : null,
          'banExpires': banned && body['expiresInDays'] != null
              ? '2027-01-19T00:00:00.000Z'
              : null,
        });
      }

      if (path == '/api/v1/admin/safety-alerts' && method == 'GET') {
        return json(withStatus(adminSafetyAlertItems));
      }
      final alertMessages = RegExp(
        r'^/api/v1/admin/safety-alerts/([^/]+)/messages$',
      ).firstMatch(path);
      if (alertMessages != null && method == 'GET') {
        return json({
          'items': safetyAlertMessages[alertMessages.group(1)!] ?? const [],
        });
      }
      final alertAction = RegExp(
        r'^/api/v1/admin/safety-alerts/([^/]+)$',
      ).firstMatch(path);
      if (alertAction != null && method == 'PATCH') {
        final item = find(adminSafetyAlertItems, alertAction.group(1)!);
        if (item == null) return notFound('Safety alert not found');
        item['status'] = bodyOf(request)['status'];
        item['reviewedAt'] = '2026-12-20T00:00:00.000Z';
        return json({'id': item['id'], 'status': item['status']});
      }

      if (path == '/api/v1/admin/disputes' && method == 'GET') {
        return json(withStatus(adminDisputeItems));
      }
      final adminDisputeDetail = RegExp(
        r'^/api/v1/admin/disputes/([^/]+)$',
      ).firstMatch(path);
      if (adminDisputeDetail != null) {
        final item = find(adminDisputeItems, adminDisputeDetail.group(1)!);
        if (item == null) return notFound('Dispute not found');
        if (method == 'GET') {
          return json({
            ...item,
            'viewerRole': 'admin',
            'evidence': listOf(item, 'evidence'),
          });
        }
        if (method == 'PATCH') {
          final body = bodyOf(request);
          final outcome = body['outcome'] as String? ?? 'release';
          final workspace = item['workspace'] as Map? ?? const {};
          final amount = (workspace['amountMinor'] as num?)?.toInt() ?? 0;
          item['status'] = switch (outcome) {
            'refund' => 'resolved_refund',
            'partial' => 'resolved_partial',
            _ => 'resolved_release',
          };
          item['releaseMinor'] = outcome == 'release'
              ? amount
              : (body['releaseMinor'] as num?)?.toInt() ?? 0;
          item['refundMinor'] = outcome == 'refund'
              ? amount
              : (body['refundMinor'] as num?)?.toInt() ?? 0;
          item['resolutionNote'] = body['note'];
          item['resolvedAt'] = '2026-12-20T00:00:00.000Z';
          return json(item);
        }
      }

      if (path == '/api/v1/admin/payouts' && method == 'GET') {
        return json(withStatus(adminPayoutItems));
      }
      final payoutAction = RegExp(
        r'^/api/v1/admin/payouts/([^/]+)$',
      ).firstMatch(path);
      if (payoutAction != null && method == 'PATCH') {
        final item = find(adminPayoutItems, payoutAction.group(1)!);
        if (item == null) return notFound('Payout not found');
        final body = bodyOf(request);
        item['status'] = body['status'];
        if ((body['note'] as String? ?? '').isNotEmpty) {
          item['note'] = body['note'];
        }
        item['processedAt'] = '2026-12-20T00:00:00.000Z';
        return json(item);
      }

      if (path == '/api/v1/admin/consultations' && method == 'GET') {
        return json(withStatus(adminConsultationItems));
      }
      final consultationAnswer = RegExp(
        r'^/api/v1/admin/consultations/([^/]+)$',
      ).firstMatch(path);
      if (consultationAnswer != null && method == 'PATCH') {
        final item = find(adminConsultationItems, consultationAnswer.group(1)!);
        if (item == null) return notFound('Consultation not found');
        item['response'] = bodyOf(request)['response'];
        item['status'] = 'answered';
        item['respondedAt'] = '2026-12-20T00:00:00.000Z';
        return json(item);
      }
    }

    final Object body = switch (path) {
      '/api/v1/jobs' => {'items': jobs, 'nextCursor': null},
      '/api/v1/projects' => {'items': projects, 'nextCursor': null},
      '/api/v1/me/jobs' => myJobs,
      '/api/v1/me/projects' => myProjects,
      '/api/v1/me/saved-jobs' => savedJobs,
      '/api/v1/me/saved-projects' => savedProjects,
      '/api/v1/me/applications' => myJobApplications,
      '/api/v1/me/project-applications' => myProjectApplications,
      '/api/v1/me/opportunity-quota' => opportunityQuota,
      '/api/v1/posts' => {'items': posts, 'nextCursor': null},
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
  bool sponsored = false,
  String? sponsoredAt,
  String? sponsoredUntil,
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
  'sponsored': sponsored,
  'sponsoredAt': sponsoredAt,
  'sponsoredUntil': sponsoredUntil,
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
  String? otherUserId,
  String lastMessageBody = 'Hello there',
  int unread = 0,
}) => {
  'id': id,
  'otherUser': {'id': otherUserId ?? 'user-$id', 'name': name},
  'lastMessage': {'body': lastMessageBody},
  'unread': unread,
  'updatedAt': '2026-01-01T00:00:00.000Z',
};

Map<String, dynamic> messageFixture({
  required String id,
  String conversationId = 'c1',
  String senderId = 'user-sara',
  String body = 'Hello',
  bool mine = false,
  String kind = 'text',
  String? offerId,
  String createdAt = '2026-01-01T00:00:00.000Z',
}) => {
  'id': id,
  'conversationId': conversationId,
  'senderId': senderId,
  'body': body,
  'kind': kind,
  'offerId': offerId,
  'createdAt': createdAt,
  'mine': mine,
};

Map<String, dynamic> notificationFixture({
  required String id,
  String kind = 'like',
  String message = 'Liked your post',
  String actorName = 'Sara Mohamed',
  bool unread = true,
  String? targetType = 'post',
  String? targetId = 'post-1',
  String createdAt = '2026-12-20T00:00:00.000Z',
}) => {
  'id': id,
  'kind': kind,
  'message': message,
  'targetType': targetType,
  'targetId': targetId,
  'readAt': unread ? null : '2026-12-20T00:00:00.000Z',
  'createdAt': createdAt,
  'actor': {'id': 'user-actor', 'name': actorName},
};

Map<String, dynamic> deviceFixture({
  required String token,
  String platform = 'android',
}) => {
  'id': 'device-$token',
  'token': token,
  'platform': platform,
  'createdAt': '2026-12-20T00:00:00.000Z',
  'lastSeenAt': '2026-12-20T00:00:00.000Z',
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

Map<String, dynamic> offerFixture({
  required String id,
  String title = 'Logo project',
  String senderId = 'user-me',
  String senderName = 'Me',
  String recipientId = 'user-sara',
  String recipientName = 'Sara Mohamed',
  String status = 'sent',
  int amountMinor = 100000,
  String deadline = '2027-01-01T00:00:00.000Z',
  String description = 'Create a logo',
  String deliverables = 'SVG and PNG',
  String terms = 'Two revisions',
}) {
  final commission = (amountMinor * 6 + 50) ~/ 100;
  return {
    'id': id,
    'senderId': senderId,
    'recipientId': recipientId,
    'title': title,
    'description': description,
    'deliverables': deliverables,
    'terms': terms,
    'deadline': deadline,
    'amountMinor': amountMinor,
    'commissionMinor': commission,
    'netMinor': amountMinor - commission,
    'currency': 'EGP',
    'status': status,
    'sentAt': status == 'draft' ? null : '2026-12-20T00:00:00.000Z',
    'respondedAt': null,
    'createdAt': '2026-12-20T00:00:00.000Z',
    'updatedAt': '2026-12-20T00:00:00.000Z',
    'senderName': senderName,
    'recipientName': recipientName,
  };
}

Map<String, dynamic> workspaceFixture({
  required String id,
  String title = 'Website redesign',
  String viewerRole = 'client',
  String clientId = 'user-me',
  String clientName = 'Me',
  String freelancerId = 'user-sara',
  String freelancerName = 'Sara Mohamed',
  String workStatus = 'active',
  String paymentStatus = 'unfunded',
  int amountMinor = 1000000,
  String deadline = '2027-01-01T00:00:00.000Z',
  List<Map<String, dynamic>> deliverables = const [],
  List<Map<String, dynamic>> extensions = const [],
}) {
  final commission = (amountMinor * 6 + 50) ~/ 100;
  return {
    'id': id,
    'offerId': 'offer-$id',
    'clientId': clientId,
    'freelancerId': freelancerId,
    'title': title,
    'scope': 'Redesign the marketing site',
    'terms': 'Two revisions',
    'deadline': deadline,
    'amountMinor': amountMinor,
    'commissionMinor': commission,
    'netMinor': amountMinor - commission,
    'currency': 'EGP',
    'paymentStatus': paymentStatus,
    'workStatus': workStatus,
    'createdAt': '2026-12-20T00:00:00.000Z',
    'updatedAt': '2026-12-20T00:00:00.000Z',
    'completedAt': null,
    'clientName': clientName,
    'freelancerName': freelancerName,
    'viewerRole': viewerRole,
    'deliverables': deliverables,
    'extensions': extensions,
  };
}

Map<String, dynamic> deliverableFixture({
  required String id,
  String workspaceId = 'ws-1',
  String status = 'submitted',
  List<String> fileKeys = const ['deliverable/file-1'],
  String note = 'First version',
  String? reviewNote,
}) => {
  'id': id,
  'workspaceId': workspaceId,
  'submittedById': 'user-sara',
  'note': note,
  'fileKeys': fileKeys,
  'status': status,
  'reviewNote': reviewNote,
  'createdAt': '2026-12-20T00:00:00.000Z',
  'reviewedAt': null,
};

Map<String, dynamic> extensionFixture({
  required String id,
  String workspaceId = 'ws-1',
  String status = 'pending',
  String proposedDeadline = '2027-02-01T00:00:00.000Z',
  String reason = 'Scope grew',
}) => {
  'id': id,
  'workspaceId': workspaceId,
  'requestedById': 'user-sara',
  'proposedDeadline': proposedDeadline,
  'reason': reason,
  'status': status,
  'respondedById': null,
  'createdAt': '2026-12-20T00:00:00.000Z',
  'respondedAt': null,
};

Map<String, dynamic> disputeFixture({
  required String id,
  String workspaceId = 'ws-1',
  String workspaceTitle = 'Website redesign',
  String reason = 'Scope mismatch',
  String description = 'The delivered files do not match the brief.',
  String status = 'open',
  String viewerRole = 'client',
  List<Map<String, dynamic>> evidence = const [],
}) => {
  'id': id,
  'workspaceId': workspaceId,
  'openedById': 'user-me',
  'reason': reason,
  'description': description,
  'status': status,
  'releaseMinor': 0,
  'refundMinor': 0,
  'resolutionNote': null,
  'reviewerId': null,
  'workspaceTitle': workspaceTitle,
  'createdAt': '2026-12-20T00:00:00.000Z',
  'resolvedAt': null,
  'viewerRole': viewerRole,
  'workspace': {
    'id': workspaceId,
    'title': workspaceTitle,
    'clientId': 'user-me',
    'freelancerId': 'user-sara',
    'clientName': 'Me',
    'freelancerName': 'Sara Mohamed',
    'amountMinor': 1000000,
    'commissionMinor': 60000,
    'netMinor': 940000,
    'currency': 'EGP',
    'paymentStatus': 'unfunded',
    'workStatus': 'disputed',
    'deadline': '2027-01-01T00:00:00.000Z',
  },
  'evidence': evidence,
};

Map<String, dynamic> checkoutFixture({
  String intentId = 'intent-1',
  int amountMinor = 2500000,
  String currency = 'EGP',
  String status = 'requires_action',
  String checkoutUrl = 'https://checkout.example.test/session',
}) => {
  'intentId': intentId,
  'provider': 'stripe',
  'amountMinor': amountMinor,
  'currency': currency,
  'status': status,
  'checkoutUrl': checkoutUrl,
};

Map<String, dynamic> transactionFixture({
  required String id,
  String type = 'freelancer_credit',
  String direction = 'in',
  int amountMinor = 100000,
  String currency = 'EGP',
  String note = 'Project payout',
  String? workspaceId,
  String? workspaceTitle,
  String createdAt = '2026-12-20T00:00:00.000Z',
}) => {
  'id': id,
  'type': type,
  'direction': direction,
  'amountMinor': amountMinor,
  'currency': currency,
  'note': note,
  'workspaceId': workspaceId,
  'workspaceTitle': workspaceTitle,
  'createdAt': createdAt,
};

Map<String, dynamic> payoutMethodFixture({
  String id = 'method-1',
  String type = 'bank',
  String label = 'Main bank',
  String bankName = 'Nile Bank',
  String accountName = 'Sara Mohamed',
  String accountLast4 = '1234',
  String walletProvider = '',
  bool isDefault = true,
  String createdAt = '2026-12-20T00:00:00.000Z',
}) => {
  'id': id,
  'type': type,
  'label': label,
  'bankName': bankName,
  'accountName': accountName,
  'accountLast4': accountLast4,
  'walletProvider': walletProvider,
  'isDefault': isDefault,
  'createdAt': createdAt,
};

Map<String, dynamic> payoutFixture({
  String id = 'payout-1',
  String methodId = 'method-1',
  int amountMinor = 50000,
  String status = 'pending',
  String note = '',
  String createdAt = '2026-12-20T00:00:00.000Z',
  String? processedAt,
  String userName = '',
}) => {
  'id': id,
  'methodId': methodId,
  'amountMinor': amountMinor,
  'status': status,
  'note': note,
  'createdAt': createdAt,
  'processedAt': processedAt,
  'userName': userName,
};

Map<String, dynamic> verificationAdminFixture({
  String id = 'verification-1',
  String subjectType = 'user',
  String subjectId = 'user-sara',
  String? subjectName = 'Sara Mohamed',
  String status = 'pending',
  String? reviewNote,
  String submittedAt = '2026-12-20T00:00:00.000Z',
  String? reviewedAt,
  String? idPhotoKey = 'verification/id.jpg',
  String? idPhotoUrl,
  String? selfieKey = 'verification/selfie.jpg',
  String? selfieUrl,
  List<Map<String, dynamic>> documents = const [],
}) => {
  'id': id,
  'subjectType': subjectType,
  'subjectId': subjectId,
  'subjectName': subjectName,
  'status': status,
  'reviewNote': reviewNote,
  'submittedAt': submittedAt,
  'reviewedAt': reviewedAt,
  'idPhotoKey': idPhotoKey,
  'idPhotoUrl': idPhotoUrl,
  'selfieKey': selfieKey,
  'selfieUrl': selfieUrl,
  'documents': documents,
  'documentUrls': [for (final document in documents) document['url']],
};

Map<String, dynamic> adminReportFixture({
  String id = 'report-1',
  String reporterId = 'user-reporter',
  String targetType = 'post',
  String targetId = 'post-1',
  String reason = 'Harassment',
  String status = 'open',
  String createdAt = '2026-12-20T00:00:00.000Z',
  String? action,
  String? note,
}) => {
  'id': id,
  'reporterId': reporterId,
  'targetType': targetType,
  'targetId': targetId,
  'reason': reason,
  'status': status,
  'reviewerId': null,
  'action': action,
  'note': note,
  'createdAt': createdAt,
  'reviewedAt': null,
};

Map<String, dynamic> adminFeedbackFixture({
  String id = 'feedback-1',
  String? userId = 'user-sara',
  String? userName = 'Sara Mohamed',
  String? userEmail = 'sara@example.com',
  String type = 'bug',
  String subject = 'Upload fails',
  String body = 'The portfolio upload returns an error.',
  String status = 'open',
  String? reviewNote,
}) => {
  'id': id,
  'userId': userId,
  'userName': userName,
  'userEmail': userEmail,
  'type': type,
  'subject': subject,
  'body': body,
  'status': status,
  'reviewerId': null,
  'reviewNote': reviewNote,
  'createdAt': '2026-12-20T00:00:00.000Z',
  'updatedAt': '2026-12-20T00:00:00.000Z',
  'reviewedAt': null,
};

Map<String, dynamic> safetyAlertFixture({
  String id = 'alert-1',
  String conversationId = 'conversation-1',
  String? messageId = 'message-1',
  String? senderName = 'Sara Mohamed',
  String? reporterName = 'Mona Ali',
  List<Map<String, dynamic>> participants = const [
    {'id': 'user-sara', 'name': 'Sara Mohamed'},
    {'id': 'user-mona', 'name': 'Mona Ali'},
  ],
  String reason = 'external_contact',
  List<String> matchedTypes = const ['phone'],
  String excerpt = 'Call me at +20 101 234 5678',
  String status = 'open',
}) => {
  'id': id,
  'conversationId': conversationId,
  'messageId': messageId,
  'sender': senderName == null ? null : {'id': 'user-sara', 'name': senderName},
  'reporter': reporterName == null
      ? null
      : {'id': 'user-mona', 'name': reporterName},
  'participants': participants,
  'reason': reason,
  'matchedTypes': matchedTypes,
  'excerpt': excerpt,
  'status': status,
  'createdAt': '2026-12-20T00:00:00.000Z',
  'reviewedAt': null,
};

Map<String, dynamic> consultationFixture({
  String id = 'consultation-1',
  String category = 'career_guidance',
  String subject = 'How do I price a logo?',
  String question = 'I am not sure what to charge for a logo project.',
  String? attachmentKey,
  String? response,
  String status = 'pending',
  String createdAt = '2026-12-20T00:00:00.000Z',
  String? respondedAt,
}) => {
  'id': id,
  'category': category,
  'subject': subject,
  'question': question,
  'attachmentKey': attachmentKey,
  'attachmentUrl': null,
  'response': response,
  'respondedById': response == null ? null : 'user-admin',
  'status': status,
  'createdAt': createdAt,
  'respondedAt': respondedAt,
};

Map<String, dynamic> subscriptionFixture({
  String status = 'none',
  bool active = false,
  String? plan,
  String? startsAt,
  String? expiresAt,
  int? amountMinor,
}) => {
  'status': status,
  'active': active,
  'plan': plan,
  'startsAt': startsAt,
  'expiresAt': expiresAt,
  'amountMinor': amountMinor,
};

Map<String, dynamic> pipelineCandidateFixture({
  required String id,
  String jobId = 'job-1',
  String jobTitle = 'Brand designer',
  String stage = 'applications',
  String status = 'submitted',
  String note = 'Portfolio attached',
  String name = 'Sara Mohamed',
  String headline = 'Brand designer',
  String location = 'Cairo',
  List<String> skills = const ['Branding'],
  String? verificationStatus = 'verified',
  String? avatarUrl,
  String createdAt = '2026-12-20T00:00:00.000Z',
  String? pipelineUpdatedAt,
}) => {
  'id': id,
  'jobId': jobId,
  'jobTitle': jobTitle,
  'stage': stage,
  'status': status,
  'note': note,
  'applicant': {
    'id': 'user-$id',
    'name': name,
    'headline': headline,
    'location': location,
    'skills': skills,
    'verificationStatus': verificationStatus,
    'avatarUrl': avatarUrl,
  },
  'createdAt': createdAt,
  'pipelineUpdatedAt': pipelineUpdatedAt,
};

Map<String, dynamic> teamRequestFixture({
  required String id,
  String organizationId = 'org-1',
  String requesterId = 'user-me',
  String title = 'Brand launch team',
  String description = 'Design a brand and its application.',
  List<String> roles = const ['Brand designer'],
  List<String> briefKeys = const [],
  String status = 'open',
  String createdAt = '2026-12-20T00:00:00.000Z',
}) => {
  'id': id,
  'organizationId': organizationId,
  'requesterId': requesterId,
  'title': title,
  'description': description,
  'roles': roles,
  'briefKeys': briefKeys,
  'status': status,
  'createdAt': createdAt,
  'updatedAt': createdAt,
};

Map<String, dynamic> teamParticipantFixture({
  required String userId,
  String name = 'Sara Mohamed',
  String roleTitle = 'Brand designer',
  int amountMinor = 500000,
  String status = 'invited',
  String? respondedAt,
}) => {
  'userId': userId,
  'name': name,
  'roleTitle': roleTitle,
  'amountMinor': amountMinor,
  'status': status,
  'respondedAt': respondedAt,
};

Map<String, dynamic> teamContractFixture({
  required String id,
  String organizationId = 'org-1',
  String createdById = 'user-me',
  String title = 'Brand sprint',
  String scope = 'Design the launch system',
  String terms = 'Two revisions',
  String deadline = '2027-02-01T00:00:00.000Z',
  int amountMinor = 1000000,
  String currency = 'EGP',
  String status = 'draft',
  String createdAt = '2026-12-20T00:00:00.000Z',
  String? sentAt,
  List<Map<String, dynamic>> participants = const [],
}) => {
  'id': id,
  'organizationId': organizationId,
  'createdById': createdById,
  'title': title,
  'scope': scope,
  'terms': terms,
  'deadline': deadline,
  'amountMinor': amountMinor,
  'currency': currency,
  'status': status,
  'createdAt': createdAt,
  'sentAt': sentAt,
  'participants': participants,
};

Map<String, dynamic> myTeamContractFixture({
  String contractId = 'contract-1',
  String organizationName = 'Nile Labs',
  String title = 'Brand sprint',
  String contractStatus = 'sent',
  String participantStatus = 'invited',
  String roleTitle = 'Brand designer',
  int amountMinor = 500000,
}) => {
  'contract': teamContractFixture(
    id: contractId,
    title: title,
    status: contractStatus,
  ),
  'organizationName': organizationName,
  'participant': teamParticipantFixture(
    userId: 'user-sara',
    roleTitle: roleTitle,
    amountMinor: amountMinor,
    status: participantStatus,
  ),
};
