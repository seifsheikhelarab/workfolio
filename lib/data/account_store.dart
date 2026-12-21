import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'account_role.dart';
import 'activity_store.dart';
import 'api_client.dart';
import 'business_suite.dart';
import 'feed_store.dart';
import 'individual_terms.dart';
import 'post_comment_store.dart';
import 'profile_content_store.dart';
import 'push_token.dart';

export 'account_role.dart';

class AccountSubscription {
  const AccountSubscription({
    this.status = 'none',
    this.active = false,
    this.plan,
    this.startsAt,
    this.expiresAt,
    this.amountMinor,
  });

  final String status;
  final bool active;
  final String? plan;
  final DateTime? startsAt;
  final DateTime? expiresAt;
  final int? amountMinor;

  bool get live =>
      active && expiresAt != null && expiresAt!.isAfter(DateTime.now());

  factory AccountSubscription.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const AccountSubscription();
    return AccountSubscription(
      status: json['status'] as String? ?? 'none',
      active: json['active'] as bool? ?? false,
      plan: json['plan'] as String?,
      startsAt: DateTime.tryParse(json['startsAt'] as String? ?? ''),
      expiresAt: DateTime.tryParse(json['expiresAt'] as String? ?? ''),
      amountMinor: (json['amountMinor'] as num?)?.toInt(),
    );
  }
}

class AccountConsentVersions {
  const AccountConsentVersions({
    this.individualTerms = '',
    this.privacyPolicy = '',
    this.companyTerms = '',
  });

  final String individualTerms;
  final String privacyPolicy;
  final String companyTerms;

  String forDocumentType(String documentType) => switch (documentType) {
    'individual_terms' => individualTerms,
    'privacy_policy' => privacyPolicy,
    'company_terms' => companyTerms,
    _ => '',
  };

  factory AccountConsentVersions.fromJson(Map<String, dynamic> json) =>
      AccountConsentVersions(
        individualTerms: json['individualTerms'] as String? ?? '',
        privacyPolicy: json['privacyPolicy'] as String? ?? '',
        companyTerms: json['companyTerms'] as String? ?? '',
      );
}

class AccountConsentRecord {
  const AccountConsentRecord({
    required this.documentType,
    required this.version,
    this.acceptedAt,
  });

  final String documentType;
  final String version;
  final String? acceptedAt;

  factory AccountConsentRecord.fromJson(Map<String, dynamic> json) =>
      AccountConsentRecord(
        documentType: json['documentType'] as String? ?? '',
        version: json['version'] as String? ?? '',
        acceptedAt: json['acceptedAt'] as String?,
      );
}

class AccountConsentStatus {
  const AccountConsentStatus({
    this.individualTermsAccepted = false,
    this.privacyPolicyAccepted = false,
    this.companyTermsAccepted = false,
  });

  final bool individualTermsAccepted;
  final bool privacyPolicyAccepted;
  final bool companyTermsAccepted;

  factory AccountConsentStatus.fromJson(Map<String, dynamic> json) =>
      AccountConsentStatus(
        individualTermsAccepted:
            json['individualTermsAccepted'] as bool? ?? false,
        privacyPolicyAccepted: json['privacyPolicyAccepted'] as bool? ?? false,
        companyTermsAccepted: json['companyTermsAccepted'] as bool? ?? false,
      );
}

class AccountConsents {
  const AccountConsents({
    required this.requiredVersions,
    required this.accepted,
    required this.status,
  });

  final AccountConsentVersions requiredVersions;
  final List<AccountConsentRecord> accepted;
  final AccountConsentStatus status;

  factory AccountConsents.fromJson(Map<String, dynamic> json) =>
      AccountConsents(
        requiredVersions: AccountConsentVersions.fromJson(
          json['requiredVersions'] as Map<String, dynamic>? ?? const {},
        ),
        accepted: (json['accepted'] as List<dynamic>? ?? const [])
            .cast<Map<String, dynamic>>()
            .map(AccountConsentRecord.fromJson)
            .toList(),
        status: AccountConsentStatus.fromJson(
          json['status'] as Map<String, dynamic>? ?? const {},
        ),
      );
}

class AccountOnboarding {
  const AccountOnboarding({
    this.completed = false,
    this.profileComplete = false,
    this.companyComplete = false,
    this.consentsAccepted = false,
  });

  final bool completed;
  final bool profileComplete;
  final bool companyComplete;
  final bool consentsAccepted;

  factory AccountOnboarding.fromJson(Map<String, dynamic> json) =>
      AccountOnboarding(
        completed: json['completed'] as bool? ?? false,
        profileComplete: json['profileComplete'] as bool? ?? false,
        companyComplete: json['companyComplete'] as bool? ?? false,
        consentsAccepted: json['consentsAccepted'] as bool? ?? false,
      );
}

class AccountVerificationDocument {
  const AccountVerificationDocument({
    this.category,
    required this.key,
    this.url,
  });

  final String? category;
  final String key;
  final String? url;

  factory AccountVerificationDocument.fromJson(Map<String, dynamic> json) =>
      AccountVerificationDocument(
        category: json['category'] as String?,
        key: json['key'] as String? ?? '',
        url: json['url'] as String?,
      );
}

class AccountVerification {
  const AccountVerification({
    this.id = '',
    this.subjectType = '',
    this.subjectId = '',
    this.status = '',
    this.reviewNote,
    this.submittedAt,
    this.reviewedAt,
    this.idPhotoKey,
    this.selfieKey,
    this.documents = const [],
  });

  final String id;
  final String subjectType;
  final String subjectId;
  final String status;
  final String? reviewNote;
  final String? submittedAt;
  final String? reviewedAt;
  final String? idPhotoKey;
  final String? selfieKey;
  final List<AccountVerificationDocument> documents;

  bool get rejected => status == 'rejected';
  bool get pending => status == 'pending';
  bool get approved => status == 'approved';

  factory AccountVerification.fromJson(Map<String, dynamic> json) =>
      AccountVerification(
        id: json['id'] as String? ?? '',
        subjectType: json['subjectType'] as String? ?? '',
        subjectId: json['subjectId'] as String? ?? '',
        status: json['status'] as String? ?? '',
        reviewNote: json['reviewNote'] as String?,
        submittedAt: json['submittedAt'] as String?,
        reviewedAt: json['reviewedAt'] as String?,
        idPhotoKey: json['idPhotoKey'] as String?,
        selfieKey: json['selfieKey'] as String?,
        documents: (json['documents'] as List<dynamic>? ?? const [])
            .cast<Map<String, dynamic>>()
            .map(AccountVerificationDocument.fromJson)
            .toList(),
      );
}

class AccountOrganization {
  const AccountOrganization({
    required this.id,
    required this.name,
    this.slug = '',
    this.role = '',
    this.legalName,
    this.registrationNumber,
    this.businessEmail,
    this.industry,
    this.about,
    this.website,
    this.location,
    this.phone,
    this.phoneCountry,
    this.representativeName,
    this.logoKey,
    this.logoUrl,
    this.verificationStatus,
    this.subscription = const AccountSubscription(),
  });

  final String id;
  final String name;
  final String slug;
  final String role;
  final String? legalName;
  final String? registrationNumber;
  final String? businessEmail;
  final String? industry;
  final String? about;
  final String? website;
  final String? location;
  final String? phone;
  final String? phoneCountry;
  final String? representativeName;
  final String? logoKey;
  final String? logoUrl;
  final String? verificationStatus;
  final AccountSubscription subscription;

  factory AccountOrganization.fromJson(Map<String, dynamic> json) =>
      AccountOrganization(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        slug: json['slug'] as String? ?? '',
        role: json['role'] as String? ?? '',
        legalName: json['legalName'] as String?,
        registrationNumber: json['registrationNumber'] as String?,
        businessEmail: json['businessEmail'] as String?,
        industry: json['industry'] as String?,
        about: json['about'] as String?,
        website: json['website'] as String?,
        location: json['location'] as String?,
        phone: json['phone'] as String?,
        phoneCountry: json['phoneCountry'] as String?,
        representativeName: json['representativeName'] as String?,
        logoKey: json['logoKey'] as String?,
        logoUrl: json['logoUrl'] as String?,
        verificationStatus: json['verificationStatus'] as String?,
        subscription: AccountSubscription.fromJson(
          json['subscription'] as Map<String, dynamic>?,
        ),
      );
}

class AccountStore extends ChangeNotifier {
  AccountStore._();

  static final AccountStore instance = AccountStore._();

  String accountType = 'Freelancer';
  String userId = '';
  String platformRole = '';
  String name = '';
  List<String> skills = const [];
  String hirerPreference = 'Freelancers';
  String companyName = '';
  String companyRegistration = '';
  List<String> freelancerCategories = const [];
  List<String> verificationFiles = const [];
  bool isVerified = false;
  bool verificationSubmitted = false;
  bool _verificationRejected = false;
  bool companyTermsAccepted = false;
  bool individualTermsAccepted = false;
  bool privacyPolicyAccepted = false;
  String accountEmail = '';
  String accountName = '';
  bool hasPassword = false;
  AccountConsents? consents;
  AccountOnboarding onboarding = const AccountOnboarding();
  AccountVerification? verification;
  List<AccountOrganization> organizations = const [];
  AccountOrganization? company;
  String? activeOrganizationId;
  AccountSubscription _companySubscription = const AccountSubscription();
  final Map<String, Uint8List> _companyDocumentBytes = {};
  final Map<String, String> _companyDocumentNames = {};
  Uint8List? identityPhotoBytes;
  Uint8List? selfiePhotoBytes;
  Uint8List? profilePhotoBytes;

  AccountRole get accountRole =>
      deriveAccountRole(platformRole: platformRole, accountType: accountType);

  AccountRolePolicy get rolePolicy => AccountRolePolicy(
    role: accountRole,
    verified: isVerified,
    companyTermsAccepted: companyTermsAccepted,
    individualTermsAccepted: individualTermsAccepted,
    privacyPolicyAccepted: privacyPolicyAccepted,
    companySubscriptionActive: companySubscriptionActive,
    companyAccessStage: companyAccessStage,
  );

  bool get isAdmin => rolePolicy.isAdmin;

  String get verificationStatus {
    if (_verificationRejected && !isVerified) return 'Rejected';
    if (isVerified) return 'Approved';
    if (verificationSubmitted) return 'Pending Review';
    return 'Not Verified';
  }

  bool get verificationRejected => _verificationRejected && !isVerified;
  String? get verificationReviewNote => verification?.reviewNote;
  List<AccountVerificationDocument> get verificationDocuments =>
      verification?.documents ?? const [];

  bool get companySubscriptionActive =>
      accountRole == AccountRole.company &&
      isVerified &&
      companyTermsAccepted &&
      _hasVerificationDocuments &&
      _companySubscription.live;
  DateTime? get companySubscriptionExpiresAt => _companySubscription.expiresAt;
  AccountSubscription get companySubscription => _companySubscription;

  /// The signed-in member's role in the active company organization.
  String get companyRole {
    final activeId = activeOrganizationId;
    for (final organization in organizations) {
      if (organization.id == activeId) return organization.role;
    }
    return company?.role ?? '';
  }

  /// Empty role means a legacy single-owner company account.
  bool get canManageCompany =>
      companyRole.isEmpty || companyRole == 'owner' || companyRole == 'admin';

  /// Reads the authoritative subscription state for the active company.
  Future<AccountSubscription?> refreshCompanySubscription() async {
    final organizationId = activeOrganizationId ?? company?.id;
    if (organizationId == null) return null;
    final json = await ApiClient.instance.organizationSubscription(
      organizationId,
    );
    _companySubscription = AccountSubscription.fromJson(json);
    await _persistSubscription();
    notifyListeners();
    return _companySubscription;
  }

  bool get _hasVerificationDocuments =>
      verificationFiles.length >= 2 ||
      (verification?.documents.length ?? 0) >= 2 ||
      company?.verificationStatus == 'verified' ||
      organizations.any(
        (organization) =>
            organization.id == activeOrganizationId &&
            organization.verificationStatus == 'verified',
      );

  CompanyAccessStage get companyAccessStage {
    if (companySubscriptionActive) return CompanyAccessStage.active;
    if (!companyTermsAccepted || !_hasVerificationDocuments) {
      return CompanyAccessStage.applicationRequired;
    }
    if (isVerified) return CompanyAccessStage.paymentRequired;
    return CompanyAccessStage.underReview;
  }

  bool get canEnterAccount => rolePolicy.canEnterAccount;
  bool get canPublishOpportunities => rolePolicy.canPublishOpportunities;
  bool get canPublishSocialPosts => rolePolicy.canPublishSocialPosts;
  bool get canApplyForOpportunities => rolePolicy.canApplyForOpportunities;

  /// Whether the opportunity composer is reachable at all. It stays visible
  /// (locked) for individual hirers who still need verification.
  bool get canOpenOpportunityComposer =>
      accountRole == AccountRole.hirer || companySubscriptionActive;

  bool get requiredConsentsAccepted => accountType == 'Company'
      ? companyTermsAccepted
      : individualTermsAccepted && privacyPolicyAccepted;

  String requiredConsentVersion(String documentType) {
    final serverVersion = consents?.requiredVersions.forDocumentType(
      documentType,
    );
    if (serverVersion != null && serverVersion.isNotEmpty) {
      return serverVersion;
    }
    return switch (documentType) {
      'individual_terms' => individualTermsVersion,
      'privacy_policy' => privacyPolicyVersion,
      'company_terms' => businessSuiteTermsVersion,
      _ => '',
    };
  }

  List<Map<String, String>> consentsForDocumentTypes(
    Iterable<String> documentTypes,
  ) => [
    for (final documentType in documentTypes)
      {
        'documentType': documentType,
        'version': requiredConsentVersion(documentType),
      },
  ];

  /// Integration boundary: only call with a confirmed, authenticated backend
  /// subscription response. No local checkout or user action sets this.
  void applyConfirmedCompanySubscription({
    required String companyAccountEmail,
    required DateTime? expiresAt,
  }) {
    if (accountType != 'Company' ||
        accountEmail.isEmpty ||
        accountEmail.toLowerCase() != companyAccountEmail.toLowerCase() ||
        !isVerified ||
        !companyTermsAccepted ||
        !_hasVerificationDocuments) {
      return;
    }
    _companySubscription = AccountSubscription(
      status: expiresAt == null ? 'expired' : 'active',
      active: expiresAt != null && expiresAt.isAfter(DateTime.now()),
      plan: businessSuitePlan,
      startsAt: DateTime.now(),
      expiresAt: expiresAt,
    );
    _persistSubscription();
    notifyListeners();
  }

  /// Only a verified review service should call this; the preview UI has no approval button.
  Future<void> applyCompanyReviewFromBackend({
    required String companyAccountEmail,
    required bool approved,
  }) async {
    if (accountType != 'Company' ||
        accountEmail.isEmpty ||
        accountEmail.toLowerCase() != companyAccountEmail.toLowerCase() ||
        !companyTermsAccepted ||
        !_hasVerificationDocuments) {
      return;
    }
    isVerified = approved;
    verificationSubmitted = true;
    _verificationRejected = false;
    if (!approved) _companySubscription = const AccountSubscription();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('account_verified', approved);
    await prefs.setBool('verification_submitted', true);
    await prefs.setBool('verification_rejected', false);
    await _persistSubscription(prefs);
    notifyListeners();
  }

  String get applicationRestrictionMessage => verificationRejected
      ? 'Verification was rejected. Review the note and submit again.'
      : verificationSubmitted
      ? 'Verification is pending. Applications unlock after approval.'
      : 'Verify your identity before applying for opportunities.';
  String get postRestrictionMessage => verificationRejected
      ? 'Verification was rejected. Review the note and post again after approval.'
      : verificationSubmitted
      ? 'Verification is pending. Posting unlocks after approval.'
      : 'Verify your identity before creating a post.';

  static String displayAccountType(String value) => switch (value) {
    'hirer' => 'Hirer',
    'company' => 'Company',
    _ => 'Freelancer',
  };

  static String serverAccountType(String value) => switch (value) {
    'Hirer' => 'hirer',
    'Company' => 'company',
    _ => 'freelancer',
  };

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final newEmail = prefs.getString('profile_email') ?? '';
    if (newEmail.toLowerCase() != accountEmail.toLowerCase()) {
      _companySubscription = const AccountSubscription();
      await _removeSubscriptionKeys(prefs);
    }
    accountEmail = newEmail;
    accountName = prefs.getString('profile_name') ?? '';
    accountType = prefs.getString('account_type') ?? accountType;
    platformRole = prefs.getString('account_platform_role') ?? platformRole;
    name = prefs.getString('profile_name') ?? name;
    final storedSkills = prefs.get('profile_skills');
    if (storedSkills is List) {
      skills = storedSkills.cast<String>();
    } else if (storedSkills is String) {
      skills = storedSkills
          .split(',')
          .map((skill) => skill.trim())
          .where((skill) => skill.isNotEmpty)
          .toList();
    }
    companyTermsAccepted =
        prefs.getBool('consent_company_terms_accepted') ??
        prefs.getString('company_terms_version') == businessSuiteTermsVersion;
    privacyPolicyAccepted =
        prefs.getBool('consent_privacy_policy_accepted') ??
        prefs.getString('privacy_policy_version') == privacyPolicyVersion;
    individualTermsAccepted =
        accountType != 'Company' &&
        (prefs.getBool('consent_individual_terms_accepted') ??
            (prefs.getString('individual_terms_version') ==
                    individualTermsVersion &&
                prefs.getString('individual_terms_account_type') ==
                    accountType &&
                prefs.getString('individual_terms_email') ==
                    accountEmail.toLowerCase()));
    hirerPreference = prefs.getString('hirer_preference') ?? hirerPreference;
    companyName = prefs.getString('company_name') ?? '';
    companyRegistration = prefs.getString('company_registration') ?? '';
    activeOrganizationId =
        prefs.getString('active_organization_id') ?? activeOrganizationId;
    freelancerCategories = prefs.getStringList('freelancer_categories') ?? [];
    verificationFiles = prefs.getStringList('verification_files') ?? [];
    isVerified = prefs.getBool('account_verified') ?? false;
    verificationSubmitted = prefs.getBool('verification_submitted') ?? false;
    _verificationRejected = prefs.getBool('verification_rejected') ?? false;
    final identityPhoto = prefs.getString('identity_photo_base64');
    final selfiePhoto = prefs.getString('verification_selfie_base64');
    if (identityPhoto != null) identityPhotoBytes = base64Decode(identityPhoto);
    if (selfiePhoto != null) selfiePhotoBytes = base64Decode(selfiePhoto);
    final photo = prefs.getString('profile_photo_base64');
    if (photo != null) profilePhotoBytes = base64Decode(photo);

    final storedExpiry = prefs.getString('company_subscription_expires_at');
    final expiry = DateTime.tryParse(storedExpiry ?? '');
    if (expiry != null) {
      _companySubscription = AccountSubscription(
        status: prefs.getString('company_subscription_status') ?? 'active',
        active: expiry.isAfter(DateTime.now()),
        plan: prefs.getString('company_subscription_plan'),
        expiresAt: expiry,
      );
    }
    notifyListeners();
  }

  Future<void> refreshFromServer() async {
    final me = await ApiClient.instance.me();
    await applyMe(me);
    await PushTokenAdapter.instance.start();
  }

  Future<void> applyMe(Map<String, dynamic> me) async {
    final prefs = await SharedPreferences.getInstance();
    final user = (me['user'] as Map<String, dynamic>?) ?? const {};
    final profile = me['profile'] as Map<String, dynamic>?;
    userId = user['id'] as String? ?? userId;
    name = user['name'] as String? ?? name;
    accountName = name;
    accountEmail = user['email'] as String? ?? accountEmail;
    platformRole = user['role'] as String? ?? platformRole;
    hasPassword = user['hasPassword'] as bool? ?? hasPassword;
    if (user['accountType'] != null) {
      accountType = displayAccountType(user['accountType'] as String);
    }
    if (profile != null) {
      skills = (profile['skills'] as List<dynamic>? ?? const []).cast<String>();
    }

    organizations = List.unmodifiable(
      (me['organizations'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(AccountOrganization.fromJson),
    );
    final activeId = me['activeOrganizationId'] as String?;
    if (activeId != null) activeOrganizationId = activeId;
    final companyJson = me['company'] as Map<String, dynamic>?;
    AccountOrganization? nextCompany = companyJson == null
        ? null
        : AccountOrganization.fromJson(companyJson);
    if (nextCompany == null) {
      for (final organization in organizations) {
        if (organization.id == activeOrganizationId) {
          nextCompany = organization;
          break;
        }
      }
      if (nextCompany == null) {
        for (final organization in organizations) {
          if (organization.legalName != null) {
            nextCompany = organization;
            break;
          }
        }
      }
    }
    if (nextCompany != null) {
      company = nextCompany;
      activeOrganizationId ??= nextCompany.id;
      companyName = nextCompany.legalName ?? nextCompany.name;
    }

    final consentsJson = me['consents'];
    if (consentsJson is Map<String, dynamic>) {
      final parsed = AccountConsents.fromJson(consentsJson);
      consents = parsed;
      await prefs.setString(
        'consent_required_versions',
        jsonEncode({
          'individualTerms': parsed.requiredVersions.individualTerms,
          'privacyPolicy': parsed.requiredVersions.privacyPolicy,
          'companyTerms': parsed.requiredVersions.companyTerms,
        }),
      );
      if (accountType == 'Company') {
        companyTermsAccepted = parsed.status.companyTermsAccepted;
        await prefs.setBool(
          'consent_company_terms_accepted',
          companyTermsAccepted,
        );
      } else {
        individualTermsAccepted = parsed.status.individualTermsAccepted;
        privacyPolicyAccepted = parsed.status.privacyPolicyAccepted;
        await prefs.setBool(
          'consent_individual_terms_accepted',
          individualTermsAccepted,
        );
        await prefs.setBool(
          'consent_privacy_policy_accepted',
          privacyPolicyAccepted,
        );
      }
    }

    final onboardingJson = me['onboarding'];
    if (onboardingJson is Map<String, dynamic>) {
      onboarding = AccountOnboarding.fromJson(onboardingJson);
    }

    if (me.containsKey('verification')) {
      final verificationJson = me['verification'] as Map<String, dynamic>?;
      verification = verificationJson == null
          ? null
          : AccountVerification.fromJson(verificationJson);
    }

    final profileStatus = profile?['verificationStatus'] as String?;
    final orgStatuses = organizations
        .map((organization) => organization.verificationStatus)
        .toList();
    final latestStatus = verification?.status;
    final rejected =
        !(latestStatus == 'approved') &&
        (latestStatus == 'rejected' ||
            (latestStatus == null &&
                (profileStatus == 'rejected' ||
                    orgStatuses.contains('rejected'))));
    isVerified =
        latestStatus == 'approved' ||
        profileStatus == 'verified' ||
        orgStatuses.contains('verified');
    _verificationRejected = !isVerified && rejected;
    verificationSubmitted =
        !isVerified &&
        !_verificationRejected &&
        (latestStatus == 'pending' ||
            profileStatus == 'pending' ||
            orgStatuses.contains('pending'));

    if (verification?.documents.isNotEmpty ?? false) {
      verificationFiles = verification!.documents
          .map((document) => document.key)
          .toList();
    }

    if (profile != null) {
      final categories = (profile['categories'] as List<dynamic>? ?? const [])
          .cast<String>();
      freelancerCategories = categories;
      hirerPreference =
          profile['hirerPreference'] as String? ?? hirerPreference;
      await prefs.setString(
        'profile_role',
        profile['headline'] as String? ?? '',
      );
      await prefs.setString(
        'profile_location',
        profile['location'] as String? ?? '',
      );
      await prefs.setString('profile_bio', profile['bio'] as String? ?? '');
    }

    final settings = me['settings'] as Map<String, dynamic>?;
    if (settings != null) {
      await prefs.setBool(
        'settings_push_notifications',
        settings['pushNotifications'] as bool? ?? true,
      );
      await prefs.setBool(
        'settings_email_updates',
        settings['emailUpdates'] as bool? ?? true,
      );
      await prefs.setBool(
        'settings_messages_only',
        settings['messagesOnly'] as bool? ?? false,
      );
      await prefs.setBool(
        'settings_profile_visible',
        settings['profileVisible'] as bool? ?? true,
      );
      await prefs.setBool(
        'settings_show_availability',
        settings['showAvailability'] as bool? ?? true,
      );
    }

    AccountOrganization? subscriptionSource = company;
    if (subscriptionSource == null && activeOrganizationId != null) {
      for (final organization in organizations) {
        if (organization.id == activeOrganizationId) {
          subscriptionSource = organization;
        }
      }
    }
    subscriptionSource ??= organizations.isEmpty ? null : organizations.first;
    if (subscriptionSource != null) {
      _companySubscription = subscriptionSource.subscription;
      await _persistSubscription(prefs);
    }

    await prefs.setString('account_type', accountType);
    await prefs.setString('account_platform_role', platformRole);
    await prefs.setString('hirer_preference', hirerPreference);
    await prefs.setString('company_name', companyName);
    if (activeOrganizationId != null) {
      await prefs.setString('active_organization_id', activeOrganizationId!);
    }
    await prefs.setStringList('freelancer_categories', freelancerCategories);
    await prefs.setBool('account_verified', isVerified);
    await prefs.setBool('verification_submitted', verificationSubmitted);
    await prefs.setBool('verification_rejected', _verificationRejected);
    await prefs.setString('verification_status', verificationStatus);
    await prefs.setString(
      'verification_review_note',
      verification?.reviewNote ?? '',
    );
    await prefs.setString('profile_name', user['name'] as String? ?? '');
    await prefs.setString('profile_email', accountEmail);
    await prefs.setStringList('profile_skills', skills);
    notifyListeners();
  }

  Future<void> _persistSubscription([SharedPreferences? existing]) async {
    final prefs = existing ?? await SharedPreferences.getInstance();
    final expiry = _companySubscription.expiresAt;
    if (expiry == null) {
      await _removeSubscriptionKeys(prefs);
      return;
    }
    await prefs.setString(
      'company_subscription_expires_at',
      expiry.toIso8601String(),
    );
    await prefs.setString(
      'company_subscription_status',
      _companySubscription.status,
    );
    await prefs.setString(
      'company_subscription_plan',
      _companySubscription.plan ?? '',
    );
  }

  Future<void> _removeSubscriptionKeys(SharedPreferences prefs) async {
    await prefs.remove('company_subscription_expires_at');
    await prefs.remove('company_subscription_status');
    await prefs.remove('company_subscription_plan');
  }

  Future<void> signIn({
    required String email,
    required String password,
    bool remember = true,
  }) async {
    await ApiClient.instance.signIn(
      email: email,
      password: password,
      remember: remember,
    );
    await refreshFromServer();
  }

  Future<void> register({
    required String type,
    required String fullName,
    required List<String> categories,
    required String hirerOptions,
    required String businessName,
    required String registrationNumber,
    required List<String> documents,
    String? email,
    String? password,
    bool acceptedCompanyTerms = false,
    bool acceptedIndividualTerms = false,
    Map<String, dynamic> profileDetails = const {},
    Map<String, dynamic> companyDetails = const {},
    List<Map<String, String>>? consentInputs,
    Uint8List? companyLogoBytes,
    String? companyLogoName,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (email != null && password != null) {
      final api = ApiClient.instance;
      await api.signUp(
        email: email,
        password: password,
        name: fullName,
        accountType: serverAccountType(type),
      );

      final logoKey = companyLogoBytes == null
          ? null
          : await api.uploadBytes(
              area: 'logo',
              contentType: contentTypeForDocument(
                companyLogoName ?? 'logo.png',
                companyLogoBytes,
              ),
              bytes: companyLogoBytes,
            );
      final body = <String, dynamic>{
        'accountType': serverAccountType(type),
        'fullName': fullName,
        'categories': categories,
        'hirerPreference': hirerOptions,
        ...profileDetails,
        if (type == 'Company')
          'company': {
            'legalName': businessName,
            'registrationNumber': registrationNumber,
            ...companyDetails,
            if (logoKey != null) 'logoKey': logoKey,
          },
        if ((consentInputs ?? const []).isNotEmpty) 'consents': consentInputs,
      };
      try {
        final response = await api.onboarding(body);
        if (response['user'] is Map<String, dynamic>) {
          await applyMe(response);
        }
      } catch (_) {
        await ApiClient.instance.signOut();
        throw ApiException(
          400,
          'onboarding_failed',
          'Account created but setup failed. Sign in to finish setup.',
        );
      }
    }

    accountType = type;
    accountEmail = email ?? prefs.getString('profile_email') ?? '';
    accountName = fullName;
    _companySubscription = const AccountSubscription();
    await _removeSubscriptionKeys(prefs);
    companyTermsAccepted = type == 'Company' && acceptedCompanyTerms;
    individualTermsAccepted = type != 'Company' && acceptedIndividualTerms;
    privacyPolicyAccepted = type != 'Company' && acceptedIndividualTerms;
    freelancerCategories = List.unmodifiable(categories);
    hirerPreference = hirerOptions;
    companyName = businessName;
    companyRegistration = registrationNumber;
    verificationFiles = List.unmodifiable(documents);
    isVerified = false;
    verificationSubmitted =
        type == 'Company' && documents.length >= 2 && companyTermsAccepted;
    _verificationRejected = false;
    identityPhotoBytes = null;
    selfiePhotoBytes = null;

    await prefs.setString('account_type', accountType);
    if (email != null) await prefs.setString('profile_email', email);
    if (companyTermsAccepted) {
      await prefs.setString('company_terms_version', businessSuiteTermsVersion);
      await prefs.setString(
        'company_terms_accepted_at',
        DateTime.now().toIso8601String(),
      );
      await prefs.setBool('consent_company_terms_accepted', true);
    } else {
      await prefs.remove('company_terms_version');
      await prefs.remove('company_terms_accepted_at');
      await prefs.setBool('consent_company_terms_accepted', false);
    }
    if (individualTermsAccepted) {
      await prefs.setString('individual_terms_version', individualTermsVersion);
      await prefs.setString('privacy_policy_version', privacyPolicyVersion);
      await prefs.setString('individual_terms_account_type', accountType);
      await prefs.setString(
        'individual_terms_email',
        accountEmail.toLowerCase(),
      );
      await prefs.setString(
        'individual_terms_accepted_at',
        DateTime.now().toUtc().toIso8601String(),
      );
      await prefs.setBool('consent_individual_terms_accepted', true);
      await prefs.setBool('consent_privacy_policy_accepted', true);
    } else {
      for (final key in [
        'individual_terms_version',
        'privacy_policy_version',
        'individual_terms_account_type',
        'individual_terms_email',
        'individual_terms_accepted_at',
        'consent_individual_terms_accepted',
        'consent_privacy_policy_accepted',
      ]) {
        await prefs.remove(key);
      }
    }
    await prefs.setString('profile_name', fullName);
    final profileRole = type == 'Freelancer' && categories.isNotEmpty
        ? categories.first
        : type;
    await prefs.setString('profile_role', profileRole);
    await prefs.setString('hirer_preference', hirerPreference);
    await prefs.setString('company_name', companyName);
    await prefs.setString('company_registration', companyRegistration);
    await prefs.setStringList('freelancer_categories', freelancerCategories);
    await prefs.setStringList('verification_files', verificationFiles);
    await prefs.setBool('account_verified', false);
    await prefs.setBool('verification_submitted', verificationSubmitted);
    await prefs.setBool('verification_rejected', false);
    await prefs.remove('identity_photo_base64');
    await prefs.remove('verification_selfie_base64');
    notifyListeners();
  }

  Future<void> ensurePendingAccount() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('account_type')) return;
    await register(
      type: 'Freelancer',
      fullName: prefs.getString('profile_name') ?? 'Hanna N.',
      categories: const [],
      hirerOptions: 'Freelancers',
      businessName: '',
      registrationNumber: '',
      documents: const [],
    );
  }

  Future<void> signOut() async {
    await PushTokenAdapter.instance.stop();
    try {
      await ApiClient.instance.signOut();
    } catch (_) {
      // The local session is cleared below even if the server is unreachable.
    }
    await clearLocalData();
  }

  Future<void> clearLocalData() async {
    await PushTokenAdapter.instance.stop();
    await ApiClient.instance.clearSession();
    FeedStore.instance.clear();
    await PostCommentStore.instance.clear();
    await ProfileContentStore.instance.clear();
    ActivityStore.instance.clear();
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys().toList()) {
      if (_appLevelKeys.contains(key)) continue;
      if (_accountKeys.contains(key) ||
          _accountKeyPrefixes.any((prefix) => key.startsWith(prefix))) {
        await prefs.remove(key);
      }
    }
    accountType = 'Freelancer';
    userId = '';
    platformRole = '';
    name = '';
    skills = const [];
    hirerPreference = 'Freelancers';
    companyName = '';
    companyRegistration = '';
    freelancerCategories = const [];
    verificationFiles = const [];
    identityPhotoBytes = null;
    selfiePhotoBytes = null;
    profilePhotoBytes = null;
    isVerified = false;
    verificationSubmitted = false;
    _verificationRejected = false;
    companyTermsAccepted = false;
    individualTermsAccepted = false;
    privacyPolicyAccepted = false;
    accountEmail = '';
    accountName = '';
    hasPassword = false;
    consents = null;
    onboarding = const AccountOnboarding();
    verification = null;
    organizations = const [];
    company = null;
    activeOrganizationId = null;
    _companySubscription = const AccountSubscription();
    _companyDocumentBytes.clear();
    _companyDocumentNames.clear();
    notifyListeners();
  }

  static const _appLevelKeys = {
    'app_dark_mode',
    'app_language',
    'app_text_scale',
  };

  static const _accountKeyPrefixes = [
    'profile_',
    'company_',
    'settings_',
    'verification_',
    'account_',
    'hirer_',
    'freelancer_',
    'individual_terms_',
    'privacy_policy_',
    'consent_',
    'draft_',
    'drafts_',
    'cached_',
    'comments_',
    'notifications_',
    'activity_',
    'workfolio_offer_drafts_',
  ];

  static const _accountKeys = [
    'auth_token',
    'workfolio_feedback',
    'followed_profiles',
    'activity_notifications_v1',
    'post_comments_v1',
    'profile_content_v1',
    'workfolio_local_opportunities_v1',
    'profile_content_v1_posts',
    'active_organization_id',
  ];

  Future<void> saveVerificationFiles(List<String> documents) async {
    verificationFiles = List.unmodifiable({...verificationFiles, ...documents});
    isVerified = false;
    _verificationRejected = false;
    if (accountType == 'Company') {
      verificationSubmitted =
          verificationFiles.length >= 2 && companyTermsAccepted;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('verification_files', verificationFiles);
    await prefs.setBool('account_verified', false);
    await prefs.setBool('verification_submitted', verificationSubmitted);
    await prefs.setBool('verification_rejected', false);
    notifyListeners();
  }

  Future<void> saveCompanyDocument({
    required String category,
    required String name,
    required Uint8List bytes,
  }) async {
    _companyDocumentBytes[category] = bytes;
    _companyDocumentNames[category] = name;
    verificationFiles = List.unmodifiable({
      ...verificationFiles.where((file) => !file.startsWith('$category:')),
      '$category: $name',
    });
    verificationSubmitted = false;
    _verificationRejected = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('verification_files', verificationFiles);
    await prefs.setBool('verification_submitted', false);
    await prefs.setBool('verification_rejected', false);
    notifyListeners();
  }

  Future<void> saveIdentityPhoto(Uint8List bytes) async {
    identityPhotoBytes = bytes;
    isVerified = false;
    verificationSubmitted = false;
    _verificationRejected = false;
    final prefs = await SharedPreferences.getInstance();
    // Keep preview photos in memory; never write raw identity documents to browser preferences.
    await prefs.setBool('account_verified', false);
    await prefs.setBool('verification_submitted', false);
    await prefs.setBool('verification_rejected', false);
    notifyListeners();
  }

  Future<void> saveSelfiePhoto(Uint8List bytes) async {
    selfiePhotoBytes = bytes;
    isVerified = false;
    verificationSubmitted = false;
    _verificationRejected = false;
    final prefs = await SharedPreferences.getInstance();
    // Keep preview selfies in memory; never write them to browser preferences.
    await prefs.setBool('account_verified', false);
    await prefs.setBool('verification_submitted', false);
    await prefs.setBool('verification_rejected', false);
    notifyListeners();
  }

  Future<AccountVerification?> readVerification() async {
    final rows = await ApiClient.instance.myVerification();
    Map<String, dynamic>? latest;
    for (final row in rows) {
      final subjectType = row['subjectType'] as String?;
      if (accountType == 'Company'
          ? subjectType == 'organization'
          : subjectType == 'user') {
        latest = row;
        break;
      }
    }
    if (latest == null) return verification;
    final parsed = AccountVerification.fromJson(latest);
    _applyVerification(parsed);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('account_verified', isVerified);
    await prefs.setBool('verification_submitted', verificationSubmitted);
    await prefs.setBool('verification_rejected', _verificationRejected);
    notifyListeners();
    return parsed;
  }

  void _applyVerification(AccountVerification value) {
    verification = value;
    isVerified = value.approved;
    verificationSubmitted = value.pending;
    _verificationRejected = value.rejected && !value.approved;
  }

  Future<void> submitVerification() async {
    if (accountType == 'Company') {
      if (verificationFiles.length < 2 || !companyTermsAccepted) return;
      final organizationId = activeOrganizationId ?? company?.id;
      final commercial = _companyDocumentBytes['commercial_registration'];
      final tax = _companyDocumentBytes['tax_supporting'];
      if (ApiClient.instance.isAuthenticated &&
          organizationId != null &&
          commercial != null &&
          tax != null) {
        final api = ApiClient.instance;
        final commercialKey = await api.uploadBytes(
          area: 'verification',
          contentType: contentTypeForDocument(
            _companyDocumentNames['commercial_registration'] ??
                'commercial-registration.pdf',
            commercial,
          ),
          bytes: commercial,
        );
        final taxKey = await api.uploadBytes(
          area: 'verification',
          contentType: contentTypeForDocument(
            _companyDocumentNames['tax_supporting'] ?? 'tax-supporting.pdf',
            tax,
          ),
          bytes: tax,
        );
        final result = await api.submitVerification({
          'subjectType': 'organization',
          'organizationId': organizationId,
          'documents': [
            {'category': 'commercial_registration', 'key': commercialKey},
            {'category': 'tax_supporting', 'key': taxKey},
          ],
        });
        _applyVerification(AccountVerification.fromJson(result));
      } else {
        // shortcut: file bytes are only available from the real picker; a
        // local preview keeps the pending state until they are selected.
        verificationSubmitted = true;
        isVerified = false;
        _verificationRejected = false;
      }
    } else {
      if (identityPhotoBytes == null || selfiePhotoBytes == null) return;
      if (ApiClient.instance.isAuthenticated) {
        final api = ApiClient.instance;
        final idKey = await api.uploadBytes(
          area: 'verification',
          contentType: contentTypeForImage(identityPhotoBytes!),
          bytes: identityPhotoBytes!,
        );
        final selfieKey = await api.uploadBytes(
          area: 'verification',
          contentType: contentTypeForImage(selfiePhotoBytes!),
          bytes: selfiePhotoBytes!,
        );
        final result = await api.submitVerification({
          'subjectType': 'user',
          'idPhotoKey': idKey,
          'selfieKey': selfieKey,
          'documents': const <String>[],
        });
        _applyVerification(AccountVerification.fromJson(result));
      } else {
        verificationSubmitted = true;
        isVerified = false;
        _verificationRejected = false;
      }
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('verification_submitted', verificationSubmitted);
    await prefs.setBool('account_verified', isVerified);
    await prefs.setBool('verification_rejected', _verificationRejected);
    notifyListeners();
  }

  Future<Map<String, dynamic>> acceptConsents(
    List<Map<String, String>> inputs,
  ) async {
    final response = await ApiClient.instance.acceptConsents(inputs);
    final parsed = AccountConsents.fromJson(response);
    consents = parsed;
    if (accountType == 'Company') {
      companyTermsAccepted = parsed.status.companyTermsAccepted;
    } else {
      individualTermsAccepted = parsed.status.individualTermsAccepted;
      privacyPolicyAccepted = parsed.status.privacyPolicyAccepted;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(
      'consent_company_terms_accepted',
      parsed.status.companyTermsAccepted,
    );
    await prefs.setBool(
      'consent_individual_terms_accepted',
      parsed.status.individualTermsAccepted,
    );
    await prefs.setBool(
      'consent_privacy_policy_accepted',
      parsed.status.privacyPolicyAccepted,
    );
    notifyListeners();
    return response;
  }

  Future<void> setProfilePhoto(Uint8List? bytes) async {
    profilePhotoBytes = bytes;
    if (ApiClient.instance.isAuthenticated) {
      if (companyLogoIsActive) {
        String? logoKey;
        if (bytes != null) {
          logoKey = await ApiClient.instance.uploadBytes(
            area: 'logo',
            contentType: contentTypeForImage(bytes),
            bytes: bytes,
          );
        }
        final organizationId = activeOrganizationId ?? company?.id;
        if (organizationId != null) {
          await ApiClient.instance.updateCompanyProfile(organizationId, {
            'logoKey': logoKey,
          });
        }
      } else {
        String? avatarKey;
        if (bytes != null) {
          avatarKey = await ApiClient.instance.uploadBytes(
            area: 'avatar',
            contentType: contentTypeForImage(bytes),
            bytes: bytes,
          );
        }
        await ApiClient.instance.updateProfile({'avatarKey': avatarKey});
      }
    }
    if (!companyLogoIsActive) {
      final prefs = await SharedPreferences.getInstance();
      if (bytes == null) {
        await prefs.remove('profile_photo_base64');
      } else {
        await prefs.setString('profile_photo_base64', base64Encode(bytes));
      }
    }
    notifyListeners();
  }

  bool get companyLogoIsActive => accountRole == AccountRole.company;
}
