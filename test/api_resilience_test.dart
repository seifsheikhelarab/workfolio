import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:workfolio/data/api_client.dart';

void main() {
  late Duration originalTimeout;

  setUp(() {
    originalTimeout = ApiClient.instance.requestTimeout;
    ApiClient.instance.requestTimeout = const Duration(milliseconds: 20);
  });

  tearDown(() {
    ApiClient.instance.requestTimeout = originalTimeout;
    ApiClient.instance.httpClient = http.Client();
  });

  test(
    'GET times out and retries once before reporting a clear error',
    () async {
      var calls = 0;
      final never = Completer<http.Response>();
      ApiClient.instance.httpClient = MockClient((request) {
        calls++;
        return never.future;
      });

      await expectLater(
        ApiClient.instance.me(),
        throwsA(
          isA<ApiException>()
              .having((error) => error.code, 'code', 'timeout')
              .having(
                (error) => error.message,
                'message',
                contains('connection'),
              ),
        ),
      );
      expect(calls, 2);
    },
  );

  test('GET retries once after a network error and then succeeds', () async {
    var calls = 0;
    ApiClient.instance.httpClient = MockClient((request) async {
      calls++;
      if (calls == 1) throw http.ClientException('offline');
      return http.Response(
        '{"ok":true}',
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final data = await ApiClient.instance.me();
    expect(data['ok'], isTrue);
    expect(calls, 2);
  });

  test('non-GET requests are not retried', () async {
    var calls = 0;
    ApiClient.instance.httpClient = MockClient((request) async {
      calls++;
      throw http.ClientException('offline');
    });

    await expectLater(
      ApiClient.instance.requestPasswordReset(email: 'a@example.com'),
      throwsA(
        isA<ApiException>()
            .having((error) => error.code, 'code', 'network_error')
            .having((error) => error.message, 'message', contains('server')),
      ),
    );
    expect(calls, 1);
  });
}
