import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/main.dart';
import 'package:workfolio/screens/login_screen.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets('identity glass surface is opaque on mobile, dark=$dark', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await AccountStore.instance.initialize();
      await tester.binding.setSurfaceSize(const Size(390, 740));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
        home: WorkfolioHome(
          textScale: 1,
          language: 'English',
          onLanguageChanged: (_) {},
          onTextScaleChanged: (_) {},
          darkMode: dark,
          onDarkModeChanged: (_) {},
        ),
      ));
      tester.widget<LoginScreen>(find.byType(LoginScreen)).onAuthenticated();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
      final surface = tester.widget<Container>(
        find.byKey(const ValueKey('identity-verification-surface')),
      );
      final decoration = surface.decoration! as BoxDecoration;
      final gradient = decoration.gradient! as LinearGradient;
      expect(gradient.colors.every((color) => color.a == 1), isTrue);
      expect(find.text('Identity verification'), findsOneWidget);
      expect(find.text('Skip for now'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
