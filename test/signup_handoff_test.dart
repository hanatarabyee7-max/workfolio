import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/data/feature_integrations.dart';
import 'package:workfolio/main.dart';
import 'package:workfolio/screens/complete_profile_screen.dart';
import 'package:workfolio/screens/feed_screen.dart';
import 'package:workfolio/screens/individual_terms_screen.dart';
import 'package:workfolio/screens/login_screen.dart';

void main() {
  for (final size in [const Size(1440, 1000), const Size(390, 844)]) {
    testWidgets('signup handoff never returns to login (${size.width}px)', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        'notification_prompt_v2_signup@example.com': true,
      });
      await AccountStore.instance.initialize();
      final integrations = FeatureIntegrations.instance;
      final status = Completer<IdentityReview>();
      var statusCalls = 0;
      integrations.submitIdentity = (_) async =>
          const IdentityReview(IdentityReviewState.pending);
      integrations.fetchIdentityStatus = () {
        statusCalls++;
        return status.future;
      };
      addTearDown(() {
        integrations.submitIdentity = null;
        integrations.fetchIdentityStatus = null;
      });
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      tester.view.display.size = size;
      addTearDown(tester.view.reset);
      addTearDown(tester.view.display.reset);

      await tester.pumpWidget(
        const WorkfolioApp(initialTextScale: 1, initialLanguage: 'English'),
      );

      Future<void> press(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.pump();
        await tester.tap(finder);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));
      }

      await press(find.text('Create an account'));
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Signup Example');
      await tester.enterText(fields.at(1), 'signup@example.com');
      await tester.enterText(fields.at(2), 'password123');
      await tester.enterText(fields.at(3), 'password123');
      await press(find.text('Create account'));
      expect(find.byType(CompleteProfileScreen), findsOneWidget);
      final route = ModalRoute.of(tester.element(find.byType(CompleteProfileScreen)));
      if (route is MaterialPageRoute) {
        expect(route.allowSnapshotting, isFalse);
      }

      await press(find.byType(DropdownButtonFormField<String>));
      await press(find.text('Hirer').last);

      Future<void> enter(String label, String value) async {
        final field = find
            .ancestor(of: find.text(label), matching: find.byType(TextField))
            .first;
        await tester.ensureVisible(field);
        await tester.enterText(field, value);
        await tester.pump();
      }

      await enter('Phone number', '01012345678');
      await enter('Professional title', 'Recruiter');
      await press(find.byKey(const ValueKey('choose-Location')));
      await tester.enterText(find.byType(TextField).last, 'Cairo');
      await tester.pump();
      await press(find.text('Cairo').last);
      await press(find.text('Continue to terms & conditions'));
      expect(find.byType(IndividualTermsScreen), findsOneWidget);
      await press(find.byKey(const ValueKey('accept-individual-terms')));
      await press(find.byKey(const ValueKey('submit-individual-terms')));

      // Hold the existing review-status request open after registration.
      // Neither login nor the feed should be exposed while entry is pending.
      for (var i = 0; i < 60 && statusCalls == 0; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(statusCalls, 1);
      expect(find.byType(CompleteProfileScreen), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
      expect(find.byType(FeedPage), findsNothing);
      expect(find.text('Opening Workfolio…'), findsOneWidget);
      expect(AccountStore.instance.individualTermsAccepted, isTrue);

      status.complete(const IdentityReview(IdentityReviewState.pending));
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.byType(LoginScreen), findsNothing);
      }
      expect(find.byType(CompleteProfileScreen), findsNothing);
      expect(find.byType(FeedPage), findsOneWidget);
      expect(statusCalls, 1);
      expect(AccountStore.instance.verificationSubmitted, isTrue);
      expect(AccountStore.instance.canPublishSocialPosts, isFalse);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
