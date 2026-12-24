import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_role.dart';
import 'package:workfolio/data/activity_store.dart';
import 'package:workfolio/data/api_client.dart';
import 'package:workfolio/data/business_suite.dart';
import 'package:workfolio/data/feed_store.dart';
import 'package:workfolio/data/message_store.dart';
import 'package:workfolio/data/push_token.dart';
import 'package:workfolio/data/realtime_service.dart';
import 'package:workfolio/screens/messages_screen.dart';
import 'package:workfolio/screens/notifications_screen.dart';
import 'package:workfolio/screens/push_devices_screen.dart';
import 'package:workfolio/widgets/common.dart';
import 'package:workfolio/widgets/navigation.dart';

import 'support/mock_api.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    RealtimeService.instance.stop();
    ActivityStore.instance.notifications.value = const [];
    ActivityStore.instance.setServerUnread(0);
    MessageInboxStore.instance.clear();
    FeedStore.instance.realtimeRevision.value = 0;
  });

  test(
    'SSE frames parse connected, notification, message and ping across chunks',
    () async {
      final frames = [
        'event: connected\n',
        'data: {"userId":"user-1"}\n\n',
        'event: notification\n',
        'id: 2026-12-20T00:00:00.000Z\n',
        'data: {"id":"n1","kind":"like","message":"Liked your post",',
        '"targetType":"post","targetId":"post-1","readAt":null,',
        '"createdAt":"2026-12-20T00:00:00.000Z","actor":{"id":"u2","name":"Sara"}}\n\n',
        'event: message\n',
        'data: {"id":"m1","conversationId":"c1","senderId":"u2",',
        '"body":"Hello","createdAt":"2026-12-20T00:00:01.000Z","senderName":"Sara"}\n\n',
        'event: ping\n\n',
      ];
      final bytes = utf8.encode(frames.join());
      // Feed the parser arbitrary chunk boundaries, including split frames.
      final chunks = [
        for (var start = 0; start < bytes.length; start += 17)
          bytes.sublist(
            start,
            start + 17 > bytes.length ? bytes.length : start + 17,
          ),
      ];
      final events = await parseEventStream(
        Stream<List<int>>.fromIterable(chunks),
      ).toList();

      expect(events.map((event) => event.event), [
        'connected',
        'notification',
        'message',
        'ping',
      ]);
      expect(events[0].data['userId'], 'user-1');
      expect(events[1].id, '2026-12-20T00:00:00.000Z');
      expect(events[1].data['actor']['name'], 'Sara');
      expect(events[2].data['conversationId'], 'c1');
      expect(events[3].data, isEmpty);
    },
  );

  testWidgets('realtime routes events into notifications, messages and feed stores', (
    tester,
  ) async {
    final controller = StreamController<List<int>>();
    RealtimeService.instance.start(
      opener: () => controller.stream,
      initialRetry: const Duration(milliseconds: 10),
    );
    await tester.pump();

    controller.add(
      utf8.encode(
        'event: connected\ndata: {"userId":"user-1"}\n\n'
        'event: notification\ndata: {"id":"n1","kind":"like","message":"Liked your post",'
        '"targetType":"post","targetId":"post-1","readAt":null,'
        '"createdAt":"2026-12-20T00:00:00.000Z","actor":{"id":"u2","name":"Sara"}}\n\n'
        'event: message\ndata: {"id":"m1","conversationId":"c1","senderId":"u2",'
        '"body":"Hello","createdAt":"2026-12-20T00:00:01.000Z","senderName":"Sara"}\n\n',
      ),
    );
    await tester.pump();

    expect(RealtimeService.instance.connected.value, isTrue);
    expect(ActivityStore.instance.unreadCount.value, 1);
    expect(ActivityStore.instance.notifications.value.single.id, 'n1');
    expect(
      MessageInboxStore.instance.lastMessage.value?['conversationId'],
      'c1',
    );
    expect(FeedStore.instance.realtimeRevision.value, 1);

    RealtimeService.instance.stop();
    await controller.close();
  });

  testWidgets('realtime reconnects with backoff and stops cleanly', (
    tester,
  ) async {
    var opens = 0;
    RealtimeService.instance.start(
      opener: () {
        opens++;
        return Stream<List<int>>.value(
          utf8.encode('event: connected\ndata: {"userId":"user-1"}\n\n'),
        );
      },
      initialRetry: const Duration(milliseconds: 10),
      maxRetry: const Duration(milliseconds: 20),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
    expect(opens, greaterThanOrEqualTo(2));

    RealtimeService.instance.stop();
    final openedBeforeStop = opens;
    await tester.pump(const Duration(milliseconds: 100));
    expect(opens, openedBeforeStop);
  });

  group('messaging API', () {
    test('creates, lists, pages, sends kinds, reads and reports', () async {
      final requests = <http.Request>[];
      installMockApi(
        requests: requests,
        conversations: [conversationFixture(id: 'c1', name: 'Sara Mohamed')],
        conversationMessages: [
          messageFixture(id: 'm1', body: 'First'),
          messageFixture(id: 'm2', body: 'Second', mine: true),
        ],
      );

      final created = await ApiClient.instance.createConversation('user-sara');
      expect(created['otherUser']['id'], 'user-sara');

      final listed = await ApiClient.instance.conversations();
      expect(listed['data'], hasLength(2));

      final thread = await ApiClient.instance.conversationMessages('c1');
      expect(thread['items'], hasLength(2));

      final text = await ApiClient.instance.sendMessage('c1', body: 'Hello');
      expect(text['kind'], 'text');
      expect(text['body'], 'Hello');
      expect(text['mine'], isTrue);

      final offer = await ApiClient.instance.sendMessage(
        'c1',
        body: 'Official offer',
        kind: 'offer',
        offerId: 'offer-1',
      );
      expect(offer['kind'], 'offer');
      expect(offer['offerId'], 'offer-1');

      await ApiClient.instance.readConversation('c1');
      final report = await ApiClient.instance.reportConversation(
        'c1',
        reason: 'Harassment',
      );
      expect(report['status'], 'open');

      final createRequest = requests.firstWhere(
        (request) =>
            request.method == 'POST' &&
            request.url.path == '/api/v1/messages/conversations',
      );
      expect(jsonDecode(createRequest.body), {'userId': 'user-sara'});
      final offerRequest = requests.lastWhere(
        (request) =>
            request.method == 'POST' &&
            request.url.path == '/api/v1/messages/conversations/c1/messages',
      );
      expect(jsonDecode(offerRequest.body), {
        'body': 'Official offer',
        'kind': 'offer',
        'offerId': 'offer-1',
      });
      final reportRequest = requests.lastWhere(
        (request) => request.url.path.endsWith('/report'),
      );
      expect(jsonDecode(reportRequest.body), {'reason': 'Harassment'});
    });

    test('message thread pages with the server cursor', () async {
      installMockApi(
        conversations: [conversationFixture(id: 'c1', name: 'Sara')],
        conversationMessages: [
          for (var index = 1; index <= 5; index++)
            messageFixture(id: 'm$index', body: 'Message $index'),
        ],
        messagePageSize: 2,
      );

      final first = await ApiClient.instance.conversationMessages('c1');
      expect((first['items'] as List).map((item) => item['body']), [
        'Message 4',
        'Message 5',
      ]);
      expect(first['nextCursor'], isNotNull);

      final older = await ApiClient.instance.conversationMessages(
        'c1',
        cursor: first['nextCursor'] as String,
      );
      expect((older['items'] as List).map((item) => item['body']), [
        'Message 2',
        'Message 3',
      ]);
    });
  });

  group('notifications API', () {
    test('paginates and marks one or all read', () async {
      installMockApi(
        notifications: [
          notificationFixture(id: 'n1'),
          notificationFixture(id: 'n2'),
          notificationFixture(id: 'n3'),
        ],
        notificationPageSize: 2,
      );

      final first = await ApiClient.instance.notifications();
      expect(first['items'], hasLength(2));
      expect(first['nextCursor'], isNotNull);
      expect(first['unread'], 3);

      final second = await ApiClient.instance.notifications(
        cursor: first['nextCursor'] as String,
      );
      expect(second['items'], hasLength(1));

      final read = await ApiClient.instance.markNotificationRead('n1');
      expect(read['unread'], 2);

      await ApiClient.instance.markNotificationsRead();
      final after = await ApiClient.instance.notifications();
      expect(after['unread'], 0);
      expect(
        (after['items'] as List).every((item) => item['readAt'] != null),
        isTrue,
      );
    });
  });

  group('push devices API', () {
    test('registers, lists and unregisters a device token', () async {
      installMockApi(devices: [deviceFixture(token: 'token-a')]);

      expect((await ApiClient.instance.devices()).single['token'], 'token-a');

      final registered = await ApiClient.instance.registerDevice(
        token: 'token-b',
        platform: 'ios',
      );
      expect(registered['token'], 'token-b');
      expect(registered['platform'], 'ios');
      expect(await ApiClient.instance.devices(), hasLength(2));

      await ApiClient.instance.unregisterDevice('token-b');
      expect((await ApiClient.instance.devices()).single['token'], 'token-a');
    });
  });

  group('messages UI', () {
    Future<void> pumpMessages(WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: MessagesPage())),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('thread loads earlier messages with the cursor', (
      tester,
    ) async {
      installMockApi(
        conversations: [conversationFixture(id: 'c1', name: 'Sara Mohamed')],
        conversationMessages: [
          messageFixture(id: 'm1', body: 'Message 1'),
          messageFixture(id: 'm2', body: 'Message 2'),
          messageFixture(id: 'm3', body: 'Message 3'),
        ],
        messagePageSize: 2,
      );
      await pumpMessages(tester);
      await tester.tap(find.text('Sara Mohamed').first);
      await tester.pumpAndSettle();

      expect(find.text('Message 3'), findsOneWidget);
      expect(find.text('Message 1'), findsNothing);

      await tester.tap(find.text('Load earlier messages'));
      await tester.pumpAndSettle();
      expect(find.text('Message 1'), findsOneWidget);
      expect(find.text('Message 3'), findsOneWidget);
    });

    testWidgets(
      'server 422 shows a blocked state and the local preview is not the authority',
      (tester) async {
        final requests = <http.Request>[];
        installMockApi(
          requests: requests,
          conversations: [conversationFixture(id: 'c1', name: 'Sara Mohamed')],
          handler: (request) {
            if (request.method == 'POST' &&
                request.url.path.endsWith('/messages')) {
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
        await pumpMessages(tester);
        await tester.tap(find.text('Sara Mohamed').first);
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byType(TextField).last,
          'Contact sample@example.com',
        );
        await tester.tap(find.byTooltip('Send message'));
        await tester.pumpAndSettle();

        expect(find.textContaining('Message blocked.'), findsOneWidget);
        expect(find.textContaining('External contact'), findsOneWidget);
        expect(
          find.widgetWithText(Bubble, 'Contact sample@example.com'),
          findsNothing,
        );
        expect(find.text('Contact sample@example.com'), findsOneWidget);
        expect(
          requests.any(
            (request) =>
                request.method == 'POST' &&
                request.url.path.endsWith('/messages'),
          ),
          isTrue,
        );
      },
    );

    testWidgets('realtime message appends to the open thread', (tester) async {
      installMockApi(
        conversations: [conversationFixture(id: 'c1', name: 'Sara Mohamed')],
      );
      await pumpMessages(tester);
      await tester.tap(find.text('Sara Mohamed').first);
      await tester.pumpAndSettle();

      MessageInboxStore.instance.applyServerEvent({
        'id': 'm9',
        'conversationId': 'c1',
        'senderId': 'user-sara',
        'senderName': 'Sara Mohamed',
        'body': 'Live hello',
        'createdAt': '2026-12-20T00:00:00.000Z',
      });
      await tester.pumpAndSettle();

      expect(find.widgetWithText(Bubble, 'Live hello'), findsOneWidget);
    });

    testWidgets('report dialog submits the reason to the server', (
      tester,
    ) async {
      final requests = <http.Request>[];
      installMockApi(
        requests: requests,
        conversations: [conversationFixture(id: 'c1', name: 'Sara Mohamed')],
      );
      await pumpMessages(tester);
      await tester.tap(find.text('Sara Mohamed').first);
      await tester.pumpAndSettle();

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
    });

    testWidgets(
      'new conversation picker searches people and creates the chat',
      (tester) async {
        final requests = <http.Request>[];
        installMockApi(
          requests: requests,
          search: searchFixture(
            professionals: [
              professionalFixture(id: 'user-sara', name: 'Sara Mohamed'),
            ],
          ),
        );
        await pumpMessages(tester);

        await tester.tap(find.byTooltip('New conversation'));
        await tester.pumpAndSettle();
        expect(find.text('Sara Mohamed'), findsOneWidget);

        await tester.tap(find.text('Sara Mohamed'));
        await tester.pumpAndSettle();

        expect(find.text('Sara Mohamed'), findsWidgets);
        final create = requests.singleWhere(
          (request) =>
              request.method == 'POST' &&
              request.url.path == '/api/v1/messages/conversations',
        );
        expect(jsonDecode(create.body), {'userId': 'user-sara'});
      },
    );
  });

  group('notifications UI', () {
    testWidgets('pages, marks one read and marks all read from server counts', (
      tester,
    ) async {
      installMockApi(
        notifications: [
          notificationFixture(id: 'n1'),
          notificationFixture(id: 'n2'),
          notificationFixture(id: 'n3', unread: false),
        ],
        notificationPageSize: 2,
      );
      await tester.binding.setSurfaceSize(const Size(1000, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: NotificationsPage())),
      );
      await tester.pumpAndSettle();

      expect(find.text('Notifications (2)'), findsOneWidget);
      expect(find.text('Load more notifications'), findsOneWidget);

      await tester.tap(find.text('Load more notifications'));
      await tester.pumpAndSettle();
      expect(find.text('Load more notifications'), findsNothing);

      await tester.tap(find.byType(ListTile).first);
      await tester.pumpAndSettle();
      expect(find.text('Notifications (1)'), findsOneWidget);

      await tester.tap(find.text('Mark all read'));
      await tester.pumpAndSettle();
      expect(find.text('Notifications'), findsOneWidget);
      expect(ActivityStore.instance.unreadCount.value, 0);
    });

    testWidgets('badge reads the server unread count, not local demo items', (
      tester,
    ) async {
      ActivityStore.instance.notifications.value = [
        ActivityNotification(
          id: 'local-1',
          actor: 'Demo',
          message: 'Local demo item',
          kind: 'follow',
          createdAt: DateTime.now(),
        ),
      ];
      ActivityStore.instance.setServerUnread(0);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TopBar(
              compact: false,
              current: Section.feed,
              onSelect: (_) {},
              search: TextEditingController(),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byTooltip('Notifications'), findsOneWidget);

      ActivityStore.instance.setServerUnread(2);
      await tester.pump();
      expect(find.byTooltip('Notifications, 2 unread'), findsOneWidget);
    });
  });

  group('push devices UI', () {
    testWidgets('registers through the adapter and unregisters a device', (
      tester,
    ) async {
      installMockApi(devices: [deviceFixture(token: 'token-a')]);
      PushTokenAdapter.instance = _FakePushTokenAdapter(
        const PushToken(token: 'token-b', platform: 'ios'),
      );
      addTearDown(
        () => PushTokenAdapter.instance = const UnavailablePushTokenAdapter(),
      );

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: PushDevicesDialog())),
      );
      await tester.pumpAndSettle();
      expect(find.text('token-a'), findsOneWidget);

      await tester.tap(find.text('Register this device'));
      await tester.pumpAndSettle();
      expect(find.text('token-b'), findsOneWidget);

      await tester.tap(find.byTooltip('Unregister device').first);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Unregister device'), findsOneWidget);
    });
  });

  test(
    'messaging and notifications stay available for every authenticated role',
    () {
      AccountRolePolicy policyFor(AccountRole role) => AccountRolePolicy(
        role: role,
        verified: true,
        companyTermsAccepted: true,
        individualTermsAccepted: true,
        privacyPolicyAccepted: true,
        companySubscriptionActive: false,
        companyAccessStage: CompanyAccessStage.active,
      );

      for (final role in AccountRole.values) {
        expect(
          policyFor(role).allowedSections,
          containsAll([Section.messages, Section.notifications]),
          reason: '$role keeps messaging and notifications',
        );
      }
    },
  );

  testWidgets('an initial conversation id selects and opens that thread', (
    tester,
  ) async {
    installMockApi(
      conversations: [
        conversationFixture(
          id: 'c1',
          name: 'Sara Mohamed',
          otherUserId: 'user-sara',
        ),
      ],
      conversationMessages: [
        messageFixture(id: 'm1', conversationId: 'c1', body: 'Hi there'),
      ],
    );
    var opened = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MessagesPage(
            initialConversationId: 'c1',
            onInitialConversationOpened: () => opened = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(opened, isTrue);
    expect(find.text('Sara Mohamed'), findsWidgets);
    expect(find.text('Hi there'), findsWidgets);
  });
}

class _FakePushTokenAdapter extends PushTokenAdapter {
  _FakePushTokenAdapter(this.token);

  final PushToken? token;

  @override
  Future<PushToken?> currentToken() async => token;
}
