import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/data/profile_content_store.dart';
import 'package:workfolio/data/feature_integrations.dart';

void main() {
  test('individual needs front, back and selfie and remains blocked after submit', () async {
    SharedPreferences.setMockInitialValues({'account_type':'Freelancer'});
    final account = AccountStore.instance;
    await account.initialize();
    await account.saveIdentityPhoto(Uint8List.fromList([1]));
    await account.saveSelfiePhoto(Uint8List.fromList([2]));
    await account.submitVerification();
    expect(account.verificationSubmitted, isFalse);
    await account.saveIdentityBackPhoto(Uint8List.fromList([3]));
    expect(account.selfiePhotoBytes, isNull);
    await account.saveSelfiePhoto(Uint8List.fromList([4]));
    await account.submitVerification();
    expect(account.verificationSubmitted, isTrue);
    expect(account.canPublishSocialPosts, isFalse);
    expect(account.identityPhotoBytes, isNull);
    expect(account.identityBackPhotoBytes, isNull);
    expect(account.selfiePhotoBytes, isNull);
  });

  test('connected reviewer receives three photos and only trusted status unlocks posts', () async {
    SharedPreferences.setMockInitialValues({'account_type':'Freelancer', 'profile_email':'example@example.test'});
    final service = FeatureIntegrations.instance;
    addTearDown(() {
      service.submitIdentity = null;
      service.fetchIdentityStatus = null;
    });
    IdentityCapture? received;
    IdentityReviewState status = IdentityReviewState.pending;
    service.submitIdentity = (photos) async {
      received = photos;
      return const IdentityReview(IdentityReviewState.pending);
    };
    service.fetchIdentityStatus = () async => IdentityReview(status);
    final account = AccountStore.instance;
    await account.initialize();
    await account.saveIdentityPhoto(Uint8List.fromList([11]));
    await account.saveIdentityBackPhoto(Uint8List.fromList([12]));
    await account.saveSelfiePhoto(Uint8List.fromList([13]));
    await account.submitVerification();
    expect(received!.front, [11]);
    expect(received!.back, [12]);
    expect(received!.selfie, [13]);
    expect(account.canPublishSocialPosts, false);
    status = IdentityReviewState.verified;
    await account.refreshIdentityReview();
    expect(account.canPublishSocialPosts, true);
    status = IdentityReviewState.rejected;
    await account.refreshIdentityReview();
    expect(account.canPublishSocialPosts, false);
  });

  test('replacement retains entry id, metadata, and original on invalid replacement', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ProfileContentStore.instance;
    await store.initialize();
    await store.addPortfolio(title:'CV',description:'Resume',fileName:'old.pdf',fileBytes:Uint8List.fromList([1]));
    final id = store.entries.single.id;
    await store.togglePin(id);
    await expectLater(store.replacePortfolio(id,fileName:'bad.pdf',fileBytes:Uint8List(0)),throwsStateError);
    expect(store.entries.single.fileName,'old.pdf');
    await store.replacePortfolio(id,fileName:'new.pdf',fileBytes:Uint8List.fromList([2]));
    expect(store.entries.single.id,id);
    expect(store.entries.single.pinned,true);
    expect(store.entries.single.title,'CV');
    expect(store.entries.single.fileName,'new.pdf');
    await store.initialize();
    expect(store.entries.single.fileName,'new.pdf');
  });
}
