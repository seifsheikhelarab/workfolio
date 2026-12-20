import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/api_client.dart';
import 'package:workfolio/data/token_store.dart';

import 'support/mock_api.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    ApiClient.instance.tokenStore = const SharedPreferencesTokenStore();
  });

  test('secure token store round-trips without touching preferences', () async {
    const store = SecureTokenStore();
    expect(await store.read(), isNull);

    await store.write('secret-token');
    expect(await store.read(), 'secret-token');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('auth_token'), isNull);

    await store.clear();
    expect(await store.read(), isNull);
  });

  test(
    'shared preferences token store is the documented web fallback',
    () async {
      const store = SharedPreferencesTokenStore();
      await store.write('web-token');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('auth_token'), 'web-token');
      expect(await store.read(), 'web-token');
      await store.clear();
      expect(await store.read(), isNull);
    },
  );

  test('api client persists through the injected token store', () async {
    const store = SecureTokenStore();
    ApiClient.instance.tokenStore = store;
    installMockApi();

    await ApiClient.instance.signIn(
      email: 'test@example.com',
      password: 'secret',
    );
    expect(await store.read(), 'test-token');

    await ApiClient.instance.signOut();
    expect(await store.read(), isNull);
    expect(ApiClient.instance.isAuthenticated, isFalse);
  });

  test('clearing the session drops the persisted token', () async {
    const store = SecureTokenStore();
    ApiClient.instance.tokenStore = store;
    installMockApi();
    await ApiClient.instance.signIn(
      email: 'test@example.com',
      password: 'secret',
    );

    await ApiClient.instance.clearSession();
    expect(await store.read(), isNull);
    expect(ApiClient.instance.isAuthenticated, isFalse);
  });
}
