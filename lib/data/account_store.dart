import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'business_suite.dart';
import 'feature_integrations.dart';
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
  Uint8List? identityBackPhotoBytes;
  bool verificationRejected = false;
  String? verificationReviewNote;
  Uint8List? selfiePhotoBytes;
  Uint8List? profilePhotoBytes;
  Uint8List? coverPhotoBytes;
  String get verificationStatus => isVerified
      ? 'Approved'
      : verificationRejected
      ? 'Rejected'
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
    clearVerificationPhotos();
    verificationRejected = false;
    verificationReviewNote = null;
    await prefs.remove('identity_photo_base64');
    await prefs.remove('verification_selfie_base64');
    if (FeatureIntegrations.instance.verificationConnected && accountType != 'Company') { isVerified = false; verificationSubmitted = false; }
    final photo = prefs.getString('profile_photo_base64');
    profilePhotoBytes = photo == null ? null : base64Decode(photo);
    final cover = prefs.getString('profile_cover_base64');
    coverPhotoBytes = cover == null ? null : base64Decode(cover);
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
    final nextEmail = email ?? prefs.getString('profile_email') ?? '';
    if (nextEmail.toLowerCase() != accountEmail.toLowerCase()) {
      profilePhotoBytes = null;
      coverPhotoBytes = null;
      await prefs.remove('profile_photo_base64');
      await prefs.remove('profile_cover_base64');
    }
    accountEmail = nextEmail;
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
    clearVerificationPhotos();
    verificationRejected = false;
    verificationReviewNote = null;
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
    identityBackPhotoBytes = null;
    selfiePhotoBytes = null;
    isVerified = false;
    verificationSubmitted = false;
    final prefs = await SharedPreferences.getInstance();
    // Keep preview photos in memory; never write raw identity documents to browser preferences.
    await prefs.setBool('account_verified', false);
    await prefs.setBool('verification_submitted', false);
    notifyListeners();
  }

  Future<void> saveIdentityBackPhoto(Uint8List bytes) async {
    identityBackPhotoBytes = bytes;
    selfiePhotoBytes = null;
    notifyListeners();
  }

  void clearVerificationPhotos() {
    identityPhotoBytes = null;
    identityBackPhotoBytes = null;
    selfiePhotoBytes = null;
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
        : identityPhotoBytes == null || identityBackPhotoBytes == null || selfiePhotoBytes == null) {
      return;
    }
    if (accountType != 'Company') {
      final captures = [identityPhotoBytes!, identityBackPhotoBytes!, selfiePhotoBytes!];
      if (captures.any((image) => image.isEmpty || image.length > 5 * 1024 * 1024)) {
        throw StateError('Retake a clear photo under 5 MB.');
      }
      if (listEquals(captures[0], captures[1]) ||
          listEquals(captures[0], captures[2]) ||
          listEquals(captures[1], captures[2])) {
        throw StateError('Use a different photo for each verification step.');
      }
    }
    final service = FeatureIntegrations.instance;
    if (service.verificationConnected && accountType != 'Company') {
      final owner = accountEmail;
      final result = await service.submitIdentity!(IdentityCapture(
        front: identityPhotoBytes!,
        back: identityBackPhotoBytes!,
        selfie: selfiePhotoBytes!,
      ));
      if (owner != accountEmail) throw StateError('Account changed during submission');
      if (result.state != IdentityReviewState.pending) {
        throw StateError('The server did not accept this review request as pending');
      }
    }
    verificationRejected = false;
    verificationSubmitted = true;
    isVerified = false;
    clearVerificationPhotos();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('verification_submitted', true);
    await prefs.setBool('account_verified', false);
    notifyListeners();
  }

  /// Apply only status returned by the authenticated backend adapter.
  /// An unconnected frontend remains in local preview mode.
  Future<void> refreshIdentityReview() async {
    final service = FeatureIntegrations.instance;
    if (!service.verificationConnected || accountType == 'Company') return;
    final owner = accountEmail;
    final result = await service.fetchIdentityStatus!();
    if (owner != accountEmail) return;
    isVerified = result.state == IdentityReviewState.verified;
    verificationSubmitted = result.state == IdentityReviewState.pending;
    verificationRejected = result.state == IdentityReviewState.rejected;
    verificationReviewNote = result.note;
    // Connected approvals must be re-read from the server; never persist an
    // editable browser preference as verified authority.
    notifyListeners();
  }

  Future<void> setCoverPhoto(Uint8List? bytes) async {
    if (bytes != null && (bytes.isEmpty || bytes.length > 2 * 1024 * 1024)) {
      throw StateError('Choose a cover photo under 2 MB');
    }
    final prefs = await SharedPreferences.getInstance();
    if (bytes == null) {
      await prefs.remove('profile_cover_base64');
    } else if (!await prefs.setString('profile_cover_base64', base64Encode(bytes))) {
      throw StateError('Could not save cover');
    }
    coverPhotoBytes = bytes;
    notifyListeners();
  }

  Future<void> setProfilePhoto(Uint8List? bytes) async {
    if (bytes != null && (bytes.isEmpty || bytes.length > 2 * 1024 * 1024)) {
      throw StateError('Choose a profile photo under 2 MB');
    }
    final prefs = await SharedPreferences.getInstance();
    if (bytes == null) {
      await prefs.remove('profile_photo_base64');
    } else {
      if (!await prefs.setString('profile_photo_base64', base64Encode(bytes))) throw StateError('Could not save image');
    }
    profilePhotoBytes = bytes;
    notifyListeners();
  }
}

