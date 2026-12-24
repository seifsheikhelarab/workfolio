import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/screens/hiring_screen.dart';
import 'package:workfolio/screens/jobs_screen.dart';

import 'support/mock_api.dart';

Future<void> setAccount(
  String type, {
  bool verified = true,
  bool companySubscription = false,
}) async {
  SharedPreferences.setMockInitialValues({
    'account_type': type,
    'account_verified': verified,
    'profile_name': 'Test Hirer',
    'profile_email': 'hirer@example.com',
    if (companySubscription) ...{
      'consent_company_terms_accepted': true,
      'verification_files': ['a.pdf', 'b.pdf'],
      'company_subscription_expires_at': '2027-01-01T00:00:00.000Z',
      'company_subscription_status': 'active',
      'company_subscription_plan': 'business_suite_pro',
    },
  });
  await AccountStore.instance.initialize();
}

Future<void> openComposer(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const MaterialApp(home: Scaffold(body: JobsPage())));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('post-opportunity')));
  await tester.pumpAndSettle();
}

Future<void> enter(WidgetTester tester, String key, String value) async {
  final field = find.byKey(ValueKey('opportunity-$key'));
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pump();
}

Future<void> pickDeadline(WidgetTester tester) async {
  final deadline = find.text('Application deadline');
  await tester.ensureVisible(deadline);
  await tester.tap(deadline);
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    installMockApi();
  });

  testWidgets('freelancers never see publish or manage actions', (
    tester,
  ) async {
    await setAccount('Freelancer');
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: JobsPage())),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('post-opportunity')), findsNothing);
    expect(find.text('Manage'), findsNothing);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HiringPage(onChoose: (_) {})),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('post-opportunity')), findsNothing);
    expect(find.byKey(const ValueKey('manage-opportunities')), findsNothing);
  });

  testWidgets('verified hirer sees publish and manage; unverified is locked', (
    tester,
  ) async {
    await setAccount('Hirer');
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: JobsPage())),
    );
    await tester.pumpAndSettle();
    final button = find.byKey(const ValueKey('post-opportunity'));
    expect(button, findsOneWidget);
    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
    expect(find.text('Manage'), findsOneWidget);

    await setAccount('Hirer', verified: false);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: JobsPage())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Verify to post'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('post-opportunity')))
          .onPressed,
      isNull,
    );
  });

  testWidgets('company needs an active subscription to publish', (
    tester,
  ) async {
    await setAccount('Company');
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: JobsPage())),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('post-opportunity')), findsNothing);

    await setAccount('Company', companySubscription: true);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: JobsPage())),
    );
    await tester.pumpAndSettle();
    final button = find.byKey(const ValueKey('post-opportunity'));
    expect(button, findsOneWidget);
    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
  });

  testWidgets('publishing a job sends the server fields', (tester) async {
    final requests = <http.Request>[];
    installMockApi(requests: requests);
    await setAccount('Hirer');
    await openComposer(tester);

    await enter(tester, 'price', '6500');
    await enter(tester, 'title', 'Senior brand designer');
    await enter(tester, 'description', 'Design a complete brand system');
    await enter(tester, 'skills', 'Figma, Branding');
    await enter(tester, 'experience', 'Senior');
    await enter(tester, 'location', 'Cairo');
    await enter(tester, 'requirements', 'Portfolio');
    await pickDeadline(tester);

    final submit = find.byKey(const ValueKey('publish-opportunity'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    final publish = requests.singleWhere(
      (request) =>
          request.method == 'POST' && request.url.path == '/api/v1/jobs',
    );
    final body = jsonDecode(publish.body) as Map<String, dynamic>;
    expect(body['title'], 'Senior brand designer');
    expect(body['category'], 'Graphic design');
    expect(body['skills'], ['Figma', 'Branding']);
    expect(body['compensationMinor'], 650000);
    expect(body['salaryPeriod'], 'Monthly');
    expect(body['experience'], 'Senior');
    expect(body['employmentType'], 'full_time');
    expect(body['workMode'], 'onsite');
    expect(body['location'], 'Cairo');
    expect(body['deadline'], isNotNull);
  });

  testWidgets('publishing a project sends deliverables and fee', (
    tester,
  ) async {
    final requests = <http.Request>[];
    installMockApi(requests: requests);
    await setAccount('Hirer');
    tester.view.physicalSize = const Size(1200, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: JobsPage(initialProjects: true))),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('post-opportunity')));
    await tester.pumpAndSettle();

    await enter(tester, 'price', '1200');
    await enter(tester, 'title', 'Identity refresh');
    await enter(tester, 'description', 'Refresh the whole brand identity');
    await enter(tester, 'skills', 'Illustrator');
    await enter(tester, 'deliverables', 'Logo and guidelines');
    final projectDeadline = find.text('Project deadline');
    await tester.ensureVisible(projectDeadline);
    await tester.tap(projectDeadline);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    final submit = find.byKey(const ValueKey('publish-opportunity'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    final publish = requests.singleWhere(
      (request) =>
          request.method == 'POST' && request.url.path == '/api/v1/projects',
    );
    final body = jsonDecode(publish.body) as Map<String, dynamic>;
    expect(body['title'], 'Identity refresh');
    expect(body['category'], 'Graphic design');
    expect(body['skills'], ['Illustrator']);
    expect(body['compensationMinor'], 120000);
    expect(body['deliverables'], 'Logo and guidelines');
  });

  testWidgets('the composer shows the server quota and a 429 message', (
    tester,
  ) async {
    installMockApi(
      opportunityQuota: const {
        'limit': 5,
        'used': 3,
        'remainingWeeklyOffers': 2,
      },
    );
    await setAccount('Hirer');
    await openComposer(tester);
    expect(
      find.text('2 of 5 offers remaining this week (3 used)'),
      findsOneWidget,
    );

    installMockApi(
      handler: (request) async {
        if (request.method == 'POST' && request.url.path == '/api/v1/jobs') {
          return http.Response(
            jsonEncode({
              'error': {
                'code': 'weekly_quota_exceeded',
                'message':
                    'Weekly opportunity limit reached. Hirers can publish five opportunities every seven days.',
              },
            }),
            429,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{}', 200);
      },
    );
    await enter(tester, 'price', '500');
    await enter(tester, 'title', 'Brand designer');
    await enter(tester, 'description', 'Design a complete brand system');
    await enter(tester, 'skills', 'Figma');
    await enter(tester, 'experience', 'Junior');
    await pickDeadline(tester);
    final submit = find.byKey(const ValueKey('publish-opportunity'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Weekly opportunity limit reached. Hirers can publish five opportunities every seven days.',
      ),
      findsOneWidget,
    );
  });
}
