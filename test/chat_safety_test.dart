import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/chat_safety.dart';
import 'package:workfolio/screens/messages_screen.dart';

import 'support/mock_api.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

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
    'local check only previews; the server 422 blocks and reports reach the server',
    (tester) async {
      final requests = <http.Request>[];
      installMockApi(
        requests: requests,
        conversations: [conversationFixture(id: 'c1', name: 'Sara Mohamed')],
        handler: (request) {
          if (request.method == 'POST' &&
              request.url.path.endsWith('/messages') &&
              (jsonDecode(request.body) as Map)['body'].toString().contains(
                'sample@example.com',
              )) {
            return Future.value(
              http.Response(
                jsonEncode({
                  'error': {
                    'code': 'unsafe_content',
                    'message':
                        'Message blocked: remove contact details or off-platform payment information.',
                  },
                }),
                422,
                headers: {'content-type': 'application/json'},
              ),
            );
          }
          return null;
        },
      );
      await tester.binding.setSurfaceSize(const Size(1440, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: MessagesPage())),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sara Mohamed').first);
      await tester.pumpAndSettle();

      final send = find.byTooltip('Send message');
      final input = find.byType(TextField).last;
      await tester.enterText(input, 'Hello, project is ready.');
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(find.text('Hello, project is ready.'), findsWidgets);

      await tester.enterText(input, 'Contact sample@example.com');
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(find.textContaining('Message blocked.'), findsOneWidget);
      expect(
        find.widgetWithText(Bubble, 'Contact sample@example.com'),
        findsNothing,
      );
      expect(find.text('Contact sample@example.com'), findsOneWidget);
      expect(
        requests.where(
          (request) =>
              request.method == 'POST' &&
              request.url.path.endsWith('/messages'),
        ),
        hasLength(2),
      );

      await tester.tap(find.byTooltip('Report conversation'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Harassment');
      await tester.tap(find.text('Report'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Report submitted to Workfolio'),
        findsOneWidget,
      );
      final report = requests.singleWhere(
        (request) => request.url.path.endsWith('/report'),
      );
      expect(jsonDecode(report.body), {'reason': 'Harassment'});
    },
  );
}
