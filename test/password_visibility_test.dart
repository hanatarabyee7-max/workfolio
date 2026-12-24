import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workfolio/screens/settings/settings_detail_screens.dart';

void main() {
  testWidgets('Each password eye only toggles its own field', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SecurityScreen(arabic: false))),
    );
    final fields = find.byType(TextField);
    List<bool> hidden() => tester
        .widgetList<TextField>(fields)
        .map((field) => field.obscureText)
        .toList();
    expect(hidden(), [true, true, true]);
    for (var i = 0; i < 3; i++) {
      final eye = find.descendant(
        of: fields.at(i),
        matching: find.byType(IconButton),
      );
      await tester.tap(eye);
      await tester.pump();
      expect(hidden(), List.generate(3, (index) => index != i));
      expect(
        find.descendant(
          of: eye,
          matching: find.byIcon(Icons.visibility_outlined),
        ),
        findsOneWidget,
      );
      await tester.tap(eye);
      await tester.pump();
      expect(hidden(), [true, true, true]);
    }
  });
}
