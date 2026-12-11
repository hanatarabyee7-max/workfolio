import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/data/activity_store.dart';
import 'package:workfolio/screens/feed_screen.dart';
import 'package:workfolio/screens/jobs_screen.dart';
import 'package:workfolio/screens/login_screen.dart';
import 'package:workfolio/screens/complete_profile_screen.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ActivityStore.instance.initialize();
  });

  test('following state is persisted and observable', () async {
    await ActivityStore.instance.setFollowing('Sara Mohamed', true);
    expect(
      ActivityStore.instance.followedProfiles.value,
      contains('Sara Mohamed'),
    );
    expect(
      (await SharedPreferences.getInstance()).getStringList(
        'followed_profiles',
      ),
      contains('Sara Mohamed'),
    );
    await ActivityStore.instance.setFollowing('Sara Mohamed', false);
    expect(ActivityStore.instance.isFollowing('Sara Mohamed'), isFalse);
  });

  test(
    'verification is incomplete without required documents and companies cannot bypass payment',
    () async {
      final account = AccountStore.instance;
      await account.register(
        type: 'Company',
        fullName: 'Example',
        categories: [],
        hirerOptions: '',
        businessName: 'Example',
        registrationNumber: '123',
        documents: [],
        acceptedCompanyTerms: true,
      );
      await account.submitVerification();
      expect(account.verificationStatus, 'Not Verified');
      expect(account.canPublishOpportunities, isFalse);
      await account.saveVerificationFiles(['registration.pdf', 'tax.pdf']);
      expect(account.verificationStatus, 'Pending Review');
      expect(account.companySubscriptionActive, isFalse);
      expect(account.canPublishOpportunities, isFalse);
    },
  );

  testWidgets('signup requires four fields and opens profile completion', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(onAuthenticated: () {})),
    );
    await tester.ensureVisible(find.text('Create an account'));
    await tester.tap(find.text('Create an account'));
    await tester.pump();
    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(4));
    expect(find.text('Account type'), findsNothing);
    await tester.enterText(fields.at(0), 'Example Person');
    await tester.enterText(fields.at(1), 'example@example.com');
    await tester.enterText(fields.at(2), 'password123');
    await tester.enterText(fields.at(3), 'password123');
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(CompleteProfileScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(CompleteProfileScreen),
        matching: find.text('Example Person'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(CompleteProfileScreen),
        matching: find.text('example@example.com'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Following feed shows only followed accounts', (tester) async {
    await ActivityStore.instance.setFollowing('Sara Mohamed', true);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FeedPage(onHire: (_) {}, onJobs: () {}, onSkillTap: (_) {}),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Ahmed Mostafa'), findsOneWidget);
    await tester.tap(find.text('Following').first);
    await tester.pump();
    expect(find.text('Sara Mohamed'), findsOneWidget);
    expect(find.text('Ahmed Mostafa'), findsNothing);
  });

  testWidgets('Jobs and freelance projects have separate results', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: JobsPage())),
    );
    expect(find.text('Product Designer'), findsOneWidget);
    expect(find.text('Visual Designer'), findsNothing);
    await tester.tap(find.text('Freelance projects'));
    await tester.pump();
    expect(find.text('Visual Designer'), findsOneWidget);
    expect(find.text('Product Designer'), findsNothing);
  });
}
