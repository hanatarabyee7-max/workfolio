import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/navigation/history_routes.dart';
import 'package:workfolio/navigation/workfolio_router.dart';
import 'package:workfolio/widgets/common.dart';

void main() {
  const parser = WorkfolioRouteParser();

  test('nested views and all main sections round-trip without private form data', () async {
    final locations = [
      for (final section in Section.values)
        WorkfolioLocation(section: section, layers: const ['dialog-1']),
      const WorkfolioLocation(login: true, subview: 'signup', layers: ['complete-profile-1', 'terms-2']),
      const WorkfolioLocation(section: Section.messages, subview: 'thread-2'),
      const WorkfolioLocation(section: Section.feed, subview: 'following'),
      const WorkfolioLocation(section: Section.profile, subview: 'files'),
      const WorkfolioLocation(section: Section.workspace, subview: 'payments'),
      const WorkfolioLocation(section: Section.consultations, subview: 'detail-1'),
      const WorkfolioLocation(section: Section.search, subview: 'professionals', query: 'private search'),
    ];
    for (final location in locations) {
      final info = parser.restoreRouteInformation(location);
      expect(info.uri.toString(), isNot(contains('private search')));
      expect(await parser.parseRouteInformation(info), location);
    }
  });

  testWidgets('page, dialog and nested bottom sheet follow external history', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await AccountStore.instance.initialize();
    int submissions = 0;
    late WorkfolioRouterDelegate delegate;
    delegate = WorkfolioRouterDelegate(
      homeBuilder: (location) => Scaffold(
        body: Builder(
          key: ValueKey(location.section),
          builder: (context) {
            Future<void> openDetail() async {
              final result = await showHistoryDialog<bool>(
                context: context,
                historyName: 'detail',
                builder: (dialogContext) => AlertDialog(
                  title: const Text('Detail view'),
                  actions: [
                    TextButton(
                      onPressed: () => showHistoryBottomSheet<void>(
                        context: dialogContext,
                        historyName: 'nested-sheet',
                        builder: (_) => const SizedBox(height: 100, child: Text('Nested sheet')),
                      ),
                      child: const Text('Open sheet'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext, true),
                      child: const Text('Submit'),
                    ),
                  ],
                ),
              );
              if (result == true) submissions++;
            }

            registerHistoryReplayer(context, 'detail', (_) => openDetail());
            return Column(children: [
              Text('Page: ${location.section.name}'),
              TextButton(onPressed: openDetail, child: const Text('Open detail')),
              TextButton(onPressed: () => pushHistoryRoute<void>(
                context,
                name: 'full-page',
                standalone: true,
                createRoute: (_) => MaterialPageRoute<void>(
                  builder: (_) => const Scaffold(body: Text('Full page')),
                ),
              ), child: const Text('Open page')),
            ]);
          },
        ),
      ),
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

    RouteInformation here() => parser.restoreRouteInformation(delegate.currentConfiguration);
    Future<void> visit(RouteInformation info) async {
      await provider.didPushRouteInformation(info);
      await tester.pumpAndSettle();
    }

    final feed = here();
    await tester.tap(find.text('Open page'));
    await tester.pumpAndSettle();
    final page = here();
    expect(delegate.currentConfiguration.layers, hasLength(1));
    expect(find.text('Full page'), findsOneWidget);
    await visit(feed);
    expect(find.text('Full page'), findsNothing);
    await visit(page);
    expect(find.text('Full page'), findsOneWidget);
    await visit(feed);

    await tester.tap(find.text('Open detail'));
    await tester.pumpAndSettle();
    final detail = here();
    await tester.tap(find.text('Open sheet'));
    await tester.pumpAndSettle();
    final sheet = here();
    expect(delegate.currentConfiguration.layers, hasLength(2));
    expect(find.text('Nested sheet'), findsOneWidget);
    await visit(detail);
    expect(find.text('Nested sheet'), findsNothing);
    await visit(sheet);
    expect(find.text('Nested sheet'), findsOneWidget);
    await visit(detail);
    await visit(feed);
    expect(submissions, 0);
    expect(find.text('Detail view'), findsNothing);

    // Recreate the owner page during a multi-step history traversal.
    await visit(RouteInformation(uri: Uri.parse('/jobs')));
    await visit(feed);
    await visit(detail);
    expect(find.text('Detail view'), findsOneWidget);
    expect(submissions, 0);
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(submissions, 1);
    expect(delegate.currentConfiguration.layers, isEmpty);

    // An old submission does not execute again, and an old logged-in view
    // cannot be used to restore authenticated content after logout.
    await visit(detail);
    expect(submissions, 1);
    delegate.authenticationChanged(false);
    await tester.pumpAndSettle();
    await visit(page);
    expect(delegate.currentConfiguration.login, isTrue);
    expect(delegate.currentConfiguration.layers, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
    delegate.dispose();
  });
}
