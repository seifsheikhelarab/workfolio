import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/data/api_client.dart';
import 'package:workfolio/screens/company_business_dashboard.dart';
import 'package:workfolio/screens/project_workspace_screen.dart';
import 'package:workfolio/screens/team_contracts_screen.dart';
import 'package:workfolio/widgets/common.dart';

import 'support/mock_api.dart';

const activeSubscription = {
  'status': 'active',
  'active': true,
  'plan': 'business_suite_pro',
  'startsAt': '2026-01-01T00:00:00.000Z',
  'expiresAt': '2027-01-01T00:00:00.000Z',
  'amountMinor': 2500000,
};

Future<void> companyAccount({String role = 'owner'}) async {
  SharedPreferences.setMockInitialValues({});
  await AccountStore.instance.clearLocalData();
  await AccountStore.instance.applyMe({
    'user': {
      'id': 'user-me',
      'name': 'Example Company',
      'email': 'business@example.com',
      'accountType': 'company',
      'role': 'user',
    },
    'profile': {'verificationStatus': 'verified'},
    'organizations': [
      {
        'id': 'org-1',
        'name': 'Example Company',
        'slug': 'example-company',
        'role': role,
        'verificationStatus': 'verified',
        'subscription': activeSubscription,
      },
    ],
    'company': {
      'id': 'org-1',
      'name': 'Example Company',
      'slug': 'example-company',
      'role': role,
      'verificationStatus': 'verified',
      'subscription': activeSubscription,
    },
    'activeOrganizationId': 'org-1',
    'consents': {
      'requiredVersions': <String, String>{},
      'accepted': <Map<String, dynamic>>[],
      'status': {'companyTermsAccepted': true},
    },
    'verification': {
      'id': 'verification-1',
      'subjectType': 'organization',
      'subjectId': 'org-1',
      'status': 'approved',
      'documents': [
        {'category': 'commercial_registration', 'key': 'verification/a'},
        {'category': 'tax_supporting', 'key': 'verification/b'},
      ],
    },
  });
}

Future<void> freelancerAccount() async {
  SharedPreferences.setMockInitialValues({});
  await AccountStore.instance.clearLocalData();
  await AccountStore.instance.applyMe({
    'user': {
      'id': 'user-sara',
      'name': 'Sara Mohamed',
      'email': 'sara@example.com',
      'accountType': 'freelancer',
      'role': 'user',
    },
    'profile': {'verificationStatus': 'verified'},
  });
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AccountStore.instance.clearLocalData();
  });

  test('recruitment pipeline loads counts and advances a candidate', () async {
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      recruitment: {
        'counts': {
          'applications': 1,
          'shortlisted': 1,
          'interviews': 0,
          'offers': 0,
          'hired': 0,
        },
        'items': [
          pipelineCandidateFixture(id: 'app-1', stage: 'applications'),
          pipelineCandidateFixture(
            id: 'app-2',
            stage: 'shortlisted',
            name: 'Omar Samir',
          ),
        ],
        'nextCursor': null,
      },
    );

    final data = await ApiClient.instance.recruitmentPipeline('org-1');
    expect((data['counts'] as Map)['applications'], 1);
    expect((data['items'] as List), hasLength(2));

    await ApiClient.instance.advancePipelineStage(
      'org-1',
      'app-1',
      'interviews',
    );

    expect(requests.first.url.path, '/api/v1/organizations/org-1/recruitment');
    expect(
      requests.last.url.path,
      '/api/v1/organizations/org-1/recruitment/app-1',
    );
    expect(requests.last.method, 'PATCH');
    expect(jsonDecode(requests.last.body), {'stage': 'interviews'});

    final after = await ApiClient.instance.recruitmentPipeline('org-1');
    final counts = after['counts'] as Map;
    expect(counts['applications'], 0);
    expect(counts['interviews'], 1);
    final advanced = (after['items'] as List).firstWhere(
      (item) => item['id'] == 'app-1',
    );
    expect(advanced['stage'], 'interviews');
  });

  test('recommendations use the Business Suite directory endpoint', () async {
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      recommendations: [profileDetailFixture()],
    );

    final items = await ApiClient.instance.organizationRecommendations(
      'org-1',
      skills: ['Branding', 'UI'],
      category: 'Design',
    );

    expect(items.single['user']['name'], 'Sara Mohamed');
    expect(
      requests.single.url.path,
      '/api/v1/organizations/org-1/recommendations',
    );
    expect(requests.single.url.queryParameters, {
      'skills': 'Branding,UI',
      'category': 'Design',
    });
  });

  test(
    'brief uploads use the brief area and are stored on the request',
    () async {
      final requests = <http.Request>[];
      installMockApi(requests: requests);

      final key = await ApiClient.instance.uploadBytes(
        area: 'brief',
        contentType: 'application/pdf',
        bytes: [1, 2, 3],
      );
      final created = await ApiClient.instance.createTeamRequest('org-1', {
        'title': 'Brand launch team',
        'description': 'Design a brand and its application.',
        'roles': ['Brand designer'],
        'briefKeys': [key],
      });

      final presign = requests.firstWhere(
        (request) => request.url.path == '/api/v1/uploads/presign',
      );
      expect(jsonDecode(presign.body)['area'], 'brief');
      expect(created['briefKeys'], [key]);
      final post = requests.last;
      expect(post.url.path, '/api/v1/organizations/org-1/team-requests');
      expect(jsonDecode(post.body)['briefKeys'], [key]);

      final listed = await ApiClient.instance.teamRequests('org-1');
      expect(listed.single['title'], 'Brand launch team');
    },
  );

  test('team contracts are created, sent, cancelled and listed', () async {
    final requests = <http.Request>[];
    installMockApi(requests: requests);

    final created = await ApiClient.instance.createTeamContract('org-1', {
      'title': 'Brand sprint',
      'scope': 'Design the launch system',
      'terms': 'Two revisions',
      'deadline': '2027-02-01T00:00:00.000Z',
      'participants': [
        {
          'userId': 'user-sara',
          'roleTitle': 'Brand designer',
          'amountMinor': 500000,
        },
        {
          'userId': 'user-omar',
          'roleTitle': 'UI designer',
          'amountMinor': 500000,
        },
      ],
    });
    expect(created['amountMinor'], 1000000);
    expect((created['participants'] as List), hasLength(2));

    final sent = await ApiClient.instance.sendTeamContract(
      'org-1',
      created['id'] as String,
    );
    expect(sent['status'], 'sent');

    final listed = await ApiClient.instance.teamContracts('org-1');
    expect(listed.single['status'], 'sent');

    final cancelled = await ApiClient.instance.cancelTeamContract(
      'org-1',
      created['id'] as String,
    );
    expect(cancelled['status'], 'cancelled');
    expect(
      requests
          .where((request) => request.method == 'POST')
          .map((request) => request.url.path),
      containsAll([
        '/api/v1/organizations/org-1/team-contracts',
        '/api/v1/organizations/org-1/team-contracts/${created['id']}/send',
        '/api/v1/organizations/org-1/team-contracts/${created['id']}/cancel',
      ]),
    );
  });

  test('a participant lists and responds to their team contracts', () async {
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      myTeamContracts: [
        myTeamContractFixture(contractId: 'contract-1'),
        myTeamContractFixture(
          contractId: 'contract-2',
          participantStatus: 'accepted',
          contractStatus: 'accepted',
        ),
      ],
    );

    final items = await ApiClient.instance.myTeamContracts();
    expect(items, hasLength(2));
    expect(items.first['organizationName'], 'Nile Labs');

    final response = await ApiClient.instance.respondToTeamContract(
      'contract-1',
      accept: true,
    );
    expect(requests.last.url.path, '/api/v1/team-contracts/contract-1/respond');
    expect(jsonDecode(requests.last.body), {'accept': true});
    expect(response['participantStatus'], 'accepted');
    expect(response['contractStatus'], 'accepted');
  });

  test('suite endpoints answer 403 subscription_required', () async {
    installMockApi(subscriptionRequired: true);

    await expectLater(
      ApiClient.instance.recruitmentPipeline('org-1'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.code,
          'code',
          'subscription_required',
        ),
      ),
    );
  });

  Future<void> pumpDashboard(
    WidgetTester tester, {
    BriefPicker? briefPicker,
  }) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CompanyBusinessDashboard(
            onTalent: (_) {},
            onWorkspace: () {},
            briefPicker: briefPicker,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Map<String, dynamic> recruitmentFixture() => {
    'counts': {
      'applications': 1,
      'shortlisted': 1,
      'interviews': 0,
      'offers': 0,
      'hired': 0,
    },
    'items': [
      pipelineCandidateFixture(
        id: 'app-1',
        name: 'Mona Applicant',
        stage: 'applications',
      ),
      pipelineCandidateFixture(
        id: 'app-2',
        name: 'Omar Shortlisted',
        stage: 'shortlisted',
      ),
      pipelineCandidateFixture(
        id: 'app-3',
        name: 'Withdrawn Applicant',
        stage: 'applications',
        status: 'withdrawn',
      ),
    ],
    'nextCursor': null,
  };

  testWidgets('owner sees the live pipeline and advances a candidate', (
    tester,
  ) async {
    await companyAccount();
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      recruitment: recruitmentFixture(),
      recommendations: [profileDetailFixture()],
      teamRequests: [teamRequestFixture(id: 'tr-1')],
      teamContracts: [
        teamContractFixture(
          id: 'tc-1',
          participants: [teamParticipantFixture(userId: 'user-sara')],
        ),
      ],
    );
    await pumpDashboard(tester);

    expect(find.text('Recruitment pipeline'), findsOneWidget);
    expect(find.text('Mona Applicant'), findsOneWidget);
    expect(find.text('Brand launch team'), findsOneWidget);
    expect(find.text('Sara Mohamed'), findsWidgets);

    // A withdrawn applicant stays visible but cannot be advanced.
    expect(find.text('Withdrawn'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('pipeline-advance-app-3')),
      findsNothing,
    );

    await tester.tap(find.byKey(const ValueKey('pipeline-advance-app-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move to Interviews'));
    await tester.pumpAndSettle();

    final patch = requests.lastWhere((request) => request.method == 'PATCH');
    expect(patch.url.path, '/api/v1/organizations/org-1/recruitment/app-1');
    expect(jsonDecode(patch.body), {'stage': 'interviews'});
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('recruitment-count-interviews')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('company member reads the pipeline without management actions', (
    tester,
  ) async {
    await companyAccount(role: 'member');
    installMockApi(
      recruitment: recruitmentFixture(),
      recommendations: [profileDetailFixture()],
      teamRequests: [teamRequestFixture(id: 'tr-1')],
      teamContracts: [teamContractFixture(id: 'tc-1', status: 'sent')],
    );
    await pumpDashboard(tester);

    expect(find.text('Recruitment pipeline'), findsOneWidget);
    expect(find.text('Talent recommendations'), findsOneWidget);
    expect(find.text('Brand launch team'), findsOneWidget);
    expect(find.byKey(const ValueKey('pipeline-advance-app-1')), findsNothing);
    expect(find.byKey(const ValueKey('team-request-create')), findsNothing);
    expect(find.byKey(const ValueKey('team-request-open')), findsNothing);
    expect(find.byKey(const ValueKey('team-contract-create')), findsNothing);
    expect(find.byKey(const ValueKey('team-contract-send-tc-1')), findsNothing);
    expect(
      find.byKey(const ValueKey('team-contract-cancel-tc-1')),
      findsNothing,
    );
    expect(find.textContaining('read the pipeline'), findsOneWidget);
  });

  testWidgets('subscription_required surfaces the checkout action', (
    tester,
  ) async {
    await companyAccount();
    installMockApi(subscriptionRequired: true);
    await pumpDashboard(tester);

    expect(
      find.byKey(const ValueKey('business-subscription-gate')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('business-subscription-checkout')),
      findsOneWidget,
    );
    expect(
      find.textContaining('An active Business Suite Pro subscription'),
      findsWidgets,
    );
    expect(find.text('Recruitment pipeline'), findsNothing);
  });

  testWidgets('team request uploads briefs and lists the created request', (
    tester,
  ) async {
    await companyAccount();
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      recommendations: [profileDetailFixture()],
    );
    await pumpDashboard(
      tester,
      briefPicker: () async => [
        TeamBriefFile(name: 'brief.pdf', bytes: Uint8List.fromList([1, 2, 3])),
      ],
    );

    await tester.tap(find.byKey(const ValueKey('team-request-open')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('team-request-title')),
      'Launch team',
    );
    await tester.enterText(
      find.byKey(const ValueKey('team-request-description')),
      'Design the launch',
    );
    await tester.tap(find.widgetWithText(FilterChip, 'Brand designer').first);
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('team-request-attach')));
    await tester.pumpAndSettle();
    expect(find.text('brief.pdf'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('team-request-submit')));
    await tester.pumpAndSettle();

    final presign = requests.firstWhere(
      (request) => request.url.path == '/api/v1/uploads/presign',
    );
    expect(jsonDecode(presign.body)['area'], 'brief');
    final create = requests.firstWhere(
      (request) =>
          request.method == 'POST' &&
          request.url.path == '/api/v1/organizations/org-1/team-requests',
    );
    final body = jsonDecode(create.body) as Map<String, dynamic>;
    expect(body['briefKeys'], ['brief/file-1']);
    expect(body['roles'], ['Brand designer']);
    expect(find.text('Launch team'), findsOneWidget);
  });

  testWidgets('owner creates, sends and cancels a team contract', (
    tester,
  ) async {
    await companyAccount();
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      recommendations: [profileDetailFixture()],
    );
    await pumpDashboard(tester);

    await tester.tap(find.byKey(const ValueKey('team-contract-create')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('team-contract-title')),
      'Sprint contract',
    );
    await tester.enterText(
      find.byKey(const ValueKey('team-contract-scope')),
      'Design the sprint',
    );
    await tester.enterText(
      find.byKey(const ValueKey('team-contract-terms')),
      'Two rounds of revisions',
    );
    await tester.tap(
      find.byKey(const ValueKey('team-contract-participant-user-sara')),
    );
    await tester.pump();
    await tester.enterText(
      find.byKey(const ValueKey('team-contract-amount-user-sara')),
      '5000',
    );
    await tester.tap(find.byKey(const ValueKey('team-contract-deadline')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('team-contract-submit')));
    await tester.pumpAndSettle();

    final create = requests.firstWhere(
      (request) =>
          request.method == 'POST' &&
          request.url.path == '/api/v1/organizations/org-1/team-contracts',
    );
    final body = jsonDecode(create.body) as Map<String, dynamic>;
    expect(body['participants'], [
      {
        'userId': 'user-sara',
        'roleTitle': 'Brand designer',
        'amountMinor': 500000,
      },
    ]);

    await tester.tap(
      find.byKey(const ValueKey('team-contract-send-team-contract-1')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sent'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('team-contract-cancel-team-contract-1')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Cancelled'), findsOneWidget);
  });

  testWidgets('a freelancer accepts or declines a team contract', (
    tester,
  ) async {
    await freelancerAccount();
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      myTeamContracts: [
        myTeamContractFixture(contractId: 'contract-1'),
        myTeamContractFixture(
          contractId: 'contract-2',
          title: 'Second contract',
        ),
      ],
    );
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: TeamContractsPage())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Brand sprint'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('team-contract-accept-contract-1')),
    );
    await tester.pumpAndSettle();
    final accept = requests.lastWhere(
      (request) => request.url.path.endsWith('/contract-1/respond'),
    );
    expect(jsonDecode(accept.body), {'accept': true});
    expect(find.text('My response: Accepted'), findsOneWidget);

    final declineButton = find.byKey(
      const ValueKey('team-contract-decline-contract-2'),
    );
    await tester.ensureVisible(declineButton);
    await tester.tap(declineButton);
    await tester.pumpAndSettle();
    final decline = requests.lastWhere(
      (request) => request.url.path.endsWith('/contract-2/respond'),
    );
    expect(jsonDecode(decline.body), {'accept': false});
    expect(find.text('My response: Declined'), findsOneWidget);
  });

  testWidgets('only freelancers see My team contracts in the workspace', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await freelancerAccount();
    installMockApi();
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ProjectWorkspacePage())),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('my-team-contracts')), findsOneWidget);
    expect(
      AccountStore.instance.rolePolicy.allowedSections.contains(
        Section.business,
      ),
      isFalse,
    );

    await companyAccount();
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ProjectWorkspacePage())),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('my-team-contracts')), findsNothing);
  });
}
