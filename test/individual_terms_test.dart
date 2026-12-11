import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/data/individual_terms.dart';
import 'package:workfolio/screens/complete_profile_screen.dart';
import 'package:workfolio/screens/individual_terms_screen.dart';
import 'package:workfolio/screens/settings_screen.dart';

void main() {
  testWidgets(
    'Recruiter must explicitly accept terms before profile is registered',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await AccountStore.instance.initialize();
      await tester.binding.setSurfaceSize(const Size(1200, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  result = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CompleteProfileScreen(
                        initialType: 'Hirer',
                        fullName: 'Recruiter Example',
                        email: 'rec@example.com',
                      ),
                    ),
                  );
                },
                child: const Text('Start'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Start'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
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
      final location = find.byKey(const ValueKey('choose-Location'));
      await tester.ensureVisible(location);
      await tester.tap(location);
      await tester.pump(const Duration(milliseconds: 350));
      await tester.enterText(find.byType(TextField).last, 'Cairo');
      await tester.pump();
      await tester.tap(find.text('Cairo').last);
      await tester.pump(const Duration(milliseconds: 350));
      final next = find.text('Continue to terms & conditions');
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(IndividualTermsScreen), findsOneWidget);
      expect(find.text('Recruiter Terms & Conditions'), findsWidgets);
      final agree = find.byKey(const ValueKey('submit-individual-terms'));
      final check = find.byKey(const ValueKey('accept-individual-terms'));
      await tester.ensureVisible(agree);
      expect(tester.widget<FilledButton>(agree).onPressed, isNull);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('individual_terms_version'), isNull);
      expect(result, isNull);
      expect(
        find.text('Privacy Policy — Private Messages & Safety'),
        findsOneWidget,
      );
      await tester.tap(
        find.descendant(
          of: find.byType(IndividualTermsScreen),
          matching: find.byType(BackButton),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(IndividualTermsScreen), findsNothing);
      expect(find.byType(CompleteProfileScreen), findsOneWidget);
      expect(result, isNull);
      await tester.ensureVisible(next);
      await tester.pump();
      await tester.tap(next);
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.ensureVisible(check);
      await tester.tap(check);
      await tester.pump();
      expect(tester.widget<FilledButton>(agree).onPressed, isNotNull);
      await tester.tap(check);
      await tester.pump();
      expect(tester.widget<FilledButton>(agree).onPressed, isNull);
      await tester.tap(check);
      await tester.pump();
      await tester.ensureVisible(agree);
      await tester.tap(agree);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(result, true);
      expect(
        prefs.getString('individual_terms_version'),
        individualTermsVersion,
      );
      expect(prefs.getString('privacy_policy_version'), privacyPolicyVersion);
      expect(prefs.getString('individual_terms_account_type'), 'Hirer');
      expect(prefs.getString('individual_terms_email'), 'rec@example.com');
      expect(AccountStore.instance.individualTermsAccepted, true);
      await AccountStore.instance.initialize();
      expect(AccountStore.instance.individualTermsAccepted, true);
    },
  );

  testWidgets('Privacy Policy is available from Settings', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SettingsPage(
            textScale: 1,
            onTextScaleChanged: (_) {},
            language: 'English',
            onLanguageChanged: (_) {},
            darkMode: false,
            onDarkModeChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final policy = find.text('Privacy Policy');
    await tester.ensureVisible(policy);
    await tester.tap(policy);
    await tester.pumpAndSettle();
    expect(find.text('1. Private conversations by default'), findsOneWidget);
    expect(find.textContaining('Without such an alert'), findsOneWidget);
  });
}
