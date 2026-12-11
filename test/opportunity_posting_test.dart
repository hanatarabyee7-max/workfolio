import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/data/opportunity_store.dart';
import 'package:workfolio/screens/jobs_screen.dart';
import 'package:workfolio/screens/hiring_screen.dart';

void main() {
  Future<void> account(String type, {bool verified = true}) async {
    SharedPreferences.setMockInitialValues({
      'account_type': type,
      'account_verified': verified,
      'profile_name': 'Test Hirer',
    });
    await AccountStore.instance.initialize();
    await OpportunityStore.instance.initialize();
  }

  Future<OpportunityListing?> publish(String price, {bool project = false}) =>
      OpportunityStore.instance.publish(
        title: 'Local design role',
        description: 'Design a complete website',
        category: 'Graphic design',
        skills: 'Figma',
        deadline: DateTime.now().add(const Duration(days: 10)),
        isProject: project,
        price: price,
        deliverables: 'Design files',
        requirements: 'Portfolio',
        experience: 'Junior',
        employmentType: 'Full time',
        location: 'Cairo',
      );

  test('only verified Hirer accounts can save valid priced listings', () async {
    for (final type in ['Freelancer', 'Company']) {
      await account(type);
      expect(await publish('5000'), isNull);
      expect(OpportunityStore.instance.listings, isEmpty);
    }
    await account('Hirer', verified: false);
    expect(await publish('5000'), isNull);
    await account('Hirer');
    for (final invalid in ['', '0', '-500', 'negotiable', '20.999']) {
      expect(await publish(invalid), isNull);
      expect(await publish(invalid, project: true), isNull);
    }
    expect(await publish('5000'), isNotNull);
    expect(await publish('1200.50', project: true), isNotNull);
    await OpportunityStore.instance.initialize();
    expect(OpportunityStore.instance.listings.length, 2);
    expect(OpportunityStore.instance.listings.first.priceMinor, 120050);
    expect(
      OpportunityStore.instance.listings.last.priceLabel,
      'EGP 5,000.00 / monthly',
    );
  });

  testWidgets(
    'Jobs and Hiring never expose the publish button to non-Hirer accounts',
    (tester) async {
      for (final role in ['Freelancer', 'Company']) {
        await account(role);
        await tester.pumpWidget(
          const MaterialApp(home: Scaffold(body: JobsPage())),
        );
        await tester.pump();
        expect(find.byKey(const ValueKey('post-opportunity')), findsNothing);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: HiringPage(onChoose: (_) {})),
          ),
        );
        await tester.pump();
        expect(find.byKey(const ValueKey('post-opportunity')), findsNothing);
      }
      await account('Hirer', verified: false);
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: JobsPage())),
      );
      await tester.pump();
      final button = find.byKey(const ValueKey('post-opportunity'));
      expect(find.text('Verify to post'), findsOneWidget);
      expect(tester.widget<FilledButton>(button).onPressed, isNull);
    },
  );

  testWidgets(
    'Hirer must provide a valid salary before publishing a job and it appears in Jobs',
    (tester) async {
      await account('Hirer');
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: JobsPage())),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('post-opportunity')));
      await tester.pumpAndSettle();
      expect(find.text('Salary (EGP) · Required'), findsOneWidget);
      final submit = find.byKey(const ValueKey('publish-opportunity'));
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      Future<void> enter(String key, String value) async {
        final field = find.byKey(ValueKey('opportunity-$key'));
        await tester.ensureVisible(field);
        await tester.enterText(field, value);
        await tester.pump();
      }

      await enter('price', '0');
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      await enter('price', '6500');
      expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);
      await enter('title', 'Test local job');
      await enter('description', 'Design a complete website');
      await enter('skills', 'Figma');
      await enter('experience', 'Junior');
      await enter('employment', 'Full time');
      await enter('location', 'Cairo');
      await enter('requirements', 'Portfolio');
      final deadline = find.text('Application deadline');
      await tester.ensureVisible(deadline);
      await tester.tap(deadline);
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('Test local job'), findsOneWidget);
      expect(find.text('EGP 6,500.00 / monthly'), findsOneWidget);
      expect(OpportunityStore.instance.listings.single.priceMinor, 650000);
      await tester.tap(find.text('Test local job'));
      await tester.pumpAndSettle();
      expect(find.text('Design a complete website'), findsOneWidget);
      expect(find.text('Required skills: Figma'), findsOneWidget);
    },
  );

  testWidgets(
    'project pricing is required and commission appears only for valid fee',
    (tester) async {
      await account('Hirer');
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: JobsPage(initialProjects: true)),
        ),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('post-opportunity')));
      await tester.pumpAndSettle();
      expect(find.text('Total project fee (EGP) · Required'), findsOneWidget);
      final submit = find.byKey(const ValueKey('publish-opportunity'));
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      final price = find.byKey(const ValueKey('opportunity-price'));
      await tester.ensureVisible(price);
      await tester.enterText(price, '1000');
      await tester.pump();
      expect(find.text('Workfolio commission (6%): EGP 60.00'), findsOneWidget);
      expect(
        find.text('Freelancer net earnings (94%): EGP 940.00'),
        findsOneWidget,
      );
      expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);
    },
  );
}
