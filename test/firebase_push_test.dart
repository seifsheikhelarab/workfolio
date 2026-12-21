import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:workfolio/data/firebase_push_io.dart';
import 'package:workfolio/data/push_token.dart';

class FakePushMessaging implements PushMessaging {
  FakePushMessaging({this.permissionGranted = true, this.token});

  bool permissionGranted;
  String? token;
  final StreamController<String> refreshes = StreamController.broadcast();
  int initializeCalls = 0;
  int permissionRequests = 0;

  @override
  Future<void> initialize() async {
    initializeCalls++;
  }

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return permissionGranted;
  }

  @override
  Future<String?> getToken() async => token;

  @override
  Stream<String> get tokenRefreshes => refreshes.stream;
}

class FakeRegistrar implements PushDeviceRegistrar {
  final List<PushToken> registered = [];
  final List<String> unregistered = [];
  bool fail = false;

  @override
  Future<void> register(PushToken token) async {
    if (fail) throw Exception('offline');
    registered.add(token);
  }

  @override
  Future<void> unregister(String token) async {
    if (fail) throw Exception('offline');
    unregistered.add(token);
  }
}

void main() {
  late FakePushMessaging messaging;
  late FakeRegistrar registrar;
  late FirebasePushTokenAdapter adapter;

  setUp(() {
    messaging = FakePushMessaging(token: 'token-1');
    registrar = FakeRegistrar();
    adapter = FirebasePushTokenAdapter(
      messaging: messaging,
      registrar: registrar,
      platform: 'android',
    );
  });

  tearDown(() => messaging.refreshes.close());

  test('permission denied registers nothing and starts no listener', () async {
    messaging.permissionGranted = false;

    await adapter.start();

    expect(messaging.permissionRequests, 1);
    expect(registrar.registered, isEmpty);
    messaging.refreshes.add('token-2');
    await pumpEventQueue();
    expect(registrar.registered, isEmpty);
  });

  test('registers the FCM token once for the signed-in device', () async {
    await adapter.start();
    await adapter.start();

    expect(messaging.initializeCalls, 1);
    expect(messaging.permissionRequests, 1);
    expect(registrar.registered, hasLength(1));
    expect(registrar.registered.single.token, 'token-1');
    expect(registrar.registered.single.platform, 'android');
    expect((await adapter.currentToken())?.token, 'token-1');
  });

  test('token refresh re-registers and drops the previous token', () async {
    await adapter.start();

    messaging.refreshes.add('token-2');
    await pumpEventQueue();

    expect(registrar.unregistered, ['token-1']);
    expect(registrar.registered.map((token) => token.token), [
      'token-1',
      'token-2',
    ]);
  });

  test('stop unregisters the device and stops refresh handling', () async {
    await adapter.start();

    await adapter.stop();
    expect(registrar.unregistered, ['token-1']);

    messaging.refreshes.add('token-2');
    await pumpEventQueue();
    expect(registrar.registered, hasLength(1));
  });

  test('registration failures are logged, not thrown', () async {
    registrar.fail = true;

    await adapter.start();

    expect(registrar.registered, isEmpty);
  });

  test('missing token registers nothing', () async {
    messaging.token = null;

    await adapter.start();

    expect(registrar.registered, isEmpty);
  });
}
