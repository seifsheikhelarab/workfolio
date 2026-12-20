import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';
import 'business_suite.dart';
import 'feed_store.dart';
import 'individual_terms.dart';
import 'post_comment_store.dart';
import 'profile_content_store.dart';

class AccountStore extends ChangeNotifier {
  AccountStore._();

  static final AccountStore instance = AccountStore._();

  String accountType = 'Freelancer';
  String name = '';
  List<String> skills = const [];
  String hirerPreference = 'Freelancers';
  String companyName = '';
  String companyRegistration = '';
  List<String> freelancerCategories = const [];
  List<String> verificationFiles = const [];
  bool isVerified = false;
  bool verificationSubmitted = false;
  bool companyTermsAccepted = false;
  bool individualTermsAccepted = false;
  String accountEmail = '';
  String accountName = '';
  DateTime? _confirmedCompanyExpiresAt;
  Uint8List? identityPhotoBytes;
  Uint8List? selfiePhotoBytes;
  Uint8List? profilePhotoBytes;

  String get verificationStatus => isVerified
      ? 'Approved'
      : verificationSubmitted
      ? 'Pending Review'
      : 'Not Verified';
  bool get companySubscriptionActive =>
      accountType == 'Company' &&
      isVerified &&
      companyTermsAccepted &&
      verificationFiles.length >= 2 &&
      _confirmedCompanyExpiresAt != null &&
      _confirmedCompanyExpiresAt!.isAfter(DateTime.now());
  DateTime? get companySubscriptionExpiresAt => _confirmedCompanyExpiresAt;
  CompanyAccessStage get companyAccessStage {
    if (companySubscriptionActive) return CompanyAccessStage.active;
    if (!companyTermsAccepted || verificationFiles.length < 2)
      return CompanyAccessStage.applicationRequired;
    if (isVerified) return CompanyAccessStage.paymentRequired;
    return CompanyAccessStage.underReview;
  }

  bool get canEnterAccount =>
      accountType != 'Company' ||
      companyAccessStage == CompanyAccessStage.active;
  bool get canPublishOpportunities =>
      isVerified &&
      (accountType == 'Hirer' ||
          (accountType == 'Company' && companySubscriptionActive));
  bool get canPublishSocialPosts =>
      isVerified && (accountType != 'Company' || companySubscriptionActive);
  bool get canApplyForOpportunities =>
      isVerified && (accountType != 'Company' || companySubscriptionActive);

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
        verificationFiles.length < 2)
      return;
    _confirmedCompanyExpiresAt = expiresAt;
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
        verificationFiles.length < 2)
      return;
    isVerified = approved;
    verificationSubmitted = true;
    if (!approved) _confirmedCompanyExpiresAt = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('account_verified', approved);
    await prefs.setBool('verification_submitted', true);
    notifyListeners();
  }

  String get applicationRestrictionMessage => verificationSubmitted
      ? 'Verification is pending. Applications unlock after approval.'
      : 'Verify your identity before applying for opportunities.';
  String get postRestrictionMessage => verificationSubmitted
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
      _confirmedCompanyExpiresAt = null;
    }
    accountEmail = newEmail;
    accountName = prefs.getString('profile_name') ?? '';
    accountType = prefs.getString('account_type') ?? accountType;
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
        prefs.getString('company_terms_version') == businessSuiteTermsVersion;
    individualTermsAccepted =
        accountType != 'Company' &&
        prefs.getString('individual_terms_version') == individualTermsVersion &&
        prefs.getString('privacy_policy_version') == privacyPolicyVersion &&
        prefs.getString('individual_terms_account_type') == accountType &&
        prefs.getString('individual_terms_email') == accountEmail.toLowerCase();
    hirerPreference = prefs.getString('hirer_preference') ?? hirerPreference;
    companyName = prefs.getString('company_name') ?? '';
    companyRegistration = prefs.getString('company_registration') ?? '';
    freelancerCategories = prefs.getStringList('freelancer_categories') ?? [];
    verificationFiles = prefs.getStringList('verification_files') ?? [];
    isVerified = prefs.getBool('account_verified') ?? false;
    verificationSubmitted = prefs.getBool('verification_submitted') ?? false;
    final identityPhoto = prefs.getString('identity_photo_base64');
    final selfiePhoto = prefs.getString('verification_selfie_base64');
    if (identityPhoto != null) identityPhotoBytes = base64Decode(identityPhoto);
    if (selfiePhoto != null) selfiePhotoBytes = base64Decode(selfiePhoto);
    final photo = prefs.getString('profile_photo_base64');
    if (photo != null) profilePhotoBytes = base64Decode(photo);
    notifyListeners();
  }

  Future<void> refreshFromServer() async {
    final me = await ApiClient.instance.me();
    await applyMe(me);
  }

  Future<void> applyMe(Map<String, dynamic> me) async {
    final user = (me['user'] as Map<String, dynamic>?) ?? const {};
    final profile = me['profile'] as Map<String, dynamic>?;
    name = user['name'] as String? ?? name;
    accountName = name;
    accountEmail = user['email'] as String? ?? accountEmail;
    if (profile != null) {
      skills = (profile['skills'] as List<dynamic>? ?? const [])
          .cast<String>();
    }
    final organizations = (me['organizations'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();

    accountType = displayAccountType(
      user['accountType'] as String? ?? 'freelancer',
    );
    final profileStatus = profile?['verificationStatus'] as String?;
    final orgStatuses = organizations
        .map((org) => org['verificationStatus'] as String?)
        .toList();
    isVerified =
        profileStatus == 'verified' || orgStatuses.contains('verified');
    verificationSubmitted =
        profileStatus == 'pending' || orgStatuses.contains('pending');

    final firstCompany = organizations
        .where((org) => org['legalName'] != null)
        .cast<Map<String, dynamic>?>()
        .firstWhere((org) => org != null, orElse: () => null);
    if (firstCompany != null) {
      companyName = firstCompany['legalName'] as String? ?? companyName;
    }
    if (profile != null) {
      final categories = (profile['categories'] as List<dynamic>? ?? const [])
          .cast<String>();
      freelancerCategories = categories;
      hirerPreference =
          profile['hirerPreference'] as String? ?? hirerPreference;
    }

    final settings = me['settings'] as Map<String, dynamic>?;
    final prefs = await SharedPreferences.getInstance();
    if (profile != null) {
      await prefs.setString(
        'profile_role',
        profile['headline'] as String? ?? '',
      );
      await prefs.setString(
        'profile_location',
        profile['location'] as String? ?? '',
      );
      await prefs.setString(
        'profile_bio',
        profile['bio'] as String? ?? '',
      );
    }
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
    await prefs.setString('account_type', accountType);
    await prefs.setString('hirer_preference', hirerPreference);
    await prefs.setString('company_name', companyName);
    await prefs.setStringList('freelancer_categories', freelancerCategories);
    await prefs.setBool('account_verified', isVerified);
    await prefs.setBool('verification_submitted', verificationSubmitted);
    await prefs.setString('profile_name', user['name'] as String? ?? '');
    await prefs.setString('profile_email', accountEmail);
    await prefs.setStringList('profile_skills', skills);
    notifyListeners();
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

      final body = <String, dynamic>{
        'accountType': serverAccountType(type),
        'fullName': fullName,
        'categories': categories,
        'hirerPreference': hirerOptions,
        if (type == 'Company')
          'company': {
            'legalName': businessName,
            'registrationNumber': registrationNumber,
          },
      };
      try {
        await api.onboarding(body);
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
    _confirmedCompanyExpiresAt = null;
    companyTermsAccepted = type == 'Company' && acceptedCompanyTerms;
    individualTermsAccepted = type != 'Company' && acceptedIndividualTerms;
    freelancerCategories = List.unmodifiable(categories);
    hirerPreference = hirerOptions;
    companyName = businessName;
    companyRegistration = registrationNumber;
    verificationFiles = List.unmodifiable(documents);
    isVerified = false;
    verificationSubmitted =
        type == 'Company' && documents.length >= 2 && companyTermsAccepted;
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
    } else {
      await prefs.remove('company_terms_version');
      await prefs.remove('company_terms_accepted_at');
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
    } else {
      for (final key in [
        'individual_terms_version',
        'privacy_policy_version',
        'individual_terms_account_type',
        'individual_terms_email',
        'individual_terms_accepted_at',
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
    await ApiClient.instance.signOut();
    await clearLocalData();
  }

  Future<void> clearLocalData() async {
    FeedStore.instance.clear();
    await PostCommentStore.instance.clear();
    await ProfileContentStore.instance.clear();
    final prefs = await SharedPreferences.getInstance();
    for (final key in _accountKeys) {
      await prefs.remove(key);
    }
    accountType = 'Freelancer';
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
    companyTermsAccepted = false;
    individualTermsAccepted = false;
    accountEmail = '';
    accountName = '';
    _confirmedCompanyExpiresAt = null;
    notifyListeners();
  }

  static const _accountKeys = [
    'profile_name',
    'profile_email',
    'profile_skills',
    'profile_role',
    'profile_location',
    'profile_bio',
    'profile_photo_base64',
    'identity_photo_base64',
    'verification_selfie_base64',
    'verification_files',
    'account_verified',
    'verification_submitted',
    'verification_status',
    'account_type',
    'hirer_preference',
    'company_name',
    'company_registration',
    'freelancer_categories',
    'settings_push_notifications',
    'settings_email_updates',
    'settings_messages_only',
    'settings_profile_visible',
    'settings_show_availability',
    'company_terms_version',
    'company_terms_accepted_at',
    'individual_terms_version',
    'privacy_policy_version',
    'individual_terms_account_type',
    'individual_terms_email',
    'individual_terms_accepted_at',
  ];

  Future<void> saveVerificationFiles(List<String> documents) async {
    verificationFiles = List.unmodifiable({...verificationFiles, ...documents});
    isVerified = false;
    if (accountType == 'Company') {
      verificationSubmitted =
          verificationFiles.length >= 2 && companyTermsAccepted;
      _confirmedCompanyExpiresAt = null;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('verification_files', verificationFiles);
    await prefs.setBool('account_verified', false);
    await prefs.setBool('verification_submitted', verificationSubmitted);
    notifyListeners();
  }

  Future<void> saveIdentityPhoto(Uint8List bytes) async {
    identityPhotoBytes = bytes;
    isVerified = false;
    verificationSubmitted = false;
    final prefs = await SharedPreferences.getInstance();
    // Keep preview photos in memory; never write raw identity documents to browser preferences.
    await prefs.setBool('account_verified', false);
    await prefs.setBool('verification_submitted', false);
    notifyListeners();
  }

  Future<void> saveSelfiePhoto(Uint8List bytes) async {
    selfiePhotoBytes = bytes;
    isVerified = false;
    verificationSubmitted = false;
    final prefs = await SharedPreferences.getInstance();
    // Keep preview selfies in memory; never write them to browser preferences.
    await prefs.setBool('account_verified', false);
    await prefs.setBool('verification_submitted', false);
    notifyListeners();
  }

  Future<void> submitVerification() async {
    if (accountType == 'Company'
        ? verificationFiles.length < 2 || !companyTermsAccepted
        : identityPhotoBytes == null || selfiePhotoBytes == null) {
      return;
    }
    if (ApiClient.instance.isAuthenticated) {
      final api = ApiClient.instance;
      String? idKey;
      String? selfieKey;
      if (identityPhotoBytes != null) {
        idKey = await api.uploadBytes(
          area: 'verification',
          contentType: contentTypeForImage(identityPhotoBytes!),
          bytes: identityPhotoBytes!,
        );
      }
      if (selfiePhotoBytes != null) {
        selfieKey = await api.uploadBytes(
          area: 'verification',
          contentType: contentTypeForImage(selfiePhotoBytes!),
          bytes: selfiePhotoBytes!,
        );
      }
      if (idKey != null && selfieKey != null) {
        await api.submitVerification({
          'subjectType': 'user',
          'idPhotoKey': idKey,
          'selfieKey': selfieKey,
          'documents': const <String>[],
        });
      }
    }
    verificationSubmitted = true;
    isVerified = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('verification_submitted', true);
    await prefs.setBool('account_verified', false);
    notifyListeners();
  }

  Future<void> setProfilePhoto(Uint8List? bytes) async {
    profilePhotoBytes = bytes;
    if (ApiClient.instance.isAuthenticated) {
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
    final prefs = await SharedPreferences.getInstance();
    if (bytes == null) {
      await prefs.remove('profile_photo_base64');
    } else {
      await prefs.setString('profile_photo_base64', base64Encode(bytes));
    }
    notifyListeners();
  }
}
