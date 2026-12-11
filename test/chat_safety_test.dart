import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workfolio/data/chat_safety.dart';
import 'package:workfolio/screens/messages_screen.dart';

void main() {
  test('safety checks detect external contacts and payment details', () {
    expect(
      checkChatMessage('Call me at +20 101 234 5678'),
      ChatSafetyReason.externalContact,
    );
    expect(checkChatMessage('٠١٠١٢٣٤٥٦٧٨'), ChatSafetyReason.externalContact);
    expect(
      checkChatMessage('email me at sample@example.com'),
      ChatSafetyReason.externalContact,
    );
    expect(
      checkChatMessage('https://wa.me/201012345678'),
      ChatSafetyReason.externalContact,
    );
    expect(
      checkChatMessage('IBAN EG12345678901234567890123456789'),
      ChatSafetyReason.paymentDetails,
    );
    expect(
      checkChatMessage('Our deadline is 12/12/2026. Budget EGP 5000.'),
      isNull,
    );
  });

  testWidgets(
    'chat blocks external contacts and creates local alert; report also works',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: MessagesPage())),
      );
      await tester.pumpAndSettle();
      final send = find.byTooltip('Send message');
      final input = find.byType(TextField).last;
      await tester.enterText(input, 'Hello, project is ready.');
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(find.text('Hello, project is ready.'), findsWidgets);
      await tester.enterText(input, 'Contact sample@example.com');
      await tester.tap(send);
      await tester.pump();
      expect(find.textContaining('Message blocked.'), findsOneWidget);
      expect(
        find.textContaining('Safety alert recorded in this preview'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(Bubble, 'Contact sample@example.com'),
        findsNothing,
      );
      await tester.tap(find.byTooltip('Report conversation'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Report'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(
        find.textContaining('Report alert created locally'),
        findsOneWidget,
      );
    },
  );
}
