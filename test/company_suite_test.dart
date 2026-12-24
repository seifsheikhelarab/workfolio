import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/data/business_suite.dart';
import 'package:workfolio/main.dart';
import 'package:workfolio/screens/company_terms_screen.dart';
import 'package:workfolio/screens/company_business_dashboard.dart';
import 'package:workfolio/screens/complete_profile_screen.dart';
import 'package:workfolio/screens/jobs_screen.dart';
import 'package:workfolio/screens/payments_screen.dart';
import 'package:workfolio/widgets/navigation.dart';

import 'support/mock_api.dart';

const companyEmail = 'business@example.com';

Future<void> registerCompany({
  bool terms = true,
  List<String> documents = const ['registration.pdf', 'tax.pdf'],
}) async {
  SharedPreferences.setMockInitialValues({});
  await AccountStore.instance.initialize();
  await AccountStore.instance.register(
    type: 'Company',
    fullName: 'Example Company',
    categories: [],
    hirerOptions: '',
    businessName: 'Example Company',
    registrationNumber: '123',
    documents: documents,
    acceptedCompanyTerms: terms,
    email: companyEmail,
  );
}

Future<void> approveCompany() =>
    AccountStore.instance.applyCompanyReviewFromBackend(
      companyAccountEmail: companyEmail,
      approved: true,
    );
void confirmCompany() =>
    AccountStore.instance.applyConfirmedCompanySubscription(
      companyAccountEmail: companyEmail,
      expiresAt: DateTime.now().add(const Duration(days: 365)),
    );

void main() {
  setUp(() {
    installMockApi(
      freelancers: [
        {
          'user': {'id': 'user-mariam', 'name': 'Mariam Hassan'},
          'profile': {'headline': 'UI/UX Designer'},
        },
        {
          'user': {'id': 'user-omar', 'name': 'Omar Samir'},
          'profile': {'headline': 'Brand Designer'},
        },
      ],
      me: {
        'user': {
          'id': 'user-company',
          'name': 'Example Company',
          'email': companyEmail,
          'accountType': 'company',
          'role': 'user',
        },
        'profile': {'verificationStatus': 'pending'},
        'organizations': [
          {
            'id': 'org-1',
            'name': 'Example Company',
            'slug': 'example-company',
            'role': 'owner',
            'legalName': 'Example Company LLC',
            'verificationStatus': 'pending',
            'subscription': {
              'status': 'none',
              'active': false,
              'plan': null,
              'startsAt': null,
              'expiresAt': null,
              'amountMinor': null,
            },
          },
        ],
        'company': {
          'id': 'org-1',
          'name': 'Example Company',
          'slug': 'example-company',
          'role': 'owner',
          'legalName': 'Example Company LLC',
          'verificationStatus': 'pending',
          'subscription': {
            'status': 'none',
            'active': false,
            'plan': null,
            'startsAt': null,
            'expiresAt': null,
            'amountMinor': null,
          },
        },
        'activeOrganizationId': 'org-1',
      },
    );
  });

  test(
    'company gates require documents, terms, approval and actual confirmation in order',
    () async {
      final account = AccountStore.instance;
      await registerCompany(terms: false);
      expect(
        account.companyAccessStage,
        CompanyAccessStage.applicationRequired,
      );
      await registerCompany(documents: ['only.pdf']);
      expect(
        account.companyAccessStage,
        CompanyAccessStage.applicationRequired,
      );
      await registerCompany();
      expect(account.companyAccessStage, CompanyAccessStage.underReview);
      expect(account.canEnterAccount, isFalse);
      confirmCompany();
      expect(account.companySubscriptionActive, isFalse);
      await approveCompany();
      expect(account.companyAccessStage, CompanyAccessStage.paymentRequired);
      expect(account.canPublishSocialPosts, isFalse);
      expect(account.canEnterAccount, isFalse);
      account.applyConfirmedCompanySubscription(
        companyAccountEmail: 'other@example.com',
        expiresAt: DateTime.now().add(const Duration(days: 365)),
      );
      expect(account.canEnterAccount, isFalse);
      confirmCompany();
      expect(account.canEnterAccount, isTrue);
      expect(account.companyAccessStage, CompanyAccessStage.active);
      expect(account.canPublishOpportunities, isTrue);
      account.applyConfirmedCompanySubscription(
        companyAccountEmail: companyEmail,
        expiresAt: DateTime.now().subtract(const Duration(days: 1)),
      );
      expect(account.canEnterAccount, isFalse);
      expect(account.companyAccessStage, CompanyAccessStage.paymentRequired);
      expect(companyQuote().amountMinor, 2500000);
    },
  );

  testWidgets(
    'the composer shows the weekly quota from the server and blocks at zero',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'account_type': 'Hirer',
        'account_verified': true,
        'profile_email': 'hirer@example.com',
        'profile_name': 'Free recruiter',
      });
      await AccountStore.instance.initialize();
      installMockApi(
        opportunityQuota: {
          'limit': freeRecruiterWeeklyOfferLimit,
          'used': freeRecruiterWeeklyOfferLimit,
          'remainingWeeklyOffers': 0,
        },
      );
      tester.view.physicalSize = const Size(1200, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: JobsPage())),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('post-opportunity')));
      await tester.pumpAndSettle();

      expect(
        find.text('Your weekly offer limit has been reached.'),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const ValueKey('opportunity-price')),
        '500',
      );
      await tester.pump();
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const ValueKey('publish-opportunity')),
            )
            .onPressed,
        isNull,
      );
    },
  );

  testWidgets(
    'company profile switches fields, requires legal documents, then English terms',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var counter = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CompleteProfileScreen(
                      fullName: 'Representative',
                      email: companyEmail,
                      pickCompanyDocuments: () async => [
                        'sample-${++counter}.pdf',
                      ],
                    ),
                  ),
                ),
                child: const Text('Start'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Start'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final accountType = find.byType(DropdownButtonFormField<String>);
      await tester.ensureVisible(accountType);
      await tester.tap(accountType);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Company').last);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Professional title'), findsNothing);
      expect(find.text('Company industry'), findsOneWidget);
      expect(find.text('Legal documentation'), findsOneWidget);
      final continueButton = find.ancestor(
        of: find.text('Continue to terms & conditions'),
        matching: find.byWidgetPredicate((w) => w is FilledButton),
      );
      expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);
      Future<void> enter(String label, String value) async {
        final finder = find
            .ancestor(of: find.text(label), matching: find.byType(TextField))
            .first;
        await tester.ensureVisible(finder);
        await tester.enterText(finder, value);
        await tester.pump();
      }

      await enter('Phone number', '01012345678');
      final location = find.byKey(const ValueKey('choose-Location'));
      await tester.ensureVisible(location);
      await tester.tap(location);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.enterText(find.byType(TextField).last, 'Cairo');
      await tester.pump();
      await tester.tap(find.text('Cairo').last);
      await tester.pump(const Duration(milliseconds: 400));
      await enter('Legal company name', 'Example Company');
      await enter('Company registration number', '123456');
      await enter('Official business email', companyEmail);
      await enter('Company industry', 'Technology');
      await enter('About the company', 'We build professional products.');
      final docs = find.text('Select legal documents');
      await tester.ensureVisible(docs.first);
      await tester.tap(docs.first);
      await tester.pump();
      expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);
      await tester.ensureVisible(docs.last);
      await tester.tap(docs.last);
      await tester.pump();
      await tester.ensureVisible(continueButton);
      await tester.tap(continueButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(CompanyTermsScreen), findsOneWidget);
      expect(
        find.text('Company Terms & Conditions · EGP 25,000 / year'),
        findsOneWidget,
      );
      final submit = find.byKey(const ValueKey('submit-company-terms'));
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      final check = find.byKey(const ValueKey('accept-company-terms'));
      await tester.ensureVisible(check);
      await tester.tap(check);
      await tester.pump();
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        AccountStore.instance.companyAccessStage,
        CompanyAccessStage.underReview,
      );
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getString('company_terms_version'),
        businessSuiteTermsVersion,
      );
      expect(prefs.getStringList('verification_files')!.length, 2);
      expect(prefs.getString('profile_name'), 'Example Company');
    },
  );

  testWidgets(
    'company cannot enter account before payment, review opens checkout, confirmed subscription unlocks dashboard',
    (tester) async {
      await registerCompany();
      tester.view.physicalSize = const Size(1200, 950);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          home: WorkfolioHome(
            textScale: 1,
            language: 'English',
            onLanguageChanged: (_) {},
            onTextScaleChanged: (_) {},
            darkMode: false,
            onDarkModeChanged: (_) {},
          ),
        ),
      );
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), companyEmail);
      await tester.enterText(fields.at(1), 'password123');
      await tester.ensureVisible(find.text('Sign in'));
      await tester.tap(find.text('Sign in'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Account under review'), findsOneWidget);
      expect(find.byType(TopBar), findsNothing);
      await approveCompany();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(PaymentCheckoutDialog), findsOneWidget);
      expect(find.text('EGP 25,000.00'), findsOneWidget);
      expect(find.byType(TopBar), findsNothing);
      confirmCompany();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(PaymentCheckoutDialog), findsNothing);
      expect(find.byType(CompanyBusinessDashboard), findsOneWidget);
      expect(find.text('Recruitment pipeline'), findsOneWidget);
      expect(find.text('Team requests'), findsOneWidget);
    },
  );
  testWidgets('active company requests a full team from live recommendations', (
    tester,
  ) async {
    await registerCompany();
    await approveCompany();
    confirmCompany();
    AccountStore.instance.activeOrganizationId = 'org-1';
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      recommendations: [
        {
          'user': {'id': 'user-mariam', 'name': 'Mariam Hassan'},
          'profile': {
            'headline': 'UI/UX Designer',
            'skills': ['UI design'],
          },
        },
        {
          'user': {'id': 'user-omar', 'name': 'Omar Samir'},
          'profile': {
            'headline': 'Brand Designer',
            'skills': ['Branding'],
          },
        },
      ],
    );
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CompanyBusinessDashboard(onTalent: (_) {}, onWorkspace: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('team-request-open')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('team-request-title')),
      'Brand launch',
    );
    await tester.enterText(
      find.byKey(const ValueKey('team-request-description')),
      'Design a new brand and application',
    );
    await tester.tap(find.widgetWithText(FilterChip, 'UI/UX Designer'));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('team-request-submit')));
    await tester.pumpAndSettle();
    final create = requests.lastWhere(
      (request) =>
          request.method == 'POST' &&
          request.url.path == '/api/v1/organizations/org-1/team-requests',
    );
    final body = jsonDecode(create.body) as Map<String, dynamic>;
    expect(body['title'], 'Brand launch');
    expect(body['roles'], ['UI/UX Designer']);
    expect(find.text('Brand launch'), findsOneWidget);
  });
}
