import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/screens/profile_screen.dart';
import 'package:workfolio/screens/settings_screen.dart';

void main() {
  testWidgets('availability controls the profile badge; visibility is public', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'settings_profile_visible': false,
      'settings_show_availability': false,
    });
    await tester.binding.setSurfaceSize(const Size(1440, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Future<void> settings() async {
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
    }

    Future<void> profile() async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: ProfilePage())),
      );
      await tester.pumpAndSettle();
    }

    await settings();
    expect(find.text('Public profile'), findsNothing);
    final toggle = find.widgetWithText(SwitchListTile, 'Show availability');
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    await profile();
    expect(find.text('Available for work'), findsOneWidget);
    await settings();
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    await profile();
    expect(find.text('Available for work'), findsNothing);
  });
}
