import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/profile_options.dart';
import 'package:workfolio/data/profile_content_store.dart';
import 'package:workfolio/screens/complete_profile_screen.dart';
import 'package:workfolio/screens/profile_screen.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ProfileContentStore.instance.initialize();
  });

  test('Egyptian directory has all 27 governorates and broad choices', () {
    expect(egyptGovernorates.toSet().length, 27);
    expect(egyptUniversities.length, greaterThan(125));
    expect(egyptUniversities, contains('Cairo University'));
    expect(egyptUniversities, contains('Anglia Ruskin University – Egypt'));
    expect(academicMajors, contains('Graphic Design'));
    expect(academicMajors, contains('Computer Science'));
    expect(phoneCountries.length, greaterThan(200));
    expect(callingCode(phoneCountries.first), '+20');
    expect(
      nationalPhoneNumber(phoneCountries.first, '01012345678'),
      '1012345678',
    );
    expect(nationalPhoneNumber('Italy|39', '02123456'), '02123456');
  });

  test('portfolio files retain bytes and filename through storage, and photo compatibility is unchanged', () async {
    final store = ProfileContentStore.instance;
    final bytes = Uint8List.fromList([1, 2, 3, 4]);
    await store.addPortfolio(
      title: 'Document',
      description: 'Example',
      fileName: 'portfolio.pdf',
      fileBytes: bytes,
    );
    await store.addPortfolio(
      title: 'Photo',
      description: 'Example',
      imageBytes: bytes,
    );
    await store.initialize();
    final document = store.portfolioEntries.firstWhere(
      (entry) => entry.title == 'Document',
    );
    expect(document.fileName, 'portfolio.pdf');
    expect(document.fileBytes, bytes);
    expect(document.imageBytes, isNull);
    await store.togglePin(document.id);
    expect(store.pinnedEntries.single.fileBytes, bytes);
    expect(
      store.portfolioEntries
          .firstWhere((entry) => entry.title == 'Photo')
          .imageBytes,
      bytes,
    );
  });

  testWidgets(
    'profile form uses searchable choices, multi-select skills and a five link limit',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(
          home: CompleteProfileScreen(
            fullName: 'Example Person',
            email: 'example@example.com',
          ),
        ),
      );
      expect(find.text('Portfolio'), findsNothing);

      Future<void> open(String label) async {
        final finder = find.byKey(ValueKey('choose-$label'));
        await tester.ensureVisible(finder.first);
        await tester.tap(finder.first);
        await tester.pump(const Duration(milliseconds: 350));
      }

      Future<void> search(String label, String query, String result) async {
        await open(label);
        await tester.enterText(find.byType(TextField).last, query);
        await tester.pump();
        await tester.tap(find.text(result).last);
        await tester.pump(const Duration(milliseconds: 350));
      }

      await search('Country code', 'Saudi', 'Saudi Arabia (+966)');
      expect(find.text('+966'), findsOneWidget);
      await search('Location', 'Alexandria', 'Alexandria');
      expect(find.text('Alexandria'), findsOneWidget);

      await open('Skills');
      await tester.enterText(find.byType(TextField).last, 'Figma');
      await tester.pump();
      await tester.tap(find.text('Figma').last);
      await tester.pump();
      await tester.enterText(find.byType(TextField).last, 'Graphic Design');
      await tester.pump();
      await tester.tap(find.text('Graphic Design').last);
      await tester.pump();
      await tester.tap(find.text('Done'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('2 selected'), findsOneWidget);
      expect(find.text('Figma'), findsOneWidget);
      expect(find.text('Graphic Design'), findsOneWidget);

      await search('University', 'Cairo University', 'Cairo University');
      await search(
        'Major / field of study',
        'Computer Science',
        'Computer Science',
      );

      final plus = find.byWidgetPredicate(
        (widget) =>
            widget is IconButton && widget.tooltip == 'Add another link',
      );
      for (var i = 0; i < 4; i++) {
        await tester.ensureVisible(plus);
        await tester.tap(plus);
        await tester.pump();
      }
      expect(find.text('5/5'), findsOneWidget);
      expect(tester.widget<IconButton>(plus).onPressed, isNull);
      final remove = find
          .byWidgetPredicate(
            (widget) => widget is IconButton && widget.tooltip == 'Remove link',
          )
          .last;
      await tester.ensureVisible(remove);
      await tester.tap(remove);
      await tester.pump();
      expect(find.text('4/5'), findsOneWidget);
      await search('Website 1', 'LinkedIn', 'LinkedIn');
      Future<void> enter(String label, String value) async {
        final field = find
            .ancestor(of: find.text(label), matching: find.byType(TextField))
            .first;
        await tester.ensureVisible(field);
        await tester.enterText(field, value);
        await tester.pump();
      }

      await enter('LinkedIn URL', 'linkedin.com/in/example');
      await enter('Phone number', '501234567');
      await enter('Professional title', 'Designer');
      final account = find.byType(DropdownButtonFormField<String>);
      await tester.ensureVisible(account);
      await tester.tap(account);
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Freelancer').last);
      await tester.pump(const Duration(milliseconds: 350));
      final submit = find.text('Continue to terms & conditions');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
      final accept = find.byKey(const ValueKey('accept-individual-terms'));
      final agree = find.byKey(const ValueKey('submit-individual-terms'));
      await tester.ensureVisible(agree);
      expect(tester.widget<FilledButton>(agree).onPressed, isNull);
      await tester.ensureVisible(accept);
      await tester.tap(accept);
      await tester.pump();
      await tester.ensureVisible(agree);
      await tester.tap(agree);
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('individual_terms_account_type'), 'Freelancer');
      expect(prefs.getString('individual_terms_accepted_at'), isNotNull);
      expect(prefs.getString('privacy_policy_version'), isNotNull);
      expect(prefs.getString('profile_phone'), '+966501234567');
      expect(prefs.getString('profile_location'), 'Alexandria');
      expect(
        prefs.getStringList('profile_skills_list'),
        containsAll(['Figma', 'Graphic Design']),
      );
      expect(prefs.getString('profile_university'), 'Cairo University');
      expect(prefs.getString('profile_major'), 'Computer Science');
      expect(
        prefs.getString('profile_links'),
        'LinkedIn: https://linkedin.com/in/example',
      );
    },
  );

  testWidgets('account media includes photo and file options', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ProfilePage())),
    );
    await tester.pump();
    final upload = find.text('Upload portfolio media');
    await tester.ensureVisible(upload);
    await tester.tap(upload);
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Choose photo'), findsOneWidget);
    expect(find.text('Image • Up to 2 MB'), findsOneWidget);
    await tester.tap(find.text('Files').last);
    await tester.pump();
    expect(find.text('Choose file'), findsOneWidget);
    expect(find.text('File • Up to 2 MB'), findsOneWidget);
    expect(find.text('Image • Up to 2 MB'), findsNothing);
  });
}
