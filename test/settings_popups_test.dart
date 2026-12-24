import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/screens/settings_screen.dart';
import 'package:workfolio/screens/settings/settings_detail_screens.dart';
import 'package:workfolio/widgets/common.dart';

const _popup = ValueKey('settings-popup');
const _close = ValueKey('settings-popup-close');
const _content = ValueKey('settings-popup-content');

void main() {
  for (final dark in [false, true]) {
    for (final size in [const Size(1440, 900), const Size(390, 740)]) {
      testWidgets(
        'Settings dialogs match in ${dark ? 'dark' : 'light'} at ${size.width}',
        (tester) async {
          SharedPreferences.setMockInitialValues({});
          await tester.binding.setSurfaceSize(size);
          addTearDown(() => tester.binding.setSurfaceSize(null));
          await tester.pumpWidget(
            MaterialApp(
              theme: ThemeData(
                brightness: dark ? Brightness.dark : Brightness.light,
              ),
              home: Scaffold(
                body: SettingsPage(
                  textScale: 1,
                  onTextScaleChanged: (_) {},
                  language: 'English',
                  onLanguageChanged: (_) {},
                  darkMode: dark,
                  onDarkModeChanged: (_) {},
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          for (final label in [
            'Personal information',
            'Password and security',
            'Blocked users',
            'Saved talent',
            'Saved posts',
            'Privacy Policy',
            'Help center',
            'Send feedback',
            'About Workfolio',
            'Delete account',
            'Log out',
          ]) {
            final target = find.text(label).first;
            await tester.ensureVisible(target);
            await tester.tap(target);
            await tester.pumpAndSettle();
            final dialog = find.byKey(_popup);
            expect(dialog, findsOneWidget, reason: label);
            final popup = tester.widget<Dialog>(dialog);
            expect(popup.backgroundColor!.a, 1);
            final scroll = find.byKey(_content);
            expect(scroll, findsOneWidget);
            expect(
              tester.getSize(scroll).width,
              size.width > 720 ? 720 : size.width - 32,
            );
            expect(
              find.descendant(of: dialog, matching: find.byType(GlassSurface)),
              findsNothing,
            );
            expect(
              find.descendant(
                of: dialog,
                matching: find.byType(AmbientBackground),
              ),
              findsNothing,
            );
            expect(tester.takeException(), isNull, reason: label);
            if (label == 'Help center') {
              await tester.tap(find.text('How do I edit my profile?'));
              await tester.pumpAndSettle();
              expect(find.textContaining('Open Settings'), findsOneWidget);
            }
            if (label == 'Delete account') {
              await tester.ensureVisible(find.text('Continue'));
              await tester.tap(find.text('Continue'));
              await tester.pumpAndSettle();
              expect(find.byType(SettingsPopup), findsOneWidget);
              expect(find.text('Confirm deletion request'), findsOneWidget);
            }
            await tester.tap(find.byKey(_close));
            await tester.pumpAndSettle();
            expect(dialog, findsNothing);
          }
        },
      );
    }
  }
}
