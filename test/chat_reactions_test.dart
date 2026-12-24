import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/message_store.dart';
import 'package:workfolio/screens/messages_screen.dart';

import 'support/mock_api.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    MessageInboxStore.instance.clear();
  });

  for (final size in [const Size(1440, 900), const Size(390, 800)]) {
    testWidgets('reactions and replies work at ${size.width}px', (
      tester,
    ) async {
      installMockApi(
        conversations: [
          conversationFixture(id: 'c1', name: 'Mariam Hassan'),
          conversationFixture(id: 'c2', name: 'Omar Samir'),
        ],
        threads: {
          'c1': [
            messageFixture(
              id: 'm1',
              conversationId: 'c1',
              body: 'Hi Hanna! Are you free to talk?',
            ),
            messageFixture(
              id: 'm2',
              conversationId: 'c1',
              body: 'Sure, tell me more.',
              mine: true,
            ),
          ],
          'c2': [
            messageFixture(
              id: 'm3',
              conversationId: 'c2',
              body: 'Hello from Omar',
            ),
          ],
        },
      );
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: MessagesPage())),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mariam Hassan').first);
      await tester.pumpAndSettle();
      final react = find.byKey(const ValueKey('chat-react-0'));
      final reply = find.byKey(const ValueKey('chat-reply-0'));
      final chip = find.byKey(const ValueKey('chat-reaction-0'));
      await tester.ensureVisible(react);
      await tester.tap(react);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Love'));
      await tester.pumpAndSettle();
      expect(chip, findsOneWidget);
      expect(
        find.descendant(of: chip, matching: find.text('❤️ 1')),
        findsOneWidget,
      );
      await tester.tap(react);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Laugh'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: chip, matching: find.text('😂 1')),
        findsOneWidget,
      );
      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(chip, findsNothing);

      await tester.tap(reply);
      await tester.pumpAndSettle();
      final preview = find.byKey(const ValueKey('chat-reply-preview'));
      expect(preview, findsOneWidget);
      expect(find.text('Replying to Mariam Hassan'), findsOneWidget);
      await tester.tap(find.byTooltip('Cancel reply'));
      await tester.pumpAndSettle();
      expect(preview, findsNothing);
      await tester.tap(reply);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).last,
        'Thanks for reaching out!',
      );
      await tester.tap(find.byTooltip('Send message'));
      await tester.pumpAndSettle();
      expect(preview, findsNothing);
      final sent = find.widgetWithText(Bubble, 'Thanks for reaching out!');
      expect(sent, findsOneWidget);
      final bubble = tester.widget<Bubble>(sent);
      expect(bubble.replyAuthor, 'Mariam Hassan');
      expect(bubble.replyText, startsWith('Hi Hanna!'));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('reply drafts stay with their conversation', (tester) async {
    installMockApi(
      conversations: [
        conversationFixture(id: 'c1', name: 'Mariam Hassan'),
        conversationFixture(id: 'c2', name: 'Omar Samir'),
      ],
      threads: {
        'c1': [
          messageFixture(
            id: 'm1',
            conversationId: 'c1',
            body: 'Hi Hanna! Are you free to talk?',
          ),
        ],
        'c2': [
          messageFixture(
            id: 'm2',
            conversationId: 'c2',
            body: 'Hello from Omar',
          ),
        ],
      },
    );
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: MessagesPage())),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mariam Hassan').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('chat-reply-0')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Draft for Mariam');
    await tester.tap(find.text('Omar Samir').first);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('chat-reply-preview')), findsNothing);
    expect(
      tester.widget<TextField>(find.byType(TextField).last).controller!.text,
      isEmpty,
    );
    await tester.tap(find.text('Mariam Hassan').first);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('chat-reply-preview')), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField).last).controller!.text,
      'Draft for Mariam',
    );
  });
}
