import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/api_client.dart';
import 'package:workfolio/data/realtime_service.dart';

import 'support/mock_api.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> signIn() async {
    await ApiClient.instance.signIn(
      email: 'test@example.com',
      password: 'secret',
    );
  }

  test('auth: sign in stores the bearer token, sign out clears it', () async {
    installMockApi();
    expect(ApiClient.instance.isAuthenticated, isFalse);
    await signIn();
    expect(ApiClient.instance.isAuthenticated, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('auth_token'), 'test-token');
    await ApiClient.instance.restoreSession();
    expect(ApiClient.instance.isAuthenticated, isTrue);
    await ApiClient.instance.signOut();
    expect(ApiClient.instance.isAuthenticated, isFalse);
    expect(prefs.getString('auth_token'), isNull);
  });

  test('me: reads the account payload', () async {
    installMockApi(
      me: {
        'user': {'id': 'user-1', 'name': 'Sara'},
        'organizations': const [],
      },
    );
    await signIn();
    final me = await ApiClient.instance.me();
    expect((me['user'] as Map)['name'], 'Sara');
  });

  test('posts: lists, reacts and comments through the API', () async {
    final requests = <http.Request>[];
    installMockApi(
      posts: [postFixture(author: 'Sara Mohamed')],
      requests: requests,
    );
    await signIn();
    final feed = await ApiClient.instance.feed(filter: 'following');
    expect((feed['items'] as List).single['author']['name'], 'Sara Mohamed');
    expect(requests.last.url.queryParameters['filter'], 'following');

    await ApiClient.instance.togglePostLike('post-1');
    expect(requests.last.url.path, '/api/v1/posts/post-1/like');
    await ApiClient.instance.togglePostSave('post-1');
    expect(requests.last.url.path, '/api/v1/posts/post-1/save');
    await ApiClient.instance.togglePostRepost('post-1');
    expect(requests.last.url.path, '/api/v1/posts/post-1/repost');
    await ApiClient.instance.togglePostInterest('post-1');
    expect(requests.last.url.path, '/api/v1/posts/post-1/interest');
    await ApiClient.instance.reportPost('post-1', 'spam');
    expect(requests.last.url.path, '/api/v1/posts/post-1/report');

    await ApiClient.instance.addComment(
      'post-1',
      'A reply',
      parentCommentId: 'comment-1',
    );
    expect(requests.last.url.path, '/api/v1/posts/post-1/comments');
    expect(jsonDecode(requests.last.body)['parentCommentId'], 'comment-1');
    await ApiClient.instance.postComments('post-1');
    expect(requests.last.url.path, '/api/v1/posts/post-1/comments');

    final translated = await ApiClient.instance.translatePost('post-1', 'ar');
    expect(translated['translatedText'], 'Translated post');
  });

  test('profiles: reads a profile and runs every profile action', () async {
    final requests = <http.Request>[];
    installMockApi(
      profile: profileDetailFixture(),
      blockedUsers: [blockedUserFixture()],
      savedProfiles: [
        {
          'id': 'save-1',
          'user': {'id': 'user-sara', 'name': 'Sara Mohamed'},
          'profile': {
            'headline': 'Brand designer',
            'skills': ['Branding'],
          },
        },
      ],
      requests: requests,
    );
    await signIn();
    final detail = await ApiClient.instance.publicProfile('user-sara');
    expect((detail['user'] as Map)['name'], 'Sara Mohamed');

    await ApiClient.instance.toggleFollow('user-sara');
    expect(requests.last.url.path, '/api/v1/profiles/user-sara/follow');
    expect(await ApiClient.instance.toggleProfileSave('user-sara'), {
      'saved': true,
    });
    expect(await ApiClient.instance.blockProfile('user-sara'), {
      'blocked': true,
    });
    expect(await ApiClient.instance.unblockProfile('user-sara'), {
      'blocked': false,
    });
    await ApiClient.instance.reportProfile('user-sara', 'spam');
    expect(requests.last.url.path, '/api/v1/profiles/user-sara/report');
    await ApiClient.instance.reviewProfile('user-sara', rating: 5);
    expect(requests.last.url.path, '/api/v1/profiles/user-sara/reviews');

    expect(await ApiClient.instance.blockedUsers(), hasLength(1));
    expect(await ApiClient.instance.savedProfiles(), hasLength(1));
  });

  test('jobs: browses, manages, saves and applies', () async {
    installMockApi(
      jobs: [jobFixture(id: 'job-1', title: 'Brand designer')],
      myJobs: [jobFixture(id: 'job-mine', title: 'My listing')],
      jobApplications: [applicationFixture(id: 'app-1')],
      savedJobs: [jobFixture(id: 'job-1', title: 'Brand designer')],
      myJobApplications: [
        {
          'id': 'app-1',
          'jobId': 'job-1',
          'jobTitle': 'Brand designer',
          'companyName': 'Nile Labs',
          'status': 'pending',
          'createdAt': '2026-12-20T00:00:00.000Z',
        },
      ],
    );
    await signIn();
    final page = await ApiClient.instance.jobs(q: 'brand');
    expect((page['items'] as List).single['title'], 'Brand designer');
    expect((await ApiClient.instance.job('job-1'))['id'], 'job-1');
    expect(
      (await ApiClient.instance.createJob({'title': 'New'}))['id'],
      'job-new',
    );
    expect(
      (await ApiClient.instance.updateJob('job-1', {
        'title': 'Updated',
      }))['title'],
      'Updated',
    );
    await ApiClient.instance.deleteJob('job-1');

    expect((await ApiClient.instance.toggleJobSave('job-1'))['saved'], isFalse);
    expect((await ApiClient.instance.toggleJobSave('job-1'))['saved'], isTrue);
    expect((await ApiClient.instance.applyToJob('job-1'))['status'], 'pending');
    expect(
      (await ApiClient.instance.withdrawJobApplication('job-1'))['status'],
      'withdrawn',
    );
    expect(await ApiClient.instance.jobApplications('job-1'), hasLength(1));
    expect(
      (await ApiClient.instance.updateJobApplication(
        'job-1',
        'app-1',
        'shortlisted',
      ))['status'],
      'shortlisted',
    );

    expect((await ApiClient.instance.opportunityQuota())['limit'], 5);
    expect(await ApiClient.instance.myJobs(), hasLength(1));
    expect(await ApiClient.instance.myJobApplications(), hasLength(1));
    expect(await ApiClient.instance.savedJobs(), hasLength(1));
  });

  test('projects: browses, manages, saves and applies', () async {
    installMockApi(
      projects: [projectFixture(id: 'project-1', title: 'Brand sprint')],
      myProjects: [projectFixture(id: 'project-mine', title: 'Mine')],
      projectApplications: [applicationFixture(id: 'p-app-1')],
      savedProjects: [projectFixture(id: 'project-1', title: 'Brand sprint')],
      myProjectApplications: [
        {
          'id': 'p-app-1',
          'projectId': 'project-1',
          'projectTitle': 'Brand sprint',
          'status': 'pending',
          'proposal': 'I can help',
          'createdAt': '2026-12-20T00:00:00.000Z',
        },
      ],
    );
    await signIn();
    final page = await ApiClient.instance.projects(status: 'open');
    expect((page['items'] as List).single['title'], 'Brand sprint');
    expect((await ApiClient.instance.project('project-1'))['id'], 'project-1');
    expect(
      (await ApiClient.instance.createProject({'title': 'New'}))['id'],
      'project-new',
    );
    expect(
      (await ApiClient.instance.updateProject('project-1', {
        'title': 'Updated',
      }))['title'],
      'Updated',
    );
    await ApiClient.instance.deleteProject('project-1');

    expect(
      (await ApiClient.instance.toggleProjectInterest(
        'project-1',
      ))['interested'],
      isTrue,
    );
    expect(
      (await ApiClient.instance.toggleProjectSave('project-1'))['saved'],
      isFalse,
    );
    expect(
      (await ApiClient.instance.applyToProject(
        'project-1',
        proposal: 'Plan',
      ))['status'],
      'pending',
    );
    expect(
      (await ApiClient.instance.withdrawProjectApplication(
        'project-1',
      ))['status'],
      'withdrawn',
    );
    expect(
      await ApiClient.instance.projectApplications('project-1'),
      hasLength(1),
    );
    expect(
      (await ApiClient.instance.updateProjectApplication(
        'project-1',
        'p-app-1',
        'accepted',
      ))['status'],
      'accepted',
    );
    expect(await ApiClient.instance.myProjects(), hasLength(1));
    expect(await ApiClient.instance.savedProjects(), hasLength(1));
    expect(await ApiClient.instance.myProjectApplications(), hasLength(1));
  });

  test(
    'messages: conversations, threads, sending, reading and reporting',
    () async {
      installMockApi(
        conversations: [
          conversationFixture(
            id: 'c1',
            name: 'Sara Mohamed',
            otherUserId: 'user-sara',
          ),
        ],
        conversationMessages: [messageFixture(id: 'm1')],
      );
      await signIn();
      final inbox = await ApiClient.instance.conversations();
      expect((inbox['data'] as List).single['id'], 'c1');
      final created = await ApiClient.instance.createConversation('user-sara');
      expect(created['id'], 'c1');
      final thread = await ApiClient.instance.conversationMessages('c1');
      expect((thread['items'] as List).single['id'], 'm1');
      final sent = await ApiClient.instance.sendMessage('c1', body: 'Hello');
      expect(sent['body'], 'Hello');
      expect(sent['mine'], isTrue);
      await ApiClient.instance.readConversation('c1');
      expect(
        (await ApiClient.instance.reportConversation('c1'))['alertId'],
        'alert-1',
      );
    },
  );

  test('notifications: pages with cursors and updates unread counts', () async {
    installMockApi(
      notifications: [
        notificationFixture(id: 'n1'),
        notificationFixture(id: 'n2', kind: 'follow'),
        notificationFixture(id: 'n3', unread: false),
      ],
    );
    await signIn();
    final first = await ApiClient.instance.notifications(limit: 2);
    expect(first['items'], hasLength(2));
    expect(first['nextCursor'], '2');
    expect(first['unread'], 2);
    final second = await ApiClient.instance.notifications(
      cursor: '2',
      limit: 2,
    );
    expect(second['items'], hasLength(1));
    expect(second['nextCursor'], isNull);
    final read = await ApiClient.instance.markNotificationRead('n1');
    expect(read['unread'], 1);
    await ApiClient.instance.markNotificationsRead();
  });

  test('search: queries the unified index, freelancers and trends', () async {
    installMockApi(
      search: searchFixture(
        professionals: [professionalFixture()],
        companies: [companyFixture()],
        jobs: [jobFixture(id: 'job-1', title: 'Brand designer')],
        projects: [projectFixture(id: 'project-1', title: 'Brand sprint')],
        posts: [postFixture(author: 'Sara Mohamed')],
      ),
      freelancers: [professionalFixture()],
      trending: [
        {'skill': 'Branding', 'count': 12},
      ],
    );
    await signIn();
    final results = await ApiClient.instance.search(q: 'brand');
    expect(results['professionals'], hasLength(1));
    expect(results['companies'], hasLength(1));
    expect(results['jobs'], hasLength(1));
    expect(results['projects'], hasLength(1));
    expect(results['posts'], hasLength(1));
    expect(
      await ApiClient.instance.freelancers(specialty: 'branding'),
      hasLength(1),
    );
    expect(
      (await ApiClient.instance.trendingSkills(limit: 5)).single['skill'],
      'Branding',
    );
  });

  test(
    'uploads: presigns, PUTs the bytes and returns the object key',
    () async {
      final requests = <http.Request>[];
      installMockApi(requests: requests);
      await signIn();
      final key = await ApiClient.instance.uploadBytes(
        area: 'portfolio',
        contentType: 'image/png',
        bytes: [1, 2, 3],
      );
      expect(key, 'portfolio/file-1');
      expect(
        requests.where(
          (request) => request.url.path == '/api/v1/uploads/presign',
        ),
        hasLength(1),
      );
      expect(requests.last.method, 'PUT');
      expect(requests.last.url.host, 'uploads.example.test');
    },
  );

  test('offers: creates, lists, edits and runs each transition', () async {
    installMockApi(
      offers: [
        offerFixture(id: 'offer-1'),
        offerFixture(id: 'offer-2', status: 'sent'),
      ],
    );
    await signIn();
    final created = await ApiClient.instance.createOffer({'title': 'Draft'});
    expect(created['status'], 'draft');
    expect((await ApiClient.instance.offers())['items'], hasLength(3));
    expect((await ApiClient.instance.offer('offer-1'))['id'], 'offer-1');
    expect(
      (await ApiClient.instance.updateOffer('offer-1', {
        'title': 'Edited',
      }))['title'],
      'Edited',
    );
    expect((await ApiClient.instance.sendOffer('offer-1'))['status'], 'sent');
    expect(
      (await ApiClient.instance.declineOffer('offer-1'))['status'],
      'declined',
    );
    expect(
      (await ApiClient.instance.withdrawOffer('offer-2'))['status'],
      'withdrawn',
    );
    final accepted = await ApiClient.instance.acceptOffer('offer-1');
    expect((accepted['workspace'] as Map)['id'], 'workspace-from-offer');
  });

  test('workspaces: lists, submits, reviews, extends and downloads', () async {
    installMockApi(
      workspaces: [
        workspaceFixture(
          id: 'ws-1',
          deliverables: [deliverableFixture(id: 'd-1')],
          extensions: [extensionFixture(id: 'e-1')],
        ),
      ],
      workspaceTransactions: {
        'ws-1': [transactionFixture(id: 't-1')],
      },
    );
    await signIn();
    expect(await ApiClient.instance.workspaces(), hasLength(1));
    expect((await ApiClient.instance.workspace('ws-1'))['id'], 'ws-1');
    final submitted = await ApiClient.instance.submitDeliverable(
      'ws-1',
      fileKeys: ['deliverable/file-1'],
      note: 'Done',
    );
    expect(submitted['status'], 'submitted');
    expect(
      (await ApiClient.instance.approveDeliverable('ws-1', 'd-1'))['status'],
      'approved',
    );
    expect(
      (await ApiClient.instance.requestRevision(
        'ws-1',
        'd-1',
        reviewNote: 'Fix spacing',
      ))['status'],
      'revision_requested',
    );
    expect(
      (await ApiClient.instance.deliverableDownload('ws-1', 'd-1', 'k'))['url'],
      'https://files.example.test/k',
    );
    expect(
      (await ApiClient.instance.requestDeadlineExtension(
        'ws-1',
        proposedDeadline: DateTime.utc(2027, 2, 1),
        reason: 'Scope',
      ))['status'],
      'pending',
    );
    expect(
      (await ApiClient.instance.respondToDeadlineExtension(
        'ws-1',
        'e-1',
        'approved',
      ))['status'],
      'approved',
    );
    final payments = await ApiClient.instance.workspacePayments('ws-1');
    expect((payments['items'] as List).single['id'], 't-1');
  });

  test('disputes: opens, lists, reads and attaches evidence', () async {
    installMockApi(workspaces: [workspaceFixture(id: 'ws-1')]);
    await signIn();
    final opened = await ApiClient.instance.openDispute(
      'ws-1',
      reason: 'Scope',
      description: 'Mismatch',
    );
    expect(opened['reason'], 'Scope');
    expect(await ApiClient.instance.disputes(), hasLength(1));
    final id = opened['id'] as String;
    expect((await ApiClient.instance.dispute(id))['id'], id);
    final evidence = await ApiClient.instance.addDisputeEvidence(
      id,
      fileKey: 'dispute/file-1',
      note: 'Brief',
    );
    expect(evidence['fileKey'], 'dispute/file-1');
  });

  test(
    'payments: config, summary, transactions, methods and payouts',
    () async {
      installMockApi(
        workspaces: [workspaceFixture(id: 'ws-1')],
        paymentTransactions: [transactionFixture(id: 't-1')],
        payoutMethods: [payoutMethodFixture()],
        payouts: [payoutFixture()],
        workspaceTransactions: {
          'ws-1': [transactionFixture(id: 't-2')],
        },
      );
      await signIn();
      expect((await ApiClient.instance.paymentConfig())['provider'], 'stripe');
      expect((await ApiClient.instance.paymentSummary())['currency'], 'EGP');
      final transactions = await ApiClient.instance.paymentTransactions();
      expect((transactions['items'] as List).single['id'], 't-1');
      final checkout = await ApiClient.instance.startWorkspaceCheckout('ws-1');
      expect(checkout['checkoutUrl'], 'https://checkout.example.test/session');

      expect(await ApiClient.instance.payoutMethods(), hasLength(1));
      final method = await ApiClient.instance.createPayoutMethod({
        'type': 'bank',
        'accountNumber': '12345678',
        'label': 'Main',
      });
      expect(method['accountLast4'], '5678');
      await ApiClient.instance.deletePayoutMethod(method['id'] as String);
      expect(await ApiClient.instance.payouts(), hasLength(1));
      final payout = await ApiClient.instance.requestPayout(
        methodId: 'method-1',
        amountMinor: 5000,
      );
      expect(payout['amountMinor'], 5000);
      final workspace = await ApiClient.instance.workspacePayments('ws-1');
      expect((workspace['items'] as List).single['id'], 't-2');
    },
  );

  test(
    'subscriptions: reads the org term, starts checkout and sponsors jobs',
    () async {
      installMockApi(
        jobs: [jobFixture(id: 'job-1', title: 'Brand designer')],
        subscription: subscriptionFixture(
          status: 'active',
          active: true,
          plan: 'business_suite_pro',
          amountMinor: 2500000,
        ),
      );
      await signIn();
      final subscription = await ApiClient.instance.organizationSubscription(
        'org-1',
      );
      expect(subscription['active'], isTrue);
      expect(
        (await ApiClient.instance.startSubscriptionCheckout(
          'org-1',
        ))['checkoutUrl'],
        'https://checkout.example.test/session',
      );
      final sponsor = await ApiClient.instance.sponsorJob('job-1');
      expect(sponsor['amountMinor'], 500000);
    },
  );

  test(
    'recruitment: pipeline, recommendations, team requests and contracts',
    () async {
      installMockApi(
        recruitment: {
          'counts': {
            'applications': 1,
            'shortlisted': 0,
            'interviews': 0,
            'offers': 0,
            'hired': 0,
          },
          'items': [pipelineCandidateFixture(id: 'app-1')],
          'nextCursor': null,
        },
        recommendations: [professionalFixture()],
        teamRequests: [teamRequestFixture(id: 'tr-1')],
        teamContracts: [teamContractFixture(id: 'tc-1')],
        myTeamContracts: [myTeamContractFixture(contractId: 'tc-1')],
      );
      await signIn();
      final pipeline = await ApiClient.instance.recruitmentPipeline('org-1');
      expect(pipeline['counts']['applications'], 1);
      expect(
        (await ApiClient.instance.advancePipelineStage(
          'org-1',
          'app-1',
          'shortlisted',
        ))['stage'],
        'shortlisted',
      );
      expect(
        await ApiClient.instance.organizationRecommendations('org-1'),
        hasLength(1),
      );
      expect(await ApiClient.instance.teamRequests('org-1'), hasLength(1));
      expect(
        (await ApiClient.instance.createTeamRequest('org-1', {
          'title': 'New team',
          'roles': ['Designer'],
        }))['title'],
        'New team',
      );
      expect(
        await ApiClient.instance.teamRequestRecommendations('org-1', 'tr-1'),
        hasLength(1),
      );
      expect(
        (await ApiClient.instance.teamRequestBriefUrl(
          'org-1',
          'tr-1',
          'brief.pdf',
        ))['url'],
        'https://files.example.test/brief.pdf',
      );
      expect(await ApiClient.instance.teamContracts('org-1'), hasLength(1));
      expect(
        (await ApiClient.instance.createTeamContract('org-1', {
          'title': 'New contract',
          'participants': [
            {'userId': 'user-sara', 'name': 'Sara', 'amountMinor': 1000},
          ],
        }))['title'],
        'New contract',
      );
      expect(
        (await ApiClient.instance.sendTeamContract('org-1', 'tc-1'))['status'],
        'sent',
      );
      expect(
        (await ApiClient.instance.cancelTeamContract(
          'org-1',
          'tc-1',
        ))['status'],
        'cancelled',
      );
      expect(await ApiClient.instance.myTeamContracts(), hasLength(1));
      expect(
        (await ApiClient.instance.respondToTeamContract(
          'tc-1',
          accept: true,
        ))['participantStatus'],
        'accepted',
      );
    },
  );

  test('admin: every moderation queue and action', () async {
    installMockApi(
      adminVerifications: [verificationAdminFixture()],
      adminReports: [adminReportFixture()],
      adminFeedback: [adminFeedbackFixture()],
      adminSafetyAlerts: [safetyAlertFixture()],
      safetyAlertMessages: {
        'alert-1': [messageFixture(id: 'm-1', body: 'Reported text')],
      },
      adminDisputes: [disputeFixture(id: 'dispute-1')],
      adminPayouts: [payoutFixture()],
      adminConsultations: [consultationFixture()],
    );
    await signIn();
    expect(await ApiClient.instance.adminVerifications(), hasLength(1));
    expect(
      (await ApiClient.instance.adminReviewVerification(
        'verification-1',
        status: 'approved',
        note: 'Looks good',
      ))['status'],
      'approved',
    );
    expect(await ApiClient.instance.adminReports(), hasLength(1));
    expect(
      (await ApiClient.instance.adminResolveReport(
        'report-1',
        status: 'resolved',
        action: 'warn',
        note: 'Warned',
      ))['action'],
      'warn',
    );
    expect(await ApiClient.instance.adminFeedback(), hasLength(1));
    expect(
      (await ApiClient.instance.adminTriageFeedback(
        'feedback-1',
        status: 'reviewed',
      ))['status'],
      'reviewed',
    );
    expect(
      (await ApiClient.instance.adminModerateUser(
        'user-1',
        action: 'ban',
        reason: 'Spam',
      ))['banned'],
      isTrue,
    );
    expect(await ApiClient.instance.adminSafetyAlerts(), hasLength(1));
    expect(
      await ApiClient.instance.adminSafetyAlertMessages('alert-1'),
      hasLength(1),
    );
    expect(
      (await ApiClient.instance.adminResolveSafetyAlert(
        'alert-1',
        'resolved',
      ))['status'],
      'resolved',
    );
    expect(await ApiClient.instance.adminDisputes(), hasLength(1));
    expect(
      (await ApiClient.instance.adminDispute('dispute-1'))['id'],
      'dispute-1',
    );
    expect(
      (await ApiClient.instance.adminResolveDispute(
        'dispute-1',
        outcome: 'release',
        note: 'Paid out',
      ))['status'],
      'resolved_release',
    );
    expect(await ApiClient.instance.adminPayouts(), hasLength(1));
    expect(
      (await ApiClient.instance.adminProcessPayout(
        'payout-1',
        status: 'paid',
      ))['status'],
      'paid',
    );
    expect(await ApiClient.instance.adminConsultations(), hasLength(1));
    expect(
      (await ApiClient.instance.answerConsultation(
        'consultation-1',
        'Here is my answer',
      ))['status'],
      'answered',
    );
    expect(await ApiClient.instance.consultations(), isEmpty);
    await ApiClient.instance.createConsultation(
      category: 'career',
      subject: 'Pricing',
      question: 'How much?',
    );
  });

  test('devices: lists, registers and unregisters push tokens', () async {
    installMockApi(devices: [deviceFixture(token: 'token-1')]);
    await signIn();
    expect(await ApiClient.instance.devices(), hasLength(1));
    final added = await ApiClient.instance.registerDevice(
      token: 'token-2',
      platform: 'ios',
    );
    expect(added['token'], 'token-2');
    expect(await ApiClient.instance.devices(), hasLength(2));
    await ApiClient.instance.unregisterDevice('token-2');
    expect(await ApiClient.instance.devices(), hasLength(1));
  });

  test('me writes: every mutation hits its documented route', () async {
    final requests = <http.Request>[];
    installMockApi(requests: requests);
    await signIn();
    await ApiClient.instance.onboarding({'accountType': 'freelancer'});
    expect(requests.last.url.path, '/api/v1/me/onboarding');
    await ApiClient.instance.acceptConsents([
      {'documentType': 'individual_terms', 'version': '1'},
    ]);
    expect(requests.last.url.path, '/api/v1/me/consents');
    await ApiClient.instance.deleteAccount(password: 'secret');
    expect(requests.last.url.path, '/api/v1/me/delete-account');
    await ApiClient.instance.updateProfile({'headline': 'Designer'});
    expect(requests.last.url.path, '/api/v1/me/profile');
    await ApiClient.instance.updateUser(name: 'Sara');
    expect(requests.last.url.path, '/api/auth/update-user');
    await ApiClient.instance.updateSettings({'pushNotifications': false});
    expect(requests.last.url.path, '/api/v1/me/settings');
    await ApiClient.instance.submitVerification({'documents': const []});
    expect(requests.last.url.path, '/api/v1/me/verification');
    expect(await ApiClient.instance.myVerification(), isEmpty);
    await ApiClient.instance.updateCompanyProfile('org-1', {'about': 'Hi'});
    expect(requests.last.url.path, '/api/v1/organizations/org-1/company');
    await ApiClient.instance.sendFeedback(
      type: 'bug',
      subject: 'Upload',
      body: 'Fails',
    );
    expect(requests.last.url.path, '/api/v1/feedback');
    expect((await ApiClient.instance.myPortfolio())['data'], isNull);
    await ApiClient.instance.addPortfolio(
      title: 'Logo',
      description: 'Made it',
    );
    expect(requests.last.url.path, '/api/v1/me/portfolio');
  });

  test('events: parses SSE frames split across chunks', () async {
    final chunks = [
      utf8.encode('event: notification\nid: 7\ndata: {"id":"n1",\n'),
      utf8.encode('data: "kind":"like"}\n\n'),
      utf8.encode(': keep-alive\n\n'),
      utf8.encode('event: ping\ndata: {}\n\n'),
    ];
    final events = await parseEventStream(Stream.fromIterable(chunks)).toList();
    expect(events, hasLength(2));
    expect(events.first.event, 'notification');
    expect(events.first.id, '7');
    expect(events.first.data['kind'], 'like');
    expect(events.last.event, 'ping');
  });
}
