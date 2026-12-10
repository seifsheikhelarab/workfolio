import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';
import 'feed_store.dart';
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
  String verificationStatus = 'unverified';
  Uint8List? identityPhotoBytes;
  Uint8List? selfiePhotoBytes;
  Uint8List? profilePhotoBytes;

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
    accountType = prefs.getString('account_type') ?? accountType;
    name = prefs.getString('profile_name') ?? name;
    skills = prefs.getStringList('profile_skills') ?? skills;
    hirerPreference = prefs.getString('hirer_preference') ?? hirerPreference;
    companyName = prefs.getString('company_name') ?? '';
    companyRegistration = prefs.getString('company_registration') ?? '';
    freelancerCategories = prefs.getStringList('freelancer_categories') ?? [];
    verificationFiles = prefs.getStringList('verification_files') ?? [];
    isVerified = prefs.getBool('account_verified') ?? false;
    verificationSubmitted = prefs.getBool('verification_submitted') ?? false;
    verificationStatus = prefs.getString('verification_status') ?? 'unverified';
    final identityPhoto = prefs.getString('identity_photo_base64');
    final selfiePhoto = prefs.getString('verification_selfie_base64');
    if (identityPhoto != null) identityPhotoBytes = base64Decode(identityPhoto);
    if (selfiePhoto != null) selfiePhotoBytes = base64Decode(selfiePhoto);
    final photo = prefs.getString('profile_photo_base64');
    if (photo != null) profilePhotoBytes = base64Decode(photo);
  }

  Future<void> refreshFromServer() async {
    final me = await ApiClient.instance.me();
    await applyMe(me);
  }

  Future<void> applyMe(Map<String, dynamic> me) async {
    final user = (me['user'] as Map<String, dynamic>?) ?? const {};
    final profile = me['profile'] as Map<String, dynamic>?;
    name = user['name'] as String? ?? name;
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
    verificationStatus = orgStatuses.contains('verified')
        ? 'verified'
        : orgStatuses.contains('pending')
        ? 'pending'
        : profileStatus ?? 'unverified';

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
    await prefs.setString('verification_status', verificationStatus);
    await prefs.setString('profile_name', user['name'] as String? ?? '');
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
    required String email,
    required String password,
    required List<String> categories,
    required String hirerOptions,
    required String businessName,
    required String registrationNumber,
    required List<String> documents,
  }) async {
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

    accountType = type;
    freelancerCategories = List.unmodifiable(categories);
    hirerPreference = hirerOptions;
    companyName = businessName;
    companyRegistration = registrationNumber;
    verificationFiles = List.unmodifiable(documents);
    isVerified = false;
    verificationSubmitted = false;
    identityPhotoBytes = null;
    selfiePhotoBytes = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('account_type', accountType);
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
    verificationStatus = 'unverified';
    notifyListeners();
  }

  static const _accountKeys = [
    'profile_name',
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
  ];

  Future<void> saveVerificationFiles(List<String> documents) async {
    verificationFiles = List.unmodifiable({...verificationFiles, ...documents});
    isVerified = false;
    if (accountType == 'Company' && verificationFiles.isNotEmpty) {
      verificationSubmitted = true;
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
    await prefs.setString('identity_photo_base64', base64Encode(bytes));
    await prefs.setBool('account_verified', false);
    await prefs.setBool('verification_submitted', false);
    notifyListeners();
  }

  Future<void> saveSelfiePhoto(Uint8List bytes) async {
    selfiePhotoBytes = bytes;
    isVerified = false;
    verificationSubmitted = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('verification_selfie_base64', base64Encode(bytes));
    await prefs.setBool('account_verified', false);
    await prefs.setBool('verification_submitted', false);
    notifyListeners();
  }

  Future<void> submitVerification() async {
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
    } else {
      return;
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
    String? avatarKey;
    if (bytes != null) {
      avatarKey = await ApiClient.instance.uploadBytes(
        area: 'avatar',
        contentType: contentTypeForImage(bytes),
        bytes: bytes,
      );
    }
    await ApiClient.instance.updateProfile({'avatarKey': avatarKey});
    final prefs = await SharedPreferences.getInstance();
    if (bytes == null) {
      await prefs.remove('profile_photo_base64');
    } else {
      await prefs.setString('profile_photo_base64', base64Encode(bytes));
    }
    notifyListeners();
  }
}
