import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/data/api_client.dart';
import 'package:workfolio/data/business_suite.dart';
import 'package:workfolio/data/feed_store.dart';
import 'package:workfolio/screens/feed_screen.dart';
import 'package:workfolio/screens/saved_lists_screen.dart';
import 'package:workfolio/screens/search_screen.dart';
import 'package:workfolio/screens/settings_screen.dart';
import 'package:workfolio/screens/talent_profile_screen.dart';
import 'package:workfolio/widgets/common.dart';
import 'package:workfolio/widgets/post_translation.dart';

import 'support/mock_api.dart';

Map<String, dynamic> meFixture({
  String accountType = 'company',
  String? platformRole = 'user',
  Map<String, dynamic>? verification,
  Map<String, dynamic>? subscription,
  String profileVerification = 'pending',
  String organizationVerification = 'pending',
}) => {
  'user': {
    'id': 'user-1',
    'name': 'Example Company',
    'email': 'business@example.com',
    'accountType': accountType,
    'role': platformRole,
    'hasPassword': true,
  },
  'profile': {
    'userId': 'user-1',
    'headline': 'Design studio',
    'location': 'Cairo',
    'bio': 'We build brands.',
    'skills': ['Branding', 'UI'],
    'categories': ['Design'],
    'hirerPreference': 'Freelancers',
    'verificationStatus': profileVerification,
  },
  'settings': {
    'pushNotifications': false,
    'emailUpdates': true,
    'messagesOnly': true,
    'profileVisible': true,
    'showAvailability': false,
  },
  'organizations': [
    {
      'id': 'org-1',
      'name': 'Example Company',
      'slug': 'example-company',
      'role': 'owner',
      'legalName': 'Example Company LLC',
      'registrationNumber': '123',
      'verificationStatus': organizationVerification,
      'subscription':
          subscription ??
          {
            'status': 'active',
            'active': true,
            'plan': 'business_suite_pro',
            'startsAt': '2026-01-01T00:00:00.000Z',
            'expiresAt': '2027-01-01T00:00:00.000Z',
            'amountMinor': 2500000,
          },
    },
  ],
  'company': {
    'id': 'org-1',
    'name': 'Example Company',
    'slug': 'example-company',
    'role': 'owner',
    'legalName': 'Example Company LLC',
    'registrationNumber': '123',
    'verificationStatus': organizationVerification,
    'subscription':
        subscription ??
        {
          'status': 'active',
          'active': true,
          'plan': 'business_suite_pro',
          'startsAt': '2026-01-01T00:00:00.000Z',
          'expiresAt': '2027-01-01T00:00:00.000Z',
          'amountMinor': 2500000,
        },
  },
  'activeOrganizationId': 'org-1',
  'consents': {
    'requiredVersions': {
      'individualTerms': '2026-12-20',
      'privacyPolicy': '2026-12-20',
      'companyTerms': '2026-12-20',
    },
    'accepted': [
      {
        'id': 'consent-1',
        'documentType': 'company_terms',
        'version': '2026-12-20',
        'accountType': 'company',
        'organizationId': 'org-1',
        'acceptedAt': '2026-12-20T00:00:00.000Z',
      },
    ],
    'status': {
      'individualTermsAccepted': false,
      'privacyPolicyAccepted': false,
      'companyTermsAccepted': true,
    },
  },
  'onboarding': {
    'completed': true,
    'profileComplete': true,
    'companyComplete': true,
    'consentsAccepted': true,
  },
  'verification': verification,
};

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FeedStore.instance.clear();
    await AccountStore.instance.clearLocalData();
    await ApiClient.instance.restoreSession();
  });

  test(
    'applyMe parses consents, onboarding, verification and subscription',
    () async {
      final account = AccountStore.instance;
      await account.applyMe(
        meFixture(
          verification: {
            'id': 'verification-1',
            'subjectType': 'organization',
            'subjectId': 'org-1',
            'status': 'pending',
            'reviewNote': null,
            'submittedAt': '2026-12-20T00:00:00.000Z',
            'reviewedAt': null,
            'idPhotoKey': null,
            'selfieKey': null,
            'documents': [
              {
                'category': 'commercial_registration',
                'key': 'verification/commercial.pdf',
                'url': null,
              },
              {
                'category': 'tax_supporting',
                'key': 'verification/tax.pdf',
                'url': null,
              },
            ],
          },
        ),
      );

      expect(account.consents, isNotNull);
      expect(account.consents!.requiredVersions.companyTerms, '2026-12-20');
      expect(account.consents!.accepted.single.documentType, 'company_terms');
      expect(account.consents!.status.companyTermsAccepted, isTrue);
      expect(account.companyTermsAccepted, isTrue);
      expect(account.onboarding.completed, isTrue);
      expect(account.onboarding.companyComplete, isTrue);
      expect(account.verification!.status, 'pending');
      expect(account.verification!.documents.length, 2);
      expect(account.organizations.single.id, 'org-1');
      expect(
        account.organizations.single.subscription.plan,
        'business_suite_pro',
      );
      expect(account.company!.subscription.active, isTrue);
      expect(account.activeOrganizationId, 'org-1');
      expect(account.requiredConsentVersion('company_terms'), '2026-12-20');
    },
  );

  test('company subscription survives initialize', () async {
    final account = AccountStore.instance;
    await account.applyMe(meFixture());
    expect(account.companySubscriptionExpiresAt, isNotNull);
    expect(account.companySubscription.plan, 'business_suite_pro');

    final expiry = account.companySubscriptionExpiresAt;
    await account.initialize();

    expect(account.companySubscriptionExpiresAt, expiry);
    expect(account.companySubscription.plan, 'business_suite_pro');
    expect(account.companySubscription.status, 'active');
  });

  test(
    'verified company with an active subscription enters without local documents',
    () async {
      final account = AccountStore.instance;
      await account.applyMe(
        meFixture(
          profileVerification: 'verified',
          organizationVerification: 'verified',
        ),
      );

      expect(account.companySubscriptionActive, isTrue);
      expect(account.companyAccessStage, CompanyAccessStage.active);
      expect(account.canEnterAccount, isTrue);
    },
  );

  test('role is derived from platform role and account type', () async {
    final account = AccountStore.instance;
    Future<void> load(String accountType, String? role) => account.applyMe({
      'user': {'accountType': accountType, 'role': role},
    });

    await load('freelancer', 'user');
    expect(account.accountRole, AccountRole.freelancer);
    await load('hirer', 'user');
    expect(account.accountRole, AccountRole.hirer);
    await load('company', 'user');
    expect(account.accountRole, AccountRole.company);
    await load('company', 'admin');
    expect(account.accountRole, AccountRole.platformAdmin);
    expect(account.isAdmin, isTrue);
  });

  test('role policy decides sections and capabilities', () {
    const company = AccountRolePolicy(
      role: AccountRole.company,
      verified: true,
      companyTermsAccepted: true,
      individualTermsAccepted: false,
      privacyPolicyAccepted: false,
      companySubscriptionActive: true,
      companyAccessStage: CompanyAccessStage.active,
    );
    expect(company.allowedSections, contains(Section.business));
    expect(company.canPublishOpportunities, isTrue);
    expect(company.canPublishSocialPosts, isTrue);

    const hirer = AccountRolePolicy(
      role: AccountRole.hirer,
      verified: true,
      companyTermsAccepted: false,
      individualTermsAccepted: true,
      privacyPolicyAccepted: true,
      companySubscriptionActive: false,
      companyAccessStage: CompanyAccessStage.applicationRequired,
    );
    expect(hirer.allowedSections, isNot(contains(Section.business)));
    expect(hirer.allowedSections, contains(Section.hiring));
    expect(hirer.canApplyForOpportunities, isTrue);

    const freelancer = AccountRolePolicy(
      role: AccountRole.freelancer,
      verified: false,
      companyTermsAccepted: false,
      individualTermsAccepted: false,
      privacyPolicyAccepted: false,
      companySubscriptionActive: false,
      companyAccessStage: CompanyAccessStage.applicationRequired,
    );
    expect(freelancer.canPublishSocialPosts, isFalse);
    expect(freelancer.allowedSections, isNot(contains(Section.hiring)));
  });

  test(
    'register sends consents and collected profile and company fields',
    () async {
      Map<String, dynamic>? onboardingBody;
      ApiClient.instance.httpClient = MockClient((request) async {
        if (request.url.path == '/api/auth/sign-up/email') {
          return http.Response(jsonEncode({'token': 'test-token'}), 200);
        }
        if (request.url.path == '/api/v1/me/onboarding') {
          onboardingBody = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response('{}', 200);
        }
        return http.Response('{}', 200);
      });

      await AccountStore.instance.register(
        type: 'Company',
        fullName: 'Example Company',
        categories: const [],
        hirerOptions: 'Both',
        businessName: 'Example Company LLC',
        registrationNumber: '123',
        documents: const [],
        acceptedCompanyTerms: true,
        email: 'business@example.com',
        password: 'password123',
        profileDetails: {
          'headline': 'Design studio',
          'location': 'Cairo',
          'phone': '+201012345678',
          'phoneCountry': 'Egypt|+20',
        },
        companyDetails: {
          'businessEmail': 'hello@example.com',
          'industry': 'Design',
          'about': 'We build brands.',
        },
        consentInputs: AccountStore.instance.consentsForDocumentTypes(const [
          'company_terms',
        ]),
      );

      expect(onboardingBody, isNotNull);
      expect(onboardingBody!['accountType'], 'company');
      expect(onboardingBody!['fullName'], 'Example Company');
      expect(onboardingBody!['headline'], 'Design studio');
      expect(onboardingBody!['phone'], '+201012345678');
      expect(onboardingBody!['consents'], [
        {'documentType': 'company_terms', 'version': businessSuiteTermsVersion},
      ]);
      final company = onboardingBody!['company'] as Map<String, dynamic>;
      expect(company['legalName'], 'Example Company LLC');
      expect(company['registrationNumber'], '123');
      expect(company['industry'], 'Design');
      expect(company['businessEmail'], 'hello@example.com');
    },
  );

  test('rejected verification is distinct from never submitted', () async {
    final account = AccountStore.instance;
    await account.applyMe(
      meFixture(
        verification: {
          'id': 'verification-2',
          'subjectType': 'organization',
          'subjectId': 'org-1',
          'status': 'rejected',
          'reviewNote': 'The tax document is unreadable.',
          'submittedAt': '2026-12-20T00:00:00.000Z',
          'reviewedAt': '2026-12-21T00:00:00.000Z',
          'documents': const [],
        },
        profileVerification: 'rejected',
        organizationVerification: 'rejected',
      ),
    );

    expect(account.verificationRejected, isTrue);
    expect(account.verificationStatus, 'Rejected');
    expect(account.verificationReviewNote, 'The tax document is unreadable.');
    expect(account.verificationSubmitted, isFalse);
    expect(account.applicationRestrictionMessage, contains('rejected'));
  });

  test(
    'clearLocalData removes per-account keys and keeps app preferences',
    () async {
      SharedPreferences.setMockInitialValues({
        'app_dark_mode': true,
        'app_language': 'العربية',
        'app_text_scale': 1.2,
        'profile_name': 'Example',
        'profile_email': 'business@example.com',
        'profile_photo_base64': 'abc',
        'company_name': 'Example LLC',
        'company_subscription_expires_at': '2027-01-01T00:00:00.000Z',
        'settings_push_notifications': false,
        'verification_files': ['a.pdf'],
        'verification_status': 'pending',
        'account_type': 'Company',
        'account_verified': true,
        'hirer_preference': 'Both',
        'freelancer_categories': ['Design'],
        'individual_terms_version': '2026-12-11',
        'privacy_policy_version': '2026-12-11',
        'consent_company_terms_accepted': true,
        'auth_token': 'token',
        'profile_content_v1': ['post'],
        'post_comments_v1': ['comment'],
        'activity_notifications_v1': ['notification'],
        'followed_profiles': ['person'],
        'workfolio_local_opportunities_v1': ['opportunity'],
        'workfolio_offer_drafts_business@example.com': ['draft'],
        'workfolio_feedback': ['feedback'],
        'unrelated_preference': 'keep-me',
      });

      await AccountStore.instance.clearLocalData();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('app_dark_mode'), isTrue);
      expect(prefs.getString('app_language'), 'العربية');
      expect(prefs.getDouble('app_text_scale'), 1.2);
      expect(prefs.getString('unrelated_preference'), 'keep-me');
      for (final key in [
        'profile_name',
        'profile_email',
        'profile_photo_base64',
        'company_name',
        'company_subscription_expires_at',
        'settings_push_notifications',
        'verification_files',
        'verification_status',
        'account_type',
        'account_verified',
        'hirer_preference',
        'freelancer_categories',
        'individual_terms_version',
        'privacy_policy_version',
        'consent_company_terms_accepted',
        'auth_token',
        'profile_content_v1',
        'post_comments_v1',
        'activity_notifications_v1',
        'followed_profiles',
        'workfolio_local_opportunities_v1',
        'workfolio_offer_drafts_business@example.com',
        'workfolio_feedback',
      ]) {
        expect(prefs.containsKey(key), isFalse, reason: key);
      }
    },
  );

  test(
    'freelancers returns the items list from the paginated response',
    () async {
      installMockApi(
        freelancers: [
          {
            'user': {'id': 'user-9', 'name': 'Sara Mohamed'},
            'profile': {
              'headline': 'Brand designer',
              'skills': ['Branding'],
            },
          },
        ],
      );

      final items = await ApiClient.instance.freelancers();

      expect(items.single['user']['name'], 'Sara Mohamed');
    },
  );
  test(
    'search sends the keyword and category and returns each collection',
    () async {
      final requests = <http.Request>[];
      installMockApi(
        requests: requests,
        search: searchFixture(
          professionals: [professionalFixture()],
          companies: [companyFixture()],
          jobs: [jobFixture(title: 'Brand lead')],
          projects: [
            {
              'id': 'project-1',
              'title': 'Identity refresh',
              'description': 'Design a logo',
              'ownerName': 'Nile Labs',
              'budgetText': '10k EGP',
              'location': 'Cairo',
              'specialty': 'Branding',
              'skills': ['Branding'],
            },
          ],
          posts: [postFixture(author: 'Mona')],
        ),
      );

      final data = await ApiClient.instance.search(
        q: 'brand',
        category: 'professionals',
      );

      expect(requests.single.url.queryParameters, {
        'q': 'brand',
        'category': 'professionals',
      });
      expect(data['professionals'], hasLength(1));
      expect(data['companies'], hasLength(1));
      expect(data['jobs'], hasLength(1));
      expect(data['projects'], hasLength(1));
      expect(data['posts'], hasLength(1));
    },
  );

  test('trending skills come from the trending endpoint', () async {
    installMockApi(
      trending: [
        {'skill': 'Branding', 'count': 4},
        {'skill': 'UI design', 'count': 2},
      ],
    );

    final items = await ApiClient.instance.trendingSkills();

    expect(items.map((item) => item['skill']), ['Branding', 'UI design']);
  });

  test('feed sends the keyword and the following filter', () async {
    final requests = <http.Request>[];
    installMockApi(
      posts: [postFixture(author: 'Mona')],
      requests: requests,
    );

    final data = await ApiClient.instance.feed(
      filter: 'following',
      q: 'design',
    );

    expect(requests.single.url.queryParameters, {
      'filter': 'following',
      'q': 'design',
    });
    expect((data['items'] as List).single['author']['name'], 'Mona');
  });

  test('profile privacy actions hit their routes', () async {
    final requests = <http.Request>[];
    installMockApi(requests: requests);

    expect(
      (await ApiClient.instance.toggleProfileSave('user-1'))['saved'],
      isTrue,
    );
    expect(
      (await ApiClient.instance.blockProfile('user-1'))['blocked'],
      isTrue,
    );
    expect(
      (await ApiClient.instance.unblockProfile('user-1'))['blocked'],
      isFalse,
    );
    await ApiClient.instance.reportProfile('user-1', 'Spam');
    await ApiClient.instance.reviewProfile('user-1', rating: 4, body: 'Great');

    expect(requests.map((r) => '${r.method} ${r.url.path}'), [
      'POST /api/v1/profiles/user-1/save',
      'POST /api/v1/profiles/user-1/block',
      'DELETE /api/v1/profiles/user-1/block',
      'POST /api/v1/profiles/user-1/report',
      'POST /api/v1/profiles/user-1/reviews',
    ]);
    expect(jsonDecode(requests.last.body), {'rating': 4, 'body': 'Great'});
  });

  test('saved lists read array and paginated responses', () async {
    installMockApi(
      blockedUsers: [blockedUserFixture()],
      savedProfiles: [profileDetailFixture()],
      savedPosts: [postFixture(author: 'Mona')],
    );

    expect(
      (await ApiClient.instance.blockedUsers()).single['name'],
      'Blocked Person',
    );
    expect(
      (await ApiClient.instance.savedProfiles()).single['user']['name'],
      'Sara Mohamed',
    );
    expect(
      ((await ApiClient.instance.savedPosts())['items'] as List)
          .single['author']['name'],
      'Mona',
    );
  });

  test('post translation posts the target language', () async {
    final requests = <http.Request>[];
    installMockApi(translatedText: 'مرحبا', requests: requests);

    final data = await ApiClient.instance.translatePost('post-1', 'ar');

    expect(data['translatedText'], 'مرحبا');
    expect(jsonDecode(requests.single.body), {'targetLanguage': 'ar'});
  });

  testWidgets('search page renders server results and switches categories', (
    tester,
  ) async {
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      search: searchFixture(
        professionals: [professionalFixture()],
        companies: [companyFixture()],
        jobs: [jobFixture(title: 'Brand lead')],
        projects: [
          {
            'id': 'project-1',
            'title': 'Identity refresh',
            'description': 'Design a logo',
            'ownerName': 'Nile Labs',
            'budgetText': '10k EGP',
            'location': 'Cairo',
            'specialty': 'Branding',
            'skills': ['Branding'],
          },
        ],
        posts: [postFixture(author: 'Mona', body: 'Server post')],
      ),
    );
    String? openedProfile;
    (String, bool)? openedJobs;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchPage(
            query: '',
            onProfile: (id) => openedProfile = id,
            onJobs: (query, projects) => openedJobs = (query, projects),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sara Mohamed'), findsOneWidget);
    expect(find.text('Nile Labs'), findsOneWidget);
    // Later sections live in the sliver cache until scrolled to.
    expect(find.text('Brand lead', skipOffstage: false), findsOneWidget);
    expect(find.text('Identity refresh', skipOffstage: false), findsOneWidget);
    expect(find.text('Server post', skipOffstage: false), findsOneWidget);

    await tester.ensureVisible(find.text('Sara Mohamed'));
    await tester.tap(find.text('Sara Mohamed'));
    expect(openedProfile, 'user-sara');

    await tester.ensureVisible(find.text('Nile Labs'));
    await tester.tap(find.text('Nile Labs'));
    await tester.pumpAndSettle();
    expect(find.text('Open jobs'), findsOneWidget);
    expect(find.text('No open jobs right now.'), findsOneWidget);
    await tester.tap(find.text('Search all jobs'));
    await tester.pumpAndSettle();
    expect(openedJobs, ('Nile Labs', false));

    await tester.ensureVisible(find.text('Brand lead', skipOffstage: false));
    await tester.tap(find.text('Brand lead'));
    await tester.pumpAndSettle();
    expect(find.text('Type: full_time'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.widgetWithText(ChoiceChip, 'Companies', skipOffstage: false),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Companies'));
    await tester.pumpAndSettle();
    expect(requests.last.url.queryParameters['category'], 'companies');

    await tester.ensureVisible(
      find.byType(TextField, skipOffstage: false).first,
    );
    await tester.enterText(find.byType(TextField).first, 'brand');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(requests.last.url.queryParameters['q'], 'brand');
  });

  testWidgets('trending card uses the trending skills endpoint', (
    tester,
  ) async {
    installMockApi(
      trending: [
        {'skill': 'Branding', 'count': 3},
        {'skill': 'UI design', 'count': 2},
      ],
    );
    final tapped = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: TrendingCard(onSkillTap: tapped.add)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Branding'), findsOneWidget);
    expect(find.text('UI design'), findsOneWidget);
    await tester.tap(find.text('Branding'));
    expect(tapped, ['Branding']);
  });

  testWidgets('following tab asks the server for followed posts', (
    tester,
  ) async {
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      posts: [postFixture(author: 'Mona')],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FeedPage(onHire: (_) {}, onJobs: () {}, onSkillTap: (_) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(requests.last.url.queryParameters.containsKey('filter'), isFalse);
    await tester.tap(find.text('Following'));
    await tester.pumpAndSettle();
    expect(requests.last.url.queryParameters['filter'], 'following');
  });

  testWidgets('talent profile saves and blocks', (tester) async {
    final requests = <http.Request>[];
    installMockApi(requests: requests, profile: profileDetailFixture());
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TalentProfile(
            userId: 'user-sara',
            onMessage: () {},
            onBack: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('4.5 · 2 reviews'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('talent-save')));
    await tester.tap(find.byKey(const ValueKey('talent-save')));
    await tester.pumpAndSettle();
    expect(requests.last.url.path, '/api/v1/profiles/user-sara/save');
    expect(find.text('Saved'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('talent-block')));
    await tester.tap(find.byKey(const ValueKey('talent-block')));
    await tester.pumpAndSettle();
    expect(requests.last.url.path, '/api/v1/profiles/user-sara/block');
    expect(find.text('Unblock'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('talent-block')));
    await tester.pumpAndSettle();
    expect(requests.last.method, 'DELETE');
  });

  testWidgets('talent profile reports and reviews', (tester) async {
    final requests = <http.Request>[];
    installMockApi(requests: requests, profile: profileDetailFixture());
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TalentProfile(
            userId: 'user-sara',
            onMessage: () {},
            onBack: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('talent-report')));
    await tester.tap(find.byKey(const ValueKey('talent-report')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Spam profile');
    await tester.tap(find.widgetWithText(FilledButton, 'Report'));
    await tester.pumpAndSettle();
    expect(requests.last.url.path, '/api/v1/profiles/user-sara/report');
    expect(jsonDecode(requests.last.body)['reason'], 'Spam profile');

    await tester.ensureVisible(find.byKey(const ValueKey('talent-review')));
    await tester.tap(find.byKey(const ValueKey('talent-review')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Lovely work');
    await tester.tap(find.widgetWithText(FilledButton, 'Submit review'));
    await tester.pumpAndSettle();
    final review = requests.lastWhere(
      (request) => request.url.path.endsWith('/reviews'),
    );
    expect(jsonDecode(review.body), {'rating': 5, 'body': 'Lovely work'});
  });

  testWidgets('blocked users can be unblocked', (tester) async {
    final requests = <http.Request>[];
    installMockApi(requests: requests, blockedUsers: [blockedUserFixture()]);
    await tester.pumpWidget(const MaterialApp(home: BlockedUsersScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Blocked Person'), findsOneWidget);
    await tester.tap(find.text('Unblock'));
    await tester.pumpAndSettle();

    expect(find.text('You have not blocked anyone.'), findsOneWidget);
    expect(requests.last.method, 'DELETE');
  });

  testWidgets('saved talent and saved posts lists render server items', (
    tester,
  ) async {
    installMockApi(
      savedProfiles: [profileDetailFixture()],
      savedPosts: [postFixture(author: 'Mona', body: 'Saved post body')],
    );

    await tester.pumpWidget(const MaterialApp(home: SavedTalentScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Sara Mohamed'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: SavedPostsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Mona'), findsOneWidget);
    expect(find.text('Saved post body'), findsOneWidget);
  });

  testWidgets('post translation calls the server and can be hidden', (
    tester,
  ) async {
    final requests = <http.Request>[];
    installMockApi(requests: requests, translatedText: 'مرحبا');
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PostTranslation(postId: 'post-1', text: 'Hello'),
        ),
      ),
    );

    await tester.tap(find.text('Show translation'));
    await tester.pumpAndSettle();
    expect(find.text('مرحبا'), findsOneWidget);
    expect(jsonDecode(requests.single.body), {'targetLanguage': 'ar'});

    await tester.tap(find.text('Hide translation'));
    await tester.pumpAndSettle();
    expect(find.text('مرحبا'), findsNothing);
  });

  testWidgets('settings links to the privacy lists', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SettingsPage(
            textScale: 1,
            onTextScaleChanged: (_) {},
            language: 'English',
            onLanguageChanged: (_) {},
            darkMode: false,
            onDarkModeChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Blocked users'), findsOneWidget);
    expect(find.text('Saved talent'), findsOneWidget);
    expect(find.text('Saved posts'), findsOneWidget);
  });
}
