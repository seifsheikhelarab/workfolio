import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AccountStore extends ChangeNotifier {
  AccountStore._();

  static final AccountStore instance = AccountStore._();

  String accountType = 'Freelancer';
  String hirerPreference = 'Freelancers';
  String companyName = '';
  String companyRegistration = '';
  List<String> freelancerCategories = const [];
  List<String> verificationFiles = const [];
  bool isVerified = false;
  bool verificationSubmitted = false;
  Uint8List? identityPhotoBytes;
  Uint8List? selfiePhotoBytes;
  Uint8List? profilePhotoBytes;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    accountType = prefs.getString('account_type') ?? accountType;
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
  }

  Future<void> register({
    required String type,
    required String fullName,
    required List<String> categories,
    required String hirerOptions,
    required String businessName,
    required String registrationNumber,
    required List<String> documents,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    accountType = type;
    freelancerCategories = List.unmodifiable(categories);
    hirerPreference = hirerOptions;
    companyName = businessName;
    companyRegistration = registrationNumber;
    verificationFiles = List.unmodifiable(documents);
    isVerified = false;
    verificationSubmitted = type == 'Company' && documents.isNotEmpty;
    identityPhotoBytes = null;
    selfiePhotoBytes = null;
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
    verificationSubmitted = true;
    isVerified = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('verification_submitted', true);
    await prefs.setBool('account_verified', false);
    notifyListeners();
  }

  Future<void> setProfilePhoto(Uint8List? bytes) async {
    profilePhotoBytes = bytes;
    final prefs = await SharedPreferences.getInstance();
    if (bytes == null) {
      await prefs.remove('profile_photo_base64');
    } else {
      await prefs.setString('profile_photo_base64', base64Encode(bytes));
    }
    notifyListeners();
  }
}
