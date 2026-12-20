import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/data/api_client.dart';
import 'package:workfolio/data/business_suite.dart';
import 'package:workfolio/widgets/common.dart';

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
    await AccountStore.instance.clearLocalData();
    await ApiClient.instance.restoreSession();
  });

  test('applyMe parses consents, onboarding, verification and subscription', () async {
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
  });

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

  test('register sends consents and collected profile and company fields', () async {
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
      consentInputs: AccountStore.instance.consentsForDocumentTypes(
        const ['company_terms'],
      ),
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
  });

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
    expect(
      account.verificationReviewNote,
      'The tax document is unreadable.',
    );
    expect(account.verificationSubmitted, isFalse);
    expect(
      account.applicationRestrictionMessage,
      contains('rejected'),
    );
  });

  test('clearLocalData removes per-account keys and keeps app preferences', () async {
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
  });

  test('freelancers returns the items list from the paginated response', () async {
    installMockApi(
      freelancers: [
        {
          'user': {'id': 'user-9', 'name': 'Sara Mohamed'},
          'profile': {'headline': 'Brand designer', 'skills': ['Branding']},
        },
      ],
    );

    final items = await ApiClient.instance.freelancers();

    expect(items.single['user']['name'], 'Sara Mohamed');
  });
}
