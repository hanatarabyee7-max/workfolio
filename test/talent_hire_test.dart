import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/activity_store.dart';
import 'package:workfolio/screens/talent_profile_screen.dart';

void main() {
  testWidgets(
    'profile offers Hire alongside Follow and Message for the viewed talent',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await ActivityStore.instance.initialize();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TalentProfile(
              name: 'Mariam Hassan',
              onMessage: () {},
              onBack: () {},
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Follow'), findsOneWidget);
      expect(find.text('Message'), findsOneWidget);
      expect(find.text('Hire'), findsOneWidget);
      await tester.ensureVisible(find.text('Hire'));
      await tester.tap(find.text('Hire'));
      await tester.pumpAndSettle();
      expect(find.text('Official offer draft · Mariam Hassan'), findsOneWidget);
    },
  );
}
