import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/widgets/common.dart';
import 'package:workfolio/widgets/navigation.dart';

void main() {
  for (final size in [const Size(1440, 900), const Size(360, 740)]) {
    testWidgets('readable navigation labels remain usable on $size', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await AccountStore.instance.initialize();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final compact = size.width < 850;
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      Section? selection;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: TopBar(
            compact: compact,
            current: Section.feed,
            search: controller,
            onSelect: (section) => selection = section,
          ),
        ),
      ));
      for (final label in ['Feed', 'Jobs', 'Hire', 'Messages', 'Consult']) {
        final text = tester.widget<AppText>(
          find.byWidgetPredicate((w) => w is AppText && w.data == label),
        );
        expect(text.style!.fontSize, compact ? 13.5 : 15);
      }
      final consultation = find.text('Consult');
      await tester.ensureVisible(consultation);
      await tester.pumpAndSettle();
      await tester.tap(consultation);
      await tester.pumpAndSettle();
      expect(selection, Section.consultations);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
