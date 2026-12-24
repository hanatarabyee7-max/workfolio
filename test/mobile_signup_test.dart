import 'package:flutter/material.dart';
import 'package:workfolio/screens/login_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/screens/complete_profile_screen.dart';
import 'package:workfolio/screens/individual_terms_screen.dart';

void main() {
  testWidgets('iOS typing keeps the form mounted across keyboard changes', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    t.view.display.size = const Size(390, 844);
    addTearDown(t.view.reset);
    addTearDown(t.view.display.reset);
    await t.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: LoginScreen(onAuthenticated: () {}),
      ),
    );
    final email = find.byType(TextField).first;
    await t.tap(email);
    await t.pump();
    expect(t.testTextInput.isVisible, isTrue);
    final form = t.widget<Form>(find.byType(Form));
    for (final inset in [110, 220, 315]) {
      t.view.viewInsets = FakeViewPadding(bottom: inset.toDouble());
      await t.pump(const Duration(milliseconds: 16));
    }
    for (final text in ['t', 'te', 'test', 'test@example.com']) {
      t.testTextInput.enterText(text);
      await t.pump(const Duration(milliseconds: 16));
      expect(t.widget<Form>(find.byType(Form)), same(form));
      expect(find.text(text), findsOneWidget);
    }
    t.view.resetViewInsets();
    await t.pump();
  });

  for (final role in ['Hirer', 'Freelancer']) {
    testWidgets('$role open terms from phone with keyboard visible', (t) async {
      SharedPreferences.setMockInitialValues({});
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 844);
      t.view.display.size = const Size(390, 844);
      addTearDown(t.view.reset);
      addTearDown(t.view.display.reset);
      await t.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.iOS),
          home: CompleteProfileScreen(
            fullName: 'Test User',
            email: 'qa@example.com',
            initialType: role,
          ),
        ),
      );
      final next = find.text('Continue to terms & conditions');
      Future<void> press(Finder f) async {
        await t.ensureVisible(f);
        await t.pump();
        await t.tap(f);
        await t.pump();
        await t.pump(const Duration(milliseconds: 400));
      }

      await press(next);
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('Enter a valid phone number'), findsWidgets);
      Finder field(String name) => find
          .ancestor(of: find.text(name), matching: find.byType(TextField))
          .first;
      await t.enterText(field('Phone number'), '٠١٠١٢٣٤٥٦٧٨');
      await t.pump();
      expect(find.text('01012345678'), findsOneWidget);
      await press(find.byKey(const ValueKey('choose-Location')));
      await t.enterText(find.byType(TextField).last, 'Cairo');
      await t.pump();
      await press(find.text('Cairo').last);
      await t.enterText(field('Professional title'), 'Designer');
      await t.pump();
      t.view.viewInsets = const FakeViewPadding(bottom: 315);
      await t.pump();
      await press(next);
      expect(find.byType(IndividualTermsScreen), findsOneWidget);
      t.view.resetViewInsets();
      await t.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('accept-individual-terms')),
        findsOneWidget,
      );
    });
  }
}
