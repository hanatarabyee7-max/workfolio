import 'dart:typed_data';

/// The backend team installs these adapters when its authenticated API is ready.
/// No implementation or network endpoint is bundled with this frontend.
enum IdentityReviewState { notVerified, pending, verified, rejected }

class IdentityReview {
  const IdentityReview(this.state, {this.note});
  final IdentityReviewState state;
  final String? note;
}

class IdentityCapture {
  const IdentityCapture({
    required this.front,
    required this.back,
    required this.selfie,
  });
  final Uint8List front;
  final Uint8List back;
  final Uint8List selfie;
}

typedef IdentitySubmit = Future<IdentityReview> Function(IdentityCapture capture);
typedef IdentityStatus = Future<IdentityReview> Function();
typedef NotificationDelivery = Future<void> Function(bool enabled);

class FeatureIntegrations {
  FeatureIntegrations._();
  static final instance = FeatureIntegrations._();

  /// These callbacks must use the real authenticated session, not a user ID
  /// supplied by the form. Approval must be confirmed by a trusted server.
  IdentitySubmit? submitIdentity;
  IdentityStatus? fetchIdentityStatus;
  NotificationDelivery? setPushDeliveryEnabled;

  bool get verificationConnected => submitIdentity != null && fetchIdentityStatus != null;
}
