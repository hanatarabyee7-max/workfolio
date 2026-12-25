import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/data/profile_content_store.dart';
import 'package:workfolio/screens/profile_screen.dart';
import 'package:workfolio/widgets/form_design.dart';

void main() {
  testWidgets('shared form decoration works in both themes and preserves field metadata',
      (tester) async {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      late InputDecoration decoration;
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(brightness: brightness),
        home: Scaffold(
          body: Builder(builder: (context) {
            decoration = WorkfolioFormDesign.decoration(
              context,
              const InputDecoration(
                labelText: 'Email',
                hintText: 'you@example.com',
                helperText: 'Required',
                prefixIcon: Icon(Icons.email_outlined),
                errorText: 'Enter a valid email',
              ),
            );
            return TextField(
              decoration: decoration,
              style: WorkfolioFormDesign.value(context),
            );
          }),
        ),
      ));
      expect(decoration.filled, true);
      expect(decoration.hoverColor, Colors.transparent);
      expect(decoration.focusColor, Colors.transparent);
      expect(decoration.labelStyle!.fontSize, 16);
      expect(decoration.floatingLabelStyle!.fontSize, 21);
      expect(decoration.hintStyle!.fontSize, 16);
      expect(tester.widget<TextField>(find.byType(TextField)).style!.fontSize, 17);
      expect(decoration.fillColor, brightness == Brightness.dark
          ? const Color(0xff243b54) : const Color(0xffe8f1f9));
      expect(decoration.enabledBorder, isA<UnderlineInputBorder>());
      expect(decoration.focusedBorder, isA<UnderlineInputBorder>());
      expect(decoration.errorBorder, isA<UnderlineInputBorder>());
      expect(decoration.labelText, 'Email');
      expect(decoration.hintText, 'you@example.com');
      expect(decoration.helperText, 'Required');
      expect(decoration.errorText, 'Enter a valid email');
      expect(decoration.prefixIcon, isA<Icon>());
      expect(tester.takeException(), isNull);
    }
  });

  for (final mobile in [false, true]) {
    testWidgets('Edit profile is responsive and saves unchanged data flow (mobile=$mobile)',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        'profile_name': 'Menna',
        'profile_role': 'Designer',
        'profile_location': 'Cairo',
        'profile_bio': 'My work',
      });
      await AccountStore.instance.initialize();
      await ProfileContentStore.instance.initialize();
      tester.view.physicalSize = mobile ? const Size(390, 844) : const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(MaterialApp(
        theme: mobile ? ThemeData.dark() : ThemeData.light(),
        home: const Scaffold(body: ProfilePage()),
      ));
      await tester.pumpAndSettle();
      final edit = find.text('Edit profile');
      await tester.ensureVisible(edit);
      await tester.tap(edit);
      await tester.pumpAndSettle();
      final preview = find.byKey(const ValueKey('edit-profile-preview'));
      final fields = find.byKey(const ValueKey('edit-profile-fields'));
      expect(preview, findsOneWidget);
      expect(fields, findsOneWidget);
      final previewRect = tester.getRect(preview);
      final fieldsRect = tester.getRect(fields);
      if (mobile) {
        expect(fieldsRect.top, greaterThan(previewRect.bottom));
      } else {
        expect(fieldsRect.left, greaterThan(previewRect.right));
      }
      final name = find.byKey(const ValueKey('edit-profile-Full name'));
      await tester.ensureVisible(name);
      await tester.enterText(name, 'Menna Updated');
      await tester.pump();
      expect(find.descendant(of: preview, matching: find.text('Menna Updated')), findsOneWidget);
      final save = find.text('Save changes');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect((await SharedPreferences.getInstance()).getString('profile_name'), 'Menna Updated');
      expect(preview, findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
