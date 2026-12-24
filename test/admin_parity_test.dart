import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/data/api_client.dart';
import 'package:workfolio/data/business_suite.dart';
import 'package:workfolio/screens/admin_screen.dart';
import 'package:workfolio/screens/consultations_screen.dart';
import 'package:workfolio/widgets/common.dart';
import 'package:workfolio/widgets/navigation.dart';

import 'support/mock_api.dart';

Future<void> _signInAs({bool admin = true}) => AccountStore.instance.applyMe({
  'user': {
    'id': admin ? 'user-admin' : 'user-regular',
    'name': admin ? 'Platform Admin' : 'Regular User',
    'role': admin ? 'admin' : 'user',
    'accountType': 'freelancer',
  },
});

http.Response _forbidden() => http.Response(
  jsonEncode({
    'error': {'code': 'forbidden', 'message': 'Admin access required'},
  }),
  403,
  headers: {'content-type': 'application/json'},
);

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AccountStore.instance.clearLocalData();
    await ApiClient.instance.restoreSession();
  });

  group('admin access', () {
    test('only the platform admin role gets the admin section', () {
      AccountRolePolicy policyFor(AccountRole role) => AccountRolePolicy(
        role: role,
        verified: true,
        companyTermsAccepted: true,
        individualTermsAccepted: true,
        privacyPolicyAccepted: true,
        companySubscriptionActive: true,
        companyAccessStage: CompanyAccessStage.active,
      );

      expect(
        policyFor(AccountRole.platformAdmin).allowedSections,
        contains(Section.admin),
      );
      for (final role in [
        AccountRole.company,
        AccountRole.hirer,
        AccountRole.freelancer,
      ]) {
        expect(
          policyFor(role).allowedSections,
          isNot(contains(Section.admin)),
          reason: '$role must not see the admin section',
        );
      }
    });

    testWidgets('the shell navigation shows Admin only for platform admins', (
      tester,
    ) async {
      await _signInAs();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TopBar(
              compact: false,
              current: Section.feed,
              onSelect: (_) {},
              search: TextEditingController(),
            ),
          ),
        ),
      );
      expect(find.text('Admin'), findsOneWidget);

      await _signInAs(admin: false);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TopBar(
              compact: false,
              current: Section.feed,
              onSelect: (_) {},
              search: TextEditingController(),
            ),
          ),
        ),
      );
      expect(find.text('Admin'), findsNothing);
    });

    testWidgets('non-admins see the guard instead of admin data', (
      tester,
    ) async {
      final requests = <http.Request>[];
      installMockApi(requests: requests);
      await _signInAs(admin: false);

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: AdminPage())),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('admin-access-denied')), findsOneWidget);
      expect(find.textContaining('Admin access required'), findsOneWidget);
      expect(requests, isEmpty);
    });

    testWidgets('a server 403 is surfaced in the queue', (tester) async {
      installMockApi(
        handler: (request) {
          if (request.url.path.startsWith('/api/v1/admin/')) {
            return Future.value(_forbidden());
          }
          return null;
        },
      );
      await _signInAs();

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: AdminPage())),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Admin access required (403)'),
        findsOneWidget,
      );
    });
  });

  group('admin API client', () {
    test('verification review matches the server route and body', () async {
      final requests = <http.Request>[];
      installMockApi(
        requests: requests,
        adminVerifications: [verificationAdminFixture()],
      );

      final queue = await ApiClient.instance.adminVerifications(
        status: 'pending',
      );
      expect(queue.single['subjectName'], 'Sara Mohamed');

      await ApiClient.instance.adminReviewVerification(
        'verification-1',
        status: 'approved',
        note: 'Documents are clear',
      );

      expect(requests.first.url.path, '/api/v1/admin/verification');
      expect(requests.first.url.queryParameters, {'status': 'pending'});
      expect(requests.last.method, 'PATCH');
      expect(
        requests.last.url.path,
        '/api/v1/admin/verification/verification-1',
      );
      expect(jsonDecode(requests.last.body), {
        'status': 'approved',
        'note': 'Documents are clear',
      });
    });

    test(
      'report, feedback, moderation and payout actions match routes',
      () async {
        final requests = <http.Request>[];
        installMockApi(
          requests: requests,
          adminReports: [
            adminReportFixture(),
            adminReportFixture(id: 'report-2'),
          ],
          adminFeedback: [adminFeedbackFixture()],
          adminPayouts: [payoutFixture(userName: 'Sara Mohamed')],
        );

        await ApiClient.instance.adminReports(status: 'open');
        await ApiClient.instance.adminResolveReport(
          'report-1',
          status: 'reviewed',
          action: 'takedown',
          note: 'Abusive post',
        );
        await ApiClient.instance.adminResolveReport(
          'report-2',
          status: 'reviewed',
          action: 'ban_user',
          note: 'Repeat abuse',
          expiresInDays: 30,
        );
        await ApiClient.instance.adminTriageFeedback(
          'feedback-1',
          status: 'resolved',
          note: 'Fixed in the next release',
        );
        await ApiClient.instance.adminModerateUser(
          'user-sara',
          action: 'ban',
          reason: 'Harassment',
          expiresInDays: 7,
        );
        await ApiClient.instance.adminPayouts(status: 'pending');
        await ApiClient.instance.adminProcessPayout(
          'payout-1',
          status: 'paid',
          note: 'Bank transfer sent',
        );

        expect(requests.map((r) => '${r.method} ${r.url.path}'), [
          'GET /api/v1/admin/reports',
          'PATCH /api/v1/admin/reports/report-1',
          'PATCH /api/v1/admin/reports/report-2',
          'PATCH /api/v1/admin/feedback/feedback-1',
          'PATCH /api/v1/admin/users/user-sara/moderation',
          'GET /api/v1/admin/payouts',
          'PATCH /api/v1/admin/payouts/payout-1',
        ]);
        expect(jsonDecode(requests[1].body), {
          'status': 'reviewed',
          'action': 'takedown',
          'note': 'Abusive post',
        });
        expect(jsonDecode(requests[2].body), {
          'status': 'reviewed',
          'action': 'ban_user',
          'note': 'Repeat abuse',
          'expiresInDays': 30,
        });
        expect(jsonDecode(requests[3].body), {
          'status': 'resolved',
          'note': 'Fixed in the next release',
        });
        expect(jsonDecode(requests[4].body), {
          'action': 'ban',
          'reason': 'Harassment',
          'expiresInDays': 7,
        });
        expect(jsonDecode(requests[6].body), {
          'status': 'paid',
          'note': 'Bank transfer sent',
        });
      },
    );

    test('dispute and safety alert actions match routes', () async {
      final requests = <http.Request>[];
      installMockApi(
        requests: requests,
        adminDisputes: [disputeFixture(id: 'dispute-1', workspaceId: 'ws-1')],
        adminSafetyAlerts: [safetyAlertFixture()],
        safetyAlertMessages: {
          'alert-1': [
            messageFixture(id: 'message-1', body: 'Call me at 01012345678'),
          ],
        },
        adminConsultations: [consultationFixture(id: 'consultation-1')],
      );

      await ApiClient.instance.adminDisputes(status: 'open');
      await ApiClient.instance.adminDispute('dispute-1');
      await ApiClient.instance.adminResolveDispute(
        'dispute-1',
        outcome: 'partial',
        releaseMinor: 600000,
        refundMinor: 400000,
        note: 'Split agreed',
      );
      await ApiClient.instance.adminSafetyAlerts(status: 'open');
      final messages = await ApiClient.instance.adminSafetyAlertMessages(
        'alert-1',
      );
      await ApiClient.instance.adminResolveSafetyAlert('alert-1', 'dismissed');
      await ApiClient.instance.adminConsultations(status: 'pending');
      await ApiClient.instance.answerConsultation(
        'consultation-1',
        'Price by scope, not hours.',
      );

      expect(messages.single['body'], 'Call me at 01012345678');
      expect(requests.map((r) => '${r.method} ${r.url.path}'), [
        'GET /api/v1/admin/disputes',
        'GET /api/v1/admin/disputes/dispute-1',
        'PATCH /api/v1/admin/disputes/dispute-1',
        'GET /api/v1/admin/safety-alerts',
        'GET /api/v1/admin/safety-alerts/alert-1/messages',
        'PATCH /api/v1/admin/safety-alerts/alert-1',
        'GET /api/v1/admin/consultations',
        'PATCH /api/v1/admin/consultations/consultation-1',
      ]);
      expect(jsonDecode(requests[2].body), {
        'outcome': 'partial',
        'releaseMinor': 600000,
        'refundMinor': 400000,
        'note': 'Split agreed',
      });
      expect(jsonDecode(requests[5].body), {'status': 'dismissed'});
      expect(jsonDecode(requests[7].body), {
        'response': 'Price by scope, not hours.',
      });
    });
  });

  group('admin queues', () {
    testWidgets('verification approve sends the note and refreshes the list', (
      tester,
    ) async {
      final requests = <http.Request>[];
      installMockApi(
        requests: requests,
        adminVerifications: [
          verificationAdminFixture(idPhotoUrl: 'https://files.example.test/id'),
        ],
      );
      await _signInAs();

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: AdminVerificationQueue())),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sara Mohamed'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('verification-open-verification-1')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Copy signed link'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('verification-note')),
        'ID matches the selfie',
      );
      await tester.tap(find.byKey(const ValueKey('verification-approve')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('admin-confirm-action')));
      await tester.pumpAndSettle();

      final review = requests.lastWhere(
        (request) => request.url.path.startsWith('/api/v1/admin/verification/'),
      );
      expect(jsonDecode(review.body), {
        'status': 'approved',
        'note': 'ID matches the selfie',
      });
      expect(
        find.descendant(
          of: find.byType(CardBox),
          matching: find.text('Approved'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('verification reject records the note', (tester) async {
      final requests = <http.Request>[];
      installMockApi(
        requests: requests,
        adminVerifications: [verificationAdminFixture()],
      );
      await _signInAs();

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: AdminVerificationQueue())),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('verification-open-verification-1')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('verification-note')),
        'The selfie is blurry',
      );
      await tester.tap(find.byKey(const ValueKey('verification-reject')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('admin-confirm-action')));
      await tester.pumpAndSettle();

      final review = requests.lastWhere(
        (request) => request.url.path.startsWith('/api/v1/admin/verification/'),
      );
      expect(jsonDecode(review.body), {
        'status': 'rejected',
        'note': 'The selfie is blurry',
      });
    });

    testWidgets('report ban requires the action, duration and confirmation', (
      tester,
    ) async {
      final requests = <http.Request>[];
      installMockApi(requests: requests, adminReports: [adminReportFixture()]);
      await _signInAs();

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: AdminReportsQueue())),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('report-open-report-1')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('report-action')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ban author').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('report-note')),
        'Repeat harassment',
      );
      await tester.enterText(
        find.byKey(const ValueKey('report-expires')),
        '30',
      );
      await tester.tap(find.byKey(const ValueKey('report-confirm')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Ban the reported author?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('admin-confirm-action')));
      await tester.pumpAndSettle();

      final resolve = requests.lastWhere(
        (request) => request.url.path == '/api/v1/admin/reports/report-1',
      );
      expect(jsonDecode(resolve.body), {
        'status': 'reviewed',
        'action': 'ban_user',
        'note': 'Repeat harassment',
        'expiresInDays': 30,
      });
    });

    testWidgets('dispute resolution records a partial split', (tester) async {
      final requests = <http.Request>[];
      installMockApi(
        requests: requests,
        adminDisputes: [disputeFixture(id: 'dispute-1', workspaceId: 'ws-1')],
      );
      await _signInAs();

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: AdminDisputesQueue())),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('dispute-open-dispute-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('dispute-resolve')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('dispute-outcome')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Partial split').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('dispute-release')),
        '6000',
      );
      await tester.enterText(
        find.byKey(const ValueKey('dispute-refund')),
        '4000',
      );
      await tester.enterText(
        find.byKey(const ValueKey('dispute-note')),
        'Work delivered in part',
      );
      await tester.tap(find.byKey(const ValueKey('dispute-confirm')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('admin-confirm-action')));
      await tester.pumpAndSettle();

      final resolve = requests.lastWhere(
        (request) => request.url.path == '/api/v1/admin/disputes/dispute-1',
      );
      expect(jsonDecode(resolve.body), {
        'outcome': 'partial',
        'releaseMinor': 600000,
        'refundMinor': 400000,
        'note': 'Work delivered in part',
      });
    });

    testWidgets('payout processing approves a pending request', (tester) async {
      final requests = <http.Request>[];
      installMockApi(
        requests: requests,
        adminPayouts: [payoutFixture(id: 'payout-1', userName: 'Sara Mohamed')],
      );
      await _signInAs();

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: AdminPayoutsQueue())),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sara Mohamed'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('payout-open-payout-1')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('payout-note')),
        'Verified bank details',
      );
      await tester.tap(find.byKey(const ValueKey('payout-confirm')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('admin-confirm-action')));
      await tester.pumpAndSettle();

      final process = requests.lastWhere(
        (request) => request.url.path == '/api/v1/admin/payouts/payout-1',
      );
      expect(jsonDecode(process.body), {
        'status': 'approved',
        'note': 'Verified bank details',
      });
      expect(
        find.descendant(
          of: find.byType(CardBox),
          matching: find.text('Approved'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('chat alert inspection is scoped and resolve is recorded', (
      tester,
    ) async {
      final requests = <http.Request>[];
      installMockApi(
        requests: requests,
        adminSafetyAlerts: [safetyAlertFixture()],
        safetyAlertMessages: {
          'alert-1': [
            messageFixture(id: 'message-1', body: 'Call me at 01012345678'),
            messageFixture(id: 'message-2', body: 'Unrelated private message'),
          ],
        },
      );
      await _signInAs();

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: AdminSafetyAlertsQueue())),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('alert-inspect-alert-1')));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('recorded in the moderation audit log'),
        findsOneWidget,
      );
      expect(find.text('Call me at 01012345678'), findsOneWidget);
      expect(find.text('Unrelated private message'), findsOneWidget);
      expect(
        requests.where(
          (request) =>
              request.url.path ==
              '/api/v1/admin/safety-alerts/alert-1/messages',
        ),
        hasLength(1),
      );
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('alert-resolve-alert-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('alert-status-dismissed')));
      await tester.tap(find.byKey(const ValueKey('alert-confirm')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('admin-confirm-action')));
      await tester.pumpAndSettle();

      final resolve = requests.lastWhere(
        (request) =>
            request.url.path == '/api/v1/admin/safety-alerts/alert-1' &&
            request.method == 'PATCH',
      );
      expect(jsonDecode(resolve.body), {'status': 'dismissed'});
    });

    testWidgets('every admin queue renders its server fixture', (tester) async {
      installMockApi(
        adminVerifications: [verificationAdminFixture()],
        adminReports: [adminReportFixture()],
        adminFeedback: [adminFeedbackFixture()],
        adminDisputes: [disputeFixture(id: 'dispute-1', workspaceId: 'ws-1')],
        adminPayouts: [payoutFixture(userName: 'Payout Person')],
        adminSafetyAlerts: [safetyAlertFixture()],
        adminConsultations: [consultationFixture()],
      );
      await _signInAs();
      await tester.binding.setSurfaceSize(const Size(1200, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: AdminPage())),
      );
      await tester.pumpAndSettle();
      expect(find.text('Sara Mohamed'), findsOneWidget);

      Future<void> open(String queue) async {
        final chip = find.byKey(ValueKey('admin-queue-$queue'));
        await tester.ensureVisible(chip);
        await tester.tap(chip);
        await tester.pumpAndSettle();
      }

      await open('reports');
      expect(find.text('Harassment'), findsOneWidget);
      await open('feedback');
      expect(find.text('Upload fails'), findsOneWidget);
      await open('disputes');
      expect(find.text('Website redesign'), findsOneWidget);
      await open('payouts');
      expect(find.text('Payout Person'), findsOneWidget);
      await open('safety');
      expect(
        find.textContaining('Call me at +20 101 234 5678'),
        findsOneWidget,
      );
      await open('consultations');
      expect(find.text('How do I price a logo?'), findsOneWidget);
      await open('users');
      expect(find.text('Ban, suspend or unban a user'), findsOneWidget);
    });
  });

  testWidgets('the consultations admin toggle stays admin-only', (
    tester,
  ) async {
    installMockApi();
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await _signInAs(admin: false);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ConsultationsPage())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Team dashboard'), findsNothing);

    await _signInAs();
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ConsultationsPage())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Team dashboard'), findsOneWidget);
  });
}
