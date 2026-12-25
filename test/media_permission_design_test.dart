import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workfolio/data/browser_bridge.dart';
import 'package:workfolio/widgets/common.dart';
import 'package:workfolio/widgets/media_permission_dialog.dart';
import 'package:workfolio/widgets/photo_picker.dart';

void main() {
  for (final size in [const Size(1280, 800), const Size(360, 640)]) {
    for (final dark in [false, true]) {
      testWidgets('full-size gallery and camera design $size, dark=$dark', (
        tester,
      ) async {
        resetCameraPermission();
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              brightness: dark ? Brightness.dark : Brightness.light,
              useMaterial3: true,
            ),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(size.width < 400 ? 1.25 : 1),
              ),
              child: child!,
            ),
            home: Scaffold(
              body: Builder(
                builder: (context) => Column(
                  children: [
                    TextButton(
                      onPressed: () => pickWorkfolioPhoto(context),
                      child: const Text('Open gallery test'),
                    ),
                    TextButton(
                      onPressed: () => captureWorkfolioCamera(context, 'photo'),
                      child: const Text('Open camera test'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        final surface = find.byKey(
          const ValueKey('workfolio-media-permission-surface'),
        );
        final panel = find.byKey(
          const ValueKey('workfolio-media-permission-panel'),
        );
        void inspect(String title) {
          expect(find.byType(MediaPermissionDialog), findsOneWidget);
          expect(
            tester.getSize(surface).width,
            closeTo(size.width < 564 ? size.width - 24 : 540, .01),
          );
          expect(
            tester.widget<Dialog>(panel).backgroundColor,
            dark ? const Color(0xff192b40) : const Color(0xfff7fbff),
          );
          final heading = tester.widget<AppText>(
            find.byWidgetPredicate((w) => w is AppText && w.data == title),
          );
          expect(heading.style!.fontSize, 22.5);
          expect(heading.style!.fontWeight, FontWeight.w700);

          final allowOnce = tester.widget<OutlinedButton>(
            find.ancestor(
              of: find.text('Allow once'),
              matching: find.byType(OutlinedButton),
            ),
          );
          final deny = tester.widget<OutlinedButton>(
            find.ancestor(
              of: find.text("Don't allow"),
              matching: find.byType(OutlinedButton),
            ),
          );
          expect(allowOnce.style!.textStyle!.resolve({})!.fontSize, 15);
          expect(allowOnce.style!.minimumSize!.resolve({})!.height, 44);
          expect(
            allowOnce.style!.shape!.resolve({}),
            deny.style!.shape!.resolve({}),
          );
          expect(tester.takeException(), isNull);
        }

        await tester.tap(find.text('Open gallery test'));
        await tester.pumpAndSettle();
        expect(tester.getSize(surface).width,
          closeTo(size.width < 564 ? size.width - 24 : 540, .01));
        await tester.tap(find.text('Choose from photos'));
        await tester.pumpAndSettle();
        inspect('Allow photo access');
        await tester.ensureVisible(find.text("Don't allow"));
        await tester.tap(find.text("Don't allow"));
        await tester.pumpAndSettle();
        expect(find.text('Choose from photos'), findsOneWidget);
        expect(galleryPermissionForSession, isFalse);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();

        // The native fallback uses the same component. Denying the prompt
        // means the test never requests the real camera plugin.
        await tester.tap(find.text('Open camera test'));
        await tester.pumpAndSettle();
        inspect('Allow camera access');
        await tester.ensureVisible(find.text("Don't allow"));
        await tester.tap(find.text("Don't allow"));
        await tester.pumpAndSettle();
        expect(find.byType(MediaPermissionDialog), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
