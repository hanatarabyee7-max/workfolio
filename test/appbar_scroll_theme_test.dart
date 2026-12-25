import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/main.dart';
import 'package:workfolio/widgets/common.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets('AppBar keeps its brand surface while scrolling (dark=$dark)', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await AccountStore.instance.initialize();
      await tester.pumpWidget(
        WorkfolioApp(
          initialTextScale: 1,
          initialLanguage: 'English',
          initialDarkMode: dark,
        ),
      );
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      final theme = dark ? app.darkTheme! : app.theme!;
      final expected = dark
          ? const Color(0xff182536)
          : const Color(0xfff5f9fd);
      expect(theme.appBarTheme.backgroundColor, expected);
      expect(theme.appBarTheme.foregroundColor, dark ? canvas : ink);
      expect(theme.appBarTheme.elevation, 0);
      expect(theme.appBarTheme.scrolledUnderElevation, 0);
      expect(theme.appBarTheme.surfaceTintColor, Colors.transparent);
      expect(theme.appBarTheme.shadowColor, Colors.transparent);

      // Exercise the actual app theme with a scrollable Scaffold, isolating
      // the AppBar from the login background and profile form's own state.
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            appBar: AppBar(title: const Text('Complete your profile')),
            body: ListView.builder(
              itemCount: 40,
              itemBuilder: (_, i) => ListTile(title: Text('Field $i')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final barMaterial = find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(Material),
      ).first;
      void expectStableBar() {
        final material = tester.widget<Material>(barMaterial);
        expect(material.color, expected);
        expect(material.elevation, 0);
        expect(material.surfaceTintColor, Colors.transparent);
        expect(material.shadowColor, Colors.transparent);
      }

      expectStableBar();
      final position = tester.state<ScrollableState>(
        find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        ).first,
      ).position;
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(position.pixels, greaterThan(0));
      expectStableBar();
      position.jumpTo(0);
      await tester.pumpAndSettle();
      expect(position.pixels, 0);
      expectStableBar();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
