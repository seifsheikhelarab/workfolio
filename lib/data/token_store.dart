import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists the session bearer token.
///
/// Values that pass through this store must never be logged or displayed.
abstract class TokenStore {
  Future<String?> read();

  Future<void> write(String token);

  Future<void> clear();

  /// The store used by the app: platform secure storage off the web, and
  /// SharedPreferences on web (see README for that trade-off).
  factory TokenStore.platform() =>
      kIsWeb ? const SharedPreferencesTokenStore() : const SecureTokenStore();
}

/// Keeps the token in the platform keystore: Android Keystore-backed storage
/// and the iOS Keychain.
class SecureTokenStore implements TokenStore {
  const SecureTokenStore({
    FlutterSecureStorage storage = const FlutterSecureStorage(),
    this.key = 'auth_token',
  }) : _storage = storage;

  final FlutterSecureStorage _storage;
  final String key;

  @override
  Future<String?> read() => _storage.read(key: key);

  @override
  Future<void> write(String token) => _storage.write(key: key, value: token);

  @override
  Future<void> clear() => _storage.delete(key: key);
}

/// Fallback for web and for tests.
///
/// On web these values live in localStorage, so any script on the page can
/// read them: pair this with the CSP in the README and short sessions.
class SharedPreferencesTokenStore implements TokenStore {
  const SharedPreferencesTokenStore({this.key = 'auth_token'});

  final String key;

  @override
  Future<String?> read() async =>
      (await SharedPreferences.getInstance()).getString(key);

  @override
  Future<void> write(String token) async =>
      (await SharedPreferences.getInstance()).setString(key, token);

  @override
  Future<void> clear() async =>
      (await SharedPreferences.getInstance()).remove(key);
}
