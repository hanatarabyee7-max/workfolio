import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/data/activity_store.dart';
import 'package:workfolio/data/profile_content_store.dart';
import 'package:workfolio/screens/feed_screen.dart';
import 'package:workfolio/screens/profile_screen.dart';

void main() {
  Future<void> setupAccount({
    String type = 'Freelancer',
    bool approved = false,
    bool pending = false,
  }) async {
    SharedPreferences.setMockInitialValues({
      'account_type': type,
      'account_verified': approved,
      'verification_submitted': pending,
    });
    await AccountStore.instance.initialize();
    await ActivityStore.instance.initialize();
    await ProfileContentStore.instance.initialize();
  }

  test(
    'all account types can publish only after verification approval',
    () async {
      for (final type in ['Freelancer', 'Hirer', 'Company']) {
        await setupAccount(type: type);
        expect(AccountStore.instance.canPublishSocialPosts, isFalse);
        expect(await ProfileContentStore.instance.addPost('Blocked'), isFalse);
        await setupAccount(type: type, pending: true);
        expect(AccountStore.instance.canPublishSocialPosts, isFalse);
        expect(await ProfileContentStore.instance.addPost('Pending'), isFalse);
        expect(ProfileContentStore.instance.activityEntries, isEmpty);
        await setupAccount(type: type, approved: true);
        if (type == 'Company') {
          expect(AccountStore.instance.canPublishSocialPosts, isFalse);
          expect(
            await ProfileContentStore.instance.addPost('No subscription'),
            isFalse,
          );
          continue;
        }
        expect(AccountStore.instance.canPublishSocialPosts, isTrue);
        expect(await ProfileContentStore.instance.addPost('Approved'), isTrue);
        expect(
          ProfileContentStore.instance.activityEntries.single.text,
          'Approved',
        );
      }
    },
  );

  testWidgets('unverified account cannot open Feed post composer', (
    tester,
  ) async {
    await setupAccount();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FeedPage(onHire: (_) {}, onJobs: () {}, onSkillTap: (_) {}),
        ),
      ),
    );
    expect(find.text('Verify your identity to post'), findsOneWidget);
    await tester.tap(find.text('Verify your identity to post'));
    await tester.pump();
    expect(find.byType(Dialog), findsNothing);
    expect(
      find.text('Verify your identity before creating a post.'),
      findsOneWidget,
    );
    expect(ProfileContentStore.instance.activityEntries, isEmpty);
  });

  testWidgets('pending account cannot open profile post composer', (
    tester,
  ) async {
    await setupAccount(pending: true);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ProfilePage())),
    );
    await tester.pump();
    final create = find.text('Create post');
    await tester.ensureVisible(create);
    await tester.tap(create);
    await tester.pump();
    expect(find.byType(AlertDialog), findsNothing);
    expect(
      find.text('Verification is pending. Posting unlocks after approval.'),
      findsOneWidget,
    );
    expect(ProfileContentStore.instance.activityEntries, isEmpty);
  });

  testWidgets('approved account can open Feed post composer', (tester) async {
    await setupAccount(approved: true);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FeedPage(onHire: (_) {}, onJobs: () {}, onSkillTap: (_) {}),
        ),
      ),
    );
    final composer = find.text('Share an update or a project...');
    expect(composer, findsOneWidget);
    await tester.tap(composer);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
  });
}
