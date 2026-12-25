import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/data/payment_data.dart';
import 'package:workfolio/screens/payments_screen.dart';
import 'package:workfolio/screens/project_workspace_screen.dart';
import 'package:workfolio/widgets/common.dart';

void main() {
  Future<void> setAccount({
    String type = 'Freelancer',
    bool verified = false,
  }) async {
    SharedPreferences.setMockInitialValues({
      'account_type': type,
      'account_verified': verified,
      'profile_email': 'test@example.com',
    });
    await AccountStore.instance.initialize();
    await PaymentDraftStore.instance.initialize();
  }

  test(
    'payment amounts and commission are calculated in integer minor units',
    () {
      expect(parseEgpMinor('1000'), 100000);
      expect(parseEgpMinor('99.99'), 9999);
      expect(parseEgpMinor('1.001'), isNull);
      expect(parseEgpMinor('-1'), isNull);
      expect(parseEgpMinor('0'), isNull);
      expect(projectCommissionMinor(100000), 6000);
      expect(projectNetMinor(100000), 94000);
      expect(projectNetMinor(9999) + projectCommissionMinor(9999), 9999);
      expect(companyQuote().amountMinor, 2500000);
      expect(egp(annualSubscriptionMinor), 'EGP 25,000.00');
    },
  );

  testWidgets(
    'unverified company checkout displays EGP annual price, but cannot charge',
    (tester) async {
      await setAccount(type: 'Company');
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(home: PaymentCheckoutDialog(quote: companyQuote())),
      );
      expect(find.text('EGP 25,000.00'), findsWidgets);
      expect(
        find.text(
          'Legal company verification must be approved before payment.',
        ),
        findsOneWidget,
      );
      final button = find.ancestor(
        of: find.text('Confirm payment'),
        matching: find.byWidgetPredicate((w) => w is FilledButton),
      );
      expect(tester.widget<FilledButton>(button).onPressed, isNull);
      expect(find.text('Apple Pay'), findsOneWidget);
      expect(find.text('Paymob'), findsOneWidget);
      expect(find.text('Bank transfer'), findsOneWidget);
      await tester.ensureVisible(find.text('Mobile wallet'));
      await tester.tap(find.text('Mobile wallet'));
      await tester.pump();
      expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
    },
  );

  testWidgets(
    'project checkout shows the 6% commission and net amount, not a fabricated payment',
    (tester) async {
      await setAccount(type: 'Hirer', verified: true);
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(
          home: PaymentCheckoutDialog(
            quote: PaymentQuote(
              purpose: PaymentPurpose.project,
              title: 'Logo',
              recipient: 'Mariam',
              amountMinor: 100000,
            ),
          ),
        ),
      );
      expect(find.text('EGP 60.00'), findsOneWidget);
      expect(find.text('EGP 940.00'), findsOneWidget);
      expect(
        find.text(
          'Payment is available only after an official offer is accepted by the client.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'No payment provider is connected. No money will be charged.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'valid official offer is saved locally and opens payment review',
    (tester) async {
      await setAccount(type: 'Hirer', verified: true);
      tester.view.physicalSize = const Size(1200, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showOfferDraft(context, 'Mariam Hassan'),
                child: const Text('Hire'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Hire'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      final values = [
        'Logo project',
        'Create a logo',
        '1000',
        'SVG and PNG',
        'Two revisions',
      ];
      for (var i = 0; i < values.length; i++) {
        await tester.ensureVisible(fields.at(i));
        await tester.enterText(fields.at(i), values[i]);
      }
      await tester.ensureVisible(find.text('Select deadline'));
      await tester.tap(find.text('Select deadline'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save & review payment'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(PaymentCheckoutDialog), findsOneWidget);
      expect(find.text('Logo project'), findsOneWidget);
      expect(PaymentDraftStore.instance.drafts.single.agreedMinor, 100000);
      await PaymentDraftStore.instance.initialize();
      expect(
        PaymentDraftStore.instance.drafts.single.recipient,
        'Mariam Hassan',
      );
    },
  );

  testWidgets(
    'checkout opens as a closeable popup on mobile and allows selection',
    (tester) async {
      await setAccount(type: 'Hirer', verified: true);
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => openPaymentCheckout(
                  context,
                  const PaymentQuote(
                    purpose: PaymentPurpose.project,
                    title: 'Logo',
                    recipient: 'Mariam',
                    amountMinor: 100000,
                  ),
                ),
                child: const Text('Review checkout'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Review checkout'));
      await tester.pumpAndSettle();
      expect(find.byType(PaymentCheckoutDialog), findsOneWidget);
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('Choose payment method'), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const ValueKey('payment-method-Apple Pay')),
      );
      await tester.tap(find.byKey(const ValueKey('payment-method-Apple Pay')));
      await tester.pump();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('payment-method-Apple Pay')),
          matching: find.byIcon(Icons.radio_button_checked),
        ),
        findsOneWidget,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('payment-method-Paymob')),
      );
      await tester.tap(find.byKey(const ValueKey('payment-method-Paymob')));
      await tester.pump();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('payment-method-Paymob')),
          matching: find.byIcon(Icons.radio_button_checked),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(PaymentCheckoutDialog), findsNothing);
      expect(find.text('Review checkout'), findsOneWidget);
    },
  );

  testWidgets(
    'payment center includes local project previews and subscription for companies',
    (tester) async {
      await setAccount(type: 'Company');
      final draft = OfferDraft(
        id: '1',
        recipient: 'Mariam',
        title: 'Website',
        description: 'Design',
        deliverables: 'Figma',
        terms: 'Review',
        deadline: DateTime(2027, 1, 1),
        agreedMinor: 100000,
      );
      await PaymentDraftStore.instance.save(draft);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: PaymentCenter())),
        ),
      );
      await tester.pump();
      expect(find.text('Business Suite Pro'), findsOneWidget);
      expect(find.text('Sponsored job advertisements'), findsOneWidget);
      expect(find.text('Website'), findsOneWidget);
      expect(find.text('Transaction history'), findsOneWidget);
    },
  );
  testWidgets('payment backdrop fills the viewport in both themes', (tester) async {
    await setAccount();
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final mode in [ThemeMode.dark, ThemeMode.light]) {
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData.light(),
        darkTheme: ThemeData.dark(),
        themeMode: mode,
        home: const PaymentCenterScreen(),
      ));
      await tester.pump();
      final background = tester.getRect(find.byType(AmbientBackground));
      expect(background.bottom, closeTo(1000, .01));
      expect(background.width, closeTo(1280, .01));
      expect(background.top, closeTo(tester.getRect(find.byType(AppBar)).bottom, .01));
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

}
