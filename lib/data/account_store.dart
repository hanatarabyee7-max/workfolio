import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'business_suite.dart';
import 'individual_terms.dart';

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
    if (!companyTermsAccepted || verificationFiles.length < 2) {
      return CompanyAccessStage.applicationRequired;
    }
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
        verificationFiles.length < 2) {
      return;
    }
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
        verificationFiles.length < 2) {
      return;
    }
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

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final newEmail = prefs.getString('profile_email') ?? '';
    if (newEmail.toLowerCase() != accountEmail.toLowerCase()) {
      _confirmedCompanyExpiresAt = null;
    }
    accountEmail = newEmail;
    accountName = prefs.getString('profile_name') ?? '';
    accountType = prefs.getString('account_type') ?? accountType;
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

  Future<void> register({
    required String type,
    required String fullName,
    required List<String> categories,
    required String hirerOptions,
    required String businessName,
    required String registrationNumber,
    required List<String> documents,
    bool acceptedCompanyTerms = false,
    bool acceptedIndividualTerms = false,
    String? email,
  }) async {
    final prefs = await SharedPreferences.getInstance();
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
