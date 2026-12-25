import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workfolio/data/browser_bridge.dart';
import 'package:workfolio/widgets/photo_picker.dart';

void main() {
  testWidgets('Choose from photos asks for consent and denial returns to the source chooser', (tester) async {
    resetCameraPermission();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => pickWorkfolioPhoto(context),
            child: const Text('Open photo picker'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Open photo picker'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose from photos'));
    await tester.pumpAndSettle();
    expect(find.text('Allow photo access'), findsOneWidget);
    expect(find.text('Allow once'), findsOneWidget);
    expect(find.text('Allow while using the website'), findsOneWidget);
    expect(find.text('Workfolio can access only the photo you choose, not your entire photo library.'), findsOneWidget);
    await tester.tap(find.text("Don't allow"));
    await tester.pumpAndSettle();
    expect(find.text('Choose from photos'), findsOneWidget);
    expect(find.text('Take photo'), findsOneWidget);
    expect(galleryPermissionForSession, false);
    await tester.tap(find.text('Choose from photos'));
    await tester.pumpAndSettle();
    expect(find.text('Allow photo access'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
