import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/data/api_client.dart';
import 'package:workfolio/data/checkout_launcher.dart';
import 'package:workfolio/data/payment_data.dart';
import 'package:workfolio/screens/hiring_screen.dart';
import 'package:workfolio/screens/opportunity_manage_screen.dart';
import 'package:workfolio/screens/payments_screen.dart';
import 'package:workfolio/screens/project_workspace_screen.dart';

import 'support/mock_api.dart';

void main() {
  Future<void> setAccount({
    String type = 'Freelancer',
    bool verified = false,
    String? organizationRole,
  }) async {
    SharedPreferences.setMockInitialValues({
      'account_type': type,
      'account_verified': verified,
      'profile_email': 'test@example.com',
    });
    await AccountStore.instance.initialize();
    AccountStore.instance.activeOrganizationId = null;
    AccountStore.instance.company = null;
    AccountStore.instance.organizations = const [];
    AccountStore.instance.platformRole = '';
    if (type == 'Company') {
      AccountStore.instance.companyTermsAccepted = true;
      AccountStore.instance.verificationFiles = const [
        'registration.pdf',
        'tax.pdf',
      ];
    }
    if (organizationRole != null) {
      AccountStore.instance.organizations = [
        AccountOrganization(
          id: 'org-1',
          name: 'Example Co',
          role: organizationRole,
        ),
      ];
      AccountStore.instance.company = AccountStore.instance.organizations.first;
      AccountStore.instance.activeOrganizationId = 'org-1';
    }
  }

  Future<void> pumpCenter(
    WidgetTester tester, {
    CheckoutLauncher? launcher,
  }) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: PaymentCenter(launcher: launcher)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  test(
    'payment amounts and commission are calculated in integer minor units',
    () {
      expect(parseEgpMinor('1000'), 100000);
      expect(parseEgpMinor('99.99'), 9999);
      expect(parseEgpMinor('1.001'), isNull);
      expect(parseEgpMinor('-1'), isNull);
      expect(parseEgpMinor('0'), isNull);
      expect(projectCommissionMinor(100000), 6000);
      expect(projectNetMinor(100000), 94000);
      expect(projectNetMinor(9999) + projectCommissionMinor(9999), 9999);
      expect(egp(2500000), 'EGP 25,000.00');
    },
  );

  test(
    'payment API covers config, summary, ledger, methods and payouts',
    () async {
      final requests = <http.Request>[];
      installMockApi(
        requests: requests,
        paymentConfig: const {
          'provider': 'stripe',
          'currency': 'EGP',
          'commissionBps': 600,
          'checkoutEnabled': true,
          'payoutMethodTypes': ['bank', 'wallet'],
        },
        paymentSummary: const {
          'currency': 'EGP',
          'commissionBps': 600,
          'earnings': {
            'creditedMinor': 300000,
            'reservedMinor': 50000,
            'paidOutMinor': 10000,
            'availableMinor': 240000,
          },
          'spending': {
            'fundedMinor': 1000000,
            'refundedMinor': 0,
            'heldMinor': 940000,
          },
          'platformFeeMinor': 60000,
        },
        paymentTransactions: [
          transactionFixture(
            id: 'tx-1',
            type: 'freelancer_credit',
            workspaceId: 'ws-1',
            workspaceTitle: 'Website redesign',
          ),
        ],
        payoutMethods: [payoutMethodFixture(id: 'method-1')],
        payouts: [payoutFixture(id: 'payout-1')],
        workspaces: [workspaceFixture(id: 'ws-1', paymentStatus: 'held')],
        workspaceTransactions: {
          'ws-1': [
            transactionFixture(
              id: 'tx-escrow',
              type: 'escrow_in',
              direction: 'out',
              amountMinor: 1000000,
              note: 'Escrow funded',
            ),
          ],
        },
        subscription: subscriptionFixture(
          status: 'active',
          active: true,
          plan: 'business_suite_pro',
          expiresAt: '2027-12-20T00:00:00.000Z',
          amountMinor: 2500000,
        ),
        myJobs: [jobFixture(id: 'job-1', title: 'Brand designer')],
      );

      final api = ApiClient.instance;
      expect((await api.paymentConfig())['commissionBps'], 600);
      final summary = await api.paymentSummary();
      expect(
        (summary['earnings'] as Map<String, dynamic>)['availableMinor'],
        240000,
      );
      final ledger = await api.paymentTransactions(limit: 20);
      expect(
        (ledger['items'] as List).single['workspaceTitle'],
        'Website redesign',
      );

      final methods = await api.payoutMethods();
      expect(methods.single['accountLast4'], '1234');
      final created = await api.createPayoutMethod({
        'type': 'bank',
        'accountNumber': '12345678',
        'accountName': 'Sara Mohamed',
        'bankName': 'Nile Bank',
        'label': 'Salary account',
      });
      expect(created['accountLast4'], '5678');
      await api.deletePayoutMethod('method-1');

      final payout = await api.requestPayout(
        methodId: created['id'] as String,
        amountMinor: 50000,
        note: 'Monthly',
      );
      expect(payout['amountMinor'], 50000);
      expect((await api.payouts()).first['id'], payout['id']);

      final workspacePayments = await api.workspacePayments('ws-1');
      expect(workspacePayments['paymentStatus'], 'held');
      expect(
        (workspacePayments['items'] as List).single['note'],
        'Escrow funded',
      );

      final subscription = await api.organizationSubscription('org-1');
      expect(subscription['active'], true);
      final subscriptionCheckout = await api.startSubscriptionCheckout('org-1');
      expect(subscriptionCheckout['checkoutUrl'], isNotEmpty);

      final sponsorCheckout = await api.sponsorJob('job-1');
      expect(sponsorCheckout['amountMinor'], 500000);

      expect(
        requests.map((request) => '${request.method} ${request.url.path}'),
        containsAll([
          'GET /api/v1/payments/config',
          'GET /api/v1/payments/summary',
          'GET /api/v1/payments/transactions',
          'GET /api/v1/payments/payout-methods',
          'POST /api/v1/payments/payout-methods',
          'DELETE /api/v1/payments/payout-methods/method-1',
          'GET /api/v1/payments/payouts',
          'POST /api/v1/payments/payouts',
          'GET /api/v1/workspaces/ws-1/payments',
          'GET /api/v1/organizations/org-1/subscription',
          'POST /api/v1/organizations/org-1/subscription/checkout',
          'POST /api/v1/jobs/job-1/sponsor',
        ]),
      );
      final payoutRequest = requests.firstWhere(
        (request) =>
            request.method == 'POST' &&
            request.url.path == '/api/v1/payments/payouts',
      );
      expect(jsonDecode(payoutRequest.body), {
        'methodId': created['id'],
        'amountMinor': 50000,
        'note': 'Monthly',
      });
    },
  );

  testWidgets('checkout dialog starts the server checkout and opens its URL', (
    tester,
  ) async {
    await setAccount(type: 'Hirer', verified: true);
    final requests = <http.Request>[];
    String? opened;
    installMockApi(
      requests: requests,
      workspaces: [workspaceFixture(id: 'ws-1')],
      checkoutUrl: 'https://checkout.example.test/escrow',
    );
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: PaymentCheckoutDialog(
          quote: projectQuote(
            workspaceId: 'ws-1',
            title: 'Website redesign',
            recipient: 'Sara Mohamed',
            amountMinor: 1000000,
          ),
          launcher: (url) {
            opened = url;
            return true;
          },
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('confirm-checkout')));
    await tester.pumpAndSettle();

    expect(opened, 'https://checkout.example.test/escrow');
    final checkout = requests.firstWhere(
      (request) => request.url.path == '/api/v1/payments/checkout',
    );
    expect(jsonDecode(checkout.body), {'workspaceId': 'ws-1'});
    expect(
      find.text(
        'Checkout opened in a new tab. Finish the payment with the provider.',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'checkout keeps the link visible when the platform cannot open it',
    (tester) async {
      await setAccount(type: 'Hirer', verified: true);
      installMockApi(
        workspaces: [workspaceFixture(id: 'ws-1')],
        checkoutUrl: 'https://checkout.example.test/escrow',
      );
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          home: PaymentCheckoutDialog(
            quote: projectQuote(
              workspaceId: 'ws-1',
              title: 'Website redesign',
              recipient: 'Sara Mohamed',
            ),
            launcher: (_) => false,
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('confirm-checkout')));
      await tester.pumpAndSettle();

      expect(find.text('https://checkout.example.test/escrow'), findsOneWidget);
      expect(find.byKey(const ValueKey('open-checkout-again')), findsOneWidget);
    },
  );

  testWidgets('company checkout posts to the organization subscription', (
    tester,
  ) async {
    await setAccount(
      type: 'Company',
      verified: true,
      organizationRole: 'owner',
    );
    final requests = <http.Request>[];
    String? opened;
    installMockApi(requests: requests);
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: PaymentCheckoutDialog(
          quote: companyQuote(organizationId: 'org-1'),
          launcher: (url) {
            opened = url;
            return true;
          },
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('confirm-checkout')));
    await tester.pumpAndSettle();

    expect(opened, isNotNull);
    expect(
      requests.any(
        (request) =>
            request.method == 'POST' &&
            request.url.path ==
                '/api/v1/organizations/org-1/subscription/checkout',
      ),
      isTrue,
    );
  });

  testWidgets('subscription checkout is never offered to non-company roles', (
    tester,
  ) async {
    await setAccount(type: 'Hirer', verified: true);
    installMockApi();
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: PaymentCheckoutDialog(
          quote: companyQuote(organizationId: 'org-1'),
          launcher: (_) => true,
        ),
      ),
    );
    expect(
      find.text('Only company accounts can subscribe to Business Suite Pro.'),
      findsOneWidget,
    );
    final button = tester.widget<FilledButton>(
      find.byKey(const ValueKey('confirm-checkout')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('sponsoring a job from the management page starts checkout', (
    tester,
  ) async {
    await setAccount(type: 'Hirer', verified: true);
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      myJobs: [
        jobFixture(
          id: 'job-1',
          title: 'Brand designer',
          sponsored: true,
          sponsoredUntil: '2027-01-19T00:00:00.000Z',
        ),
      ],
    );
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: OpportunityManagePage())),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Sponsored until'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('sponsor-job-1')));
    await tester.tap(find.byKey(const ValueKey('sponsor-job-1')));
    await tester.pumpAndSettle();

    expect(
      requests.any(
        (request) =>
            request.method == 'POST' &&
            request.url.path == '/api/v1/jobs/job-1/sponsor',
      ),
      isTrue,
    );
  });

  testWidgets('freelancer payment center shows earnings and payout actions', (
    tester,
  ) async {
    await setAccount(type: 'Freelancer', verified: true);
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      paymentSummary: const {
        'currency': 'EGP',
        'commissionBps': 600,
        'earnings': {
          'creditedMinor': 300000,
          'reservedMinor': 50000,
          'paidOutMinor': 0,
          'availableMinor': 250000,
        },
        'spending': {'fundedMinor': 0, 'refundedMinor': 0, 'heldMinor': 0},
        'platformFeeMinor': 0,
      },
      payoutMethods: [payoutMethodFixture(id: 'method-1')],
      payouts: [payoutFixture(id: 'payout-1')],
      paymentTransactions: [
        transactionFixture(id: 'tx-1', note: 'Brand project payout'),
      ],
    );
    await pumpCenter(tester);

    expect(find.text('Earnings overview'), findsOneWidget);
    expect(find.text('Payout methods'), findsOneWidget);
    expect(find.text('Payout requests'), findsOneWidget);
    expect(find.textContaining('Brand project payout'), findsOneWidget);
    expect(find.text('Business Suite Pro'), findsNothing);
    expect(find.text('Sponsored job advertisements'), findsNothing);

    await tester.ensureVisible(find.byKey(const ValueKey('add-payout-method')));
    await tester.tap(find.byKey(const ValueKey('add-payout-method')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('method-account-number')),
      '12345678',
    );
    await tester.tap(find.byKey(const ValueKey('save-payout-method')));
    await tester.pumpAndSettle();

    final methodPost = requests.firstWhere(
      (request) =>
          request.method == 'POST' &&
          request.url.path == '/api/v1/payments/payout-methods',
    );
    expect(jsonDecode(methodPost.body)['accountNumber'], '12345678');

    await tester.ensureVisible(find.byKey(const ValueKey('request-payout')));
    await tester.tap(find.byKey(const ValueKey('request-payout')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('payout-amount')), '100');
    await tester.tap(find.byKey(const ValueKey('submit-payout')));
    await tester.pumpAndSettle();

    final payoutPost = requests.firstWhere(
      (request) =>
          request.method == 'POST' &&
          request.url.path == '/api/v1/payments/payouts',
    );
    expect(jsonDecode(payoutPost.body)['amountMinor'], 10000);
  });

  testWidgets('company payment center is server-driven and hides payouts', (
    tester,
  ) async {
    await setAccount(
      type: 'Company',
      verified: true,
      organizationRole: 'owner',
    );
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      subscription: subscriptionFixture(
        status: 'active',
        active: true,
        plan: 'business_suite_pro',
        expiresAt: '2027-12-20T00:00:00.000Z',
        amountMinor: 2500000,
      ),
    );
    await pumpCenter(tester);

    expect(find.text('Business Suite Pro'), findsOneWidget);
    expect(find.textContaining('Active until'), findsOneWidget);
    expect(find.text('Payout methods'), findsNothing);
    expect(find.text('Payout requests'), findsNothing);
    final button = tester.widget<FilledButton>(
      find.byKey(const ValueKey('subscription-checkout')),
    );
    expect(button.onPressed, isNull);
    expect(
      requests.any(
        (request) =>
            request.url.path == '/api/v1/organizations/org-1/subscription',
      ),
      isTrue,
    );
  });

  testWidgets('company member sees the subscription state, not the checkout', (
    tester,
  ) async {
    await setAccount(
      type: 'Company',
      verified: true,
      organizationRole: 'member',
    );
    installMockApi(subscription: subscriptionFixture(status: 'none'));
    await pumpCenter(tester);

    expect(find.text('Not subscribed'), findsOneWidget);
    expect(find.byKey(const ValueKey('subscription-checkout')), findsNothing);
    expect(
      find.text('Only company owners and admins can manage the subscription.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'company owner starts the subscription checkout from the center',
    (tester) async {
      await setAccount(
        type: 'Company',
        verified: true,
        organizationRole: 'owner',
      );
      final requests = <http.Request>[];
      String? opened;
      installMockApi(
        requests: requests,
        subscription: subscriptionFixture(status: 'none'),
      );
      await pumpCenter(
        tester,
        launcher: (url) {
          opened = url;
          return true;
        },
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey('subscription-checkout')),
      );
      await tester.tap(find.byKey(const ValueKey('subscription-checkout')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm-checkout')));
      await tester.pumpAndSettle();

      expect(opened, isNotNull);
      expect(
        requests.any(
          (request) =>
              request.method == 'POST' &&
              request.url.path ==
                  '/api/v1/organizations/org-1/subscription/checkout',
        ),
        isTrue,
      );
    },
  );

  testWidgets('hirer payment center offers sponsorship and no payouts', (
    tester,
  ) async {
    await setAccount(type: 'Hirer', verified: true);
    installMockApi();
    await pumpCenter(tester);

    expect(find.text('Sponsored job advertisements'), findsOneWidget);
    expect(find.byKey(const ValueKey('sponsor-jobs')), findsOneWidget);
    expect(find.text('Payout methods'), findsNothing);
    expect(find.text('Payout requests'), findsNothing);
    expect(find.text('Business Suite Pro'), findsNothing);
  });

  testWidgets('hiring screen sponsored entry starts a job sponsorship', (
    tester,
  ) async {
    await setAccount(type: 'Hirer', verified: true);
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      myJobs: [jobFixture(id: 'job-1', title: 'Brand designer')],
    );
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HiringPage(onChoose: (_) {})),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('hiring-sponsor-job')));
    await tester.pumpAndSettle();
    expect(find.text('Sponsor a job'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sponsor-job-job-1')));
    await tester.pumpAndSettle();

    expect(
      requests.any(
        (request) =>
            request.method == 'POST' &&
            request.url.path == '/api/v1/jobs/job-1/sponsor',
      ),
      isTrue,
    );
  });

  testWidgets('workspace Payments tab shows receipts from the server', (
    tester,
  ) async {
    await setAccount(type: 'Freelancer', verified: true);
    installMockApi(
      workspaces: [
        workspaceFixture(
          id: 'ws-1',
          title: 'Website redesign',
          paymentStatus: 'held',
          viewerRole: 'freelancer',
        ),
      ],
      workspaceTransactions: {
        'ws-1': [
          transactionFixture(
            id: 'tx-escrow',
            type: 'escrow_in',
            direction: 'out',
            amountMinor: 1000000,
            note: 'Escrow funded',
          ),
          transactionFixture(
            id: 'tx-credit',
            type: 'freelancer_credit',
            direction: 'in',
            amountMinor: 940000,
            note: 'Final release',
          ),
        ],
      },
    );
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ProjectWorkspacePage())),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Payments'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Payments'));
    await tester.pumpAndSettle();

    expect(find.text('Escrow funded'), findsOneWidget);
    expect(find.text('Final release'), findsOneWidget);
    expect(find.text('Payments arrive in Phase 4'), findsNothing);
    expect(find.text('No receipts yet.'), findsNothing);
  });

  testWidgets('transaction history loads the next page with its cursor', (
    tester,
  ) async {
    await setAccount(type: 'Freelancer', verified: true);
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      transactionPageSize: 1,
      paymentTransactions: [
        transactionFixture(id: 'tx-1', type: 'escrow_in'),
        transactionFixture(id: 'tx-2', type: 'payout'),
      ],
    );
    await pumpCenter(tester);

    expect(find.text('escrow_in'), findsOneWidget);
    expect(find.text('payout'), findsNothing);
    await tester.ensureVisible(
      find.byKey(const ValueKey('load-more-transactions')),
    );
    await tester.tap(find.byKey(const ValueKey('load-more-transactions')));
    await tester.pumpAndSettle();

    expect(find.text('payout'), findsOneWidget);
    final page = requests.lastWhere(
      (request) => request.url.path == '/api/v1/payments/transactions',
    );
    expect(page.url.queryParameters['cursor'], '1');
  });
}
