import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/screens/jobs_screen.dart';

import 'support/mock_api.dart';

Future<void> setAccount(String type, {bool verified = true}) async {
  SharedPreferences.setMockInitialValues({
    'account_type': type,
    'account_verified': verified,
    'profile_name': 'Test Account',
    'profile_email': 'test@example.com',
  });
  await AccountStore.instance.initialize();
}

Future<void> pumpJobs(WidgetTester tester, {bool projects = false}) async {
  tester.view.physicalSize = const Size(1200, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: JobsPage(initialProjects: projects)),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    installMockApi();
  });

  testWidgets('job details save, apply with a note and withdraw', (
    tester,
  ) async {
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      jobs: [jobFixture(title: 'Product Designer', id: 'job-1')],
    );
    await setAccount('Freelancer');
    await pumpJobs(tester);

    await tapVisible(tester, find.text('Product Designer'));
    await tapVisible(tester, find.byKey(const ValueKey('details-save')));
    expect(requests.last.url.path, '/api/v1/jobs/job-1/save');

    await tapVisible(tester, find.byKey(const ValueKey('apply-now')));
    await tester.enterText(
      find.byKey(const ValueKey('application-message')),
      'Excited to help',
    );
    await tapVisible(tester, find.text('Send application'));
    final apply = requests.lastWhere(
      (request) => request.url.path == '/api/v1/jobs/job-1/apply',
    );
    expect(jsonDecode(apply.body), {'note': 'Excited to help'});
    expect(find.text('Application status: Pending'), findsOneWidget);

    await tapVisible(
      tester,
      find.byKey(const ValueKey('withdraw-application')),
    );
    expect(requests.last.url.path, '/api/v1/jobs/job-1/apply/withdraw');
    expect(find.text('Application status: Withdrawn'), findsOneWidget);
  });

  testWidgets('saved and applied state comes from the server viewer', (
    tester,
  ) async {
    installMockApi(
      jobs: [
        jobFixture(
          title: 'Saved role',
          id: 'job-9',
          saved: true,
          applied: true,
          applicationStatus: 'reviewing',
        ),
      ],
    );
    await setAccount('Freelancer');
    await pumpJobs(tester);

    expect(find.byIcon(Icons.bookmark), findsOneWidget);
    await tapVisible(tester, find.text('Saved role'));
    expect(find.text('Application status: Reviewing'), findsOneWidget);
    expect(find.byKey(const ValueKey('apply-now')), findsNothing);
  });

  testWidgets('my jobs list server listings and applicant stages update', (
    tester,
  ) async {
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      myJobs: [jobFixture(title: 'Mine to manage', id: 'job-mine')],
      jobApplications: [applicationFixture(id: 'app-1')],
    );
    await setAccount('Hirer');
    await pumpJobs(tester);

    await tapVisible(tester, find.text('Manage'));
    expect(find.text('Mine to manage'), findsOneWidget);

    await tapVisible(tester, find.text('Applications'));
    expect(find.text('Sara Mohamed'), findsOneWidget);
    expect(find.text('I would love to help'), findsOneWidget);

    await tapVisible(tester, find.widgetWithText(TextButton, 'Accept'));
    final update = requests.lastWhere((request) => request.method == 'PATCH');
    expect(update.url.path, '/api/v1/jobs/job-mine/applications/app-1');
    expect(jsonDecode(update.body), {'status': 'accepted'});
  });

  testWidgets('manage can close a job listing', (tester) async {
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      myJobs: [jobFixture(title: 'Closable role', id: 'job-close')],
    );
    await setAccount('Hirer');
    await pumpJobs(tester);

    await tapVisible(tester, find.text('Manage'));
    await tapVisible(tester, find.text('Close'));
    final update = requests.lastWhere((request) => request.method == 'PATCH');
    expect(update.url.path, '/api/v1/jobs/job-close');
    expect(jsonDecode(update.body), {'status': 'closed'});
    expect(find.text('Closed'), findsOneWidget);
  });

  testWidgets('project interest, save and proposal use the server', (
    tester,
  ) async {
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      projects: [projectFixture(title: 'Identity refresh', id: 'project-1')],
    );
    await setAccount('Freelancer');
    await pumpJobs(tester, projects: true);

    await tapVisible(tester, find.text('Identity refresh'));
    await tapVisible(tester, find.byKey(const ValueKey('details-interest')));
    expect(requests.last.url.path, '/api/v1/projects/project-1/interest');
    expect(find.text('Interested ✓'), findsOneWidget);

    await tapVisible(tester, find.byKey(const ValueKey('details-save')));
    expect(requests.last.url.path, '/api/v1/projects/project-1/save');

    await tapVisible(tester, find.byKey(const ValueKey('apply-now')));
    await tester.enterText(
      find.byKey(const ValueKey('application-message')),
      'I can deliver this in two weeks',
    );
    await tapVisible(tester, find.text('Send proposal'));
    final apply = requests.lastWhere(
      (request) => request.url.path == '/api/v1/projects/project-1/apply',
    );
    expect(jsonDecode(apply.body), {
      'proposal': 'I can deliver this in two weeks',
    });
  });

  testWidgets('a hirer accepts a project proposal from manage', (tester) async {
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      myProjects: [projectFixture(title: 'Mine project', id: 'project-mine')],
      projectApplications: [applicationFixture(id: 'papp-1')],
    );
    await setAccount('Hirer');
    await pumpJobs(tester);

    await tapVisible(tester, find.text('Manage'));
    await tapVisible(tester, find.text('My projects'));
    expect(find.text('Mine project'), findsOneWidget);

    await tapVisible(tester, find.text('Applications'));
    expect(find.text('Sara Mohamed'), findsOneWidget);
    await tapVisible(tester, find.widgetWithText(TextButton, 'Accept'));
    final update = requests.lastWhere((request) => request.method == 'PATCH');
    expect(
      update.url.path,
      '/api/v1/projects/project-mine/applications/papp-1',
    );
    expect(jsonDecode(update.body), {'status': 'accepted'});
  });

  testWidgets('saved opportunities sheet reads saved jobs and projects', (
    tester,
  ) async {
    installMockApi(
      savedJobs: [jobFixture(title: 'Saved job', id: 'job-saved')],
      savedProjects: [projectFixture(title: 'Saved project', id: 'p-saved')],
    );
    await setAccount('Freelancer');
    await pumpJobs(tester);

    await tapVisible(tester, find.byKey(const ValueKey('saved-opportunities')));
    expect(find.text('Saved job'), findsOneWidget);
    expect(find.text('Saved project'), findsOneWidget);
  });

  testWidgets('saved rows open details and can be unsaved', (tester) async {
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      savedJobs: [jobFixture(title: 'Saved job', id: 'job-saved')],
    );
    await setAccount('Freelancer');
    await pumpJobs(tester);

    await tapVisible(tester, find.byKey(const ValueKey('saved-opportunities')));
    await tapVisible(tester, find.text('Saved job'));
    expect(find.text('A design role'), findsOneWidget);
    await tapVisible(tester, find.text('Remove from saved'));

    expect(requests.last.url.path, '/api/v1/jobs/job-saved/save');
    await tester.pumpAndSettle();
    expect(find.text('Saved job'), findsNothing);
  });

  testWidgets('my applications lists jobs and projects and withdraws', (
    tester,
  ) async {
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      myJobApplications: [
        {
          'id': 'app-1',
          'jobId': 'job-1',
          'jobTitle': 'Brand role',
          'companyName': 'Nile Labs',
          'status': 'pending',
          'createdAt': '2026-12-20T00:00:00.000Z',
        },
      ],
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
    await setAccount('Freelancer');
    await pumpJobs(tester);

    await tapVisible(tester, find.byKey(const ValueKey('my-applications')));
    expect(find.text('Brand role'), findsOneWidget);
    expect(find.text('Brand sprint'), findsOneWidget);

    await tapVisible(tester, find.widgetWithText(TextButton, 'Withdraw').first);
    expect(requests.last.url.path, '/api/v1/jobs/job-1/apply/withdraw');
    expect(find.textContaining('Withdrawn'), findsOneWidget);

    await tapVisible(tester, find.widgetWithText(TextButton, 'Withdraw').first);
    expect(requests.last.url.path, '/api/v1/projects/project-1/apply/withdraw');
  });
}
