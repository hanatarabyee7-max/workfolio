import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/profile_content_store.dart';
import 'package:workfolio/screens/feed_screen.dart';
import 'package:workfolio/screens/jobs_screen.dart';
import 'package:workfolio/screens/login_screen.dart';
import 'package:workfolio/widgets/common.dart';

void main() {
  for (final (platform, size, phone) in [
    (TargetPlatform.iOS, const Size(390, 844), true),
    (TargetPlatform.android, const Size(844, 390), true),
    (TargetPlatform.iOS, const Size(820, 1180), false),
    (TargetPlatform.macOS, const Size(390, 844), false),
  ]) {
    testWidgets('$platform $size background policy', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      tester.view.display.size = size;
      addTearDown(tester.view.reset);
      addTearDown(tester.view.display.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: platform),
          home: const AmbientBackground(),
        ),
      );
      expect(isPhone(tester.element(find.byType(AmbientBackground))), phone);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.transientCallbackCount, phone ? 0 : greaterThan(0));
    });
  }
  testWidgets('Phone scroll and login controls', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.display.size = const Size(390, 844);
    addTearDown(tester.view.reset);
    addTearDown(tester.view.display.reset);
    Future<void> show(Widget page) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.iOS),
          home: Scaffold(body: page),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
    }

    await show(LoginScreen(onAuthenticated: () {}));
    await tester.enterText(find.byType(TextField).first, 'test@example.com');
    await tester.pump();
    expect(find.text('test@example.com'), findsOneWidget);
    final store = ProfileContentStore.instance;
    final old = store.entries;
    addTearDown(() => store.entries = old);
    store.entries = List.generate(
      100,
      (i) => ProfileContentEntry(id: 'p$i', kind: 'post', text: 'Test $i'),
    );
    await show(FeedPage(onHire: (_) {}, onJobs: () {}, onSkillTap: (_) {}));
    expect(find.byType(NewPostCard).evaluate().length, inInclusiveRange(1, 15));
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -600),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await show(const JobsPage());
    expect(find.byType(SliverList), findsWidgets);
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -400),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  });
}
