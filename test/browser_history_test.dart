import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/data/app_data.dart';
import 'package:workfolio/data/preview_social_store.dart';
import 'package:workfolio/navigation/workfolio_router.dart';
import 'package:workfolio/screens/settings/privacy_popups.dart';
import 'package:workfolio/widgets/common.dart';

void main() {
  const parser = WorkfolioRouteParser();

  test('route paths round-trip main sections, profiles and settings popups', () async {
    final locations = [
      for (final section in Section.values) WorkfolioLocation(section: section),
      WorkfolioLocation(section: Section.feed, talentId: profilesData.keys.first),
      const WorkfolioLocation(section: Section.jobs, projects: true, query: 'UI'),
      const WorkfolioLocation(section: Section.search, query: 'Design'),
      for (final popup in SettingsPrivacyPopup.values)
        WorkfolioLocation(section: Section.settings, popup: popup),
      const WorkfolioLocation(login: true),
    ];
    for (final location in locations) {
      final info = parser.restoreRouteInformation(location);
      expect(await parser.parseRouteInformation(info), location);
    }
  });

  testWidgets('external Back and Forward restore pages and dialogs', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await AccountStore.instance.initialize();
    await PreviewSocialStore.instance.initialize('history@example.com');
    final delegate = WorkfolioRouterDelegate(
      homeBuilder: (location) => Scaffold(body: Text('Page: ${location.section.name}')),
    );
    delegate.authenticationChanged(true);
    final provider = PlatformRouteInformationProvider(
      initialRouteInformation: RouteInformation(uri: Uri.parse('/feed')),
    );
    await tester.pumpWidget(MaterialApp.router(
      routeInformationProvider: provider,
      routeInformationParser: parser,
      routerDelegate: delegate,
    ));
    await tester.pumpAndSettle();

    Future<void> visit(String path) async {
      await provider.didPushRouteInformation(RouteInformation(uri: Uri.parse(path)));
      await tester.pumpAndSettle();
    }

    delegate.open(const WorkfolioLocation(section: Section.jobs));
    await tester.pumpAndSettle();
    expect(find.text('Page: jobs'), findsOneWidget);
    await visit('/feed');
    expect(find.text('Page: feed'), findsOneWidget);
    await visit('/jobs');
    expect(find.text('Page: jobs'), findsOneWidget);

    await visit('/settings');
    const popupKey = ValueKey('settings-popup');
    for (final popup in SettingsPrivacyPopup.values) {
      delegate.open(WorkfolioLocation(section: Section.settings, popup: popup));
      await tester.pumpAndSettle();
      expect(find.byKey(popupKey), findsOneWidget);
      expect(tester.widget<Dialog>(find.byKey(popupKey)).backgroundColor!.a, 1);
      await visit('/settings');
      expect(find.byKey(popupKey), findsNothing);
      await visit('/settings/${popup.slug}');
      expect(find.byKey(popupKey), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('settings-popup-close')));
      await tester.pumpAndSettle();
      expect(find.byKey(popupKey), findsNothing);
      expect(delegate.currentConfiguration.popup, isNull);
    }

    delegate.authenticationChanged(false);
    await tester.pumpAndSettle();
    await visit('/settings/saved-posts');
    expect(delegate.currentConfiguration.login, isTrue);
    expect(find.byKey(popupKey), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
    delegate.dispose();
  });
}
