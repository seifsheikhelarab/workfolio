import 'dart:async';
import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'api_client.dart';
import 'push_token.dart';

/// The Firebase Messaging calls the adapter needs, narrowed so tests can fake
/// them without touching a real Firebase app.
abstract interface class PushMessaging {
  Future<void> initialize();
  Future<bool> requestPermission();
  Future<String?> getToken();
  Stream<String> get tokenRefreshes;
}

/// The device-registration calls the adapter makes, faked in tests.
abstract interface class PushDeviceRegistrar {
  Future<void> register(PushToken token);
  Future<void> unregister(String token);
}

/// Real Firebase Messaging implementation.
///
/// `Firebase.initializeApp()` reads `android/app/google-services.json` on
/// Android and `ios/Runner/GoogleService-Info.plist` on iOS.
class FirebasePushMessaging implements PushMessaging {
  bool _initialized = false;

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    await Firebase.initializeApp();
    _initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    final settings = await FirebaseMessaging.instance.requestPermission();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  // getToken/onTokenRefresh are deprecated in favour of the FID API
  // (register/onRegistered), but the Workfolio server sends FCM messages to
  // registration tokens, and enabling FID registration turns the token API off.
  @override
  // ignore: deprecated_member_use
  Future<String?> getToken() => FirebaseMessaging.instance.getToken();

  @override
  Stream<String> get tokenRefreshes =>
      // ignore: deprecated_member_use
      FirebaseMessaging.instance.onTokenRefresh;
}

/// Registers device tokens through the Workfolio REST API.
class ApiPushDeviceRegistrar implements PushDeviceRegistrar {
  const ApiPushDeviceRegistrar();

  @override
  Future<void> register(PushToken token) async {
    await ApiClient.instance.registerDevice(
      token: token.token,
      platform: token.platform,
    );
  }

  @override
  Future<void> unregister(String token) async {
    // A forced sign-out (401) already dropped the session; skip the doomed call.
    if (!ApiClient.instance.isAuthenticated) return;
    await ApiClient.instance.unregisterDevice(token);
  }
}

/// FCM-backed [PushTokenAdapter] for Android and iOS.
///
/// Firebase is initialized once, the notification permission is requested,
/// the token is registered with `/me/devices`, and token refreshes re-register
/// the device. `stop()` unregisters it on sign-out.
class FirebasePushTokenAdapter implements PushTokenAdapter {
  FirebasePushTokenAdapter({
    PushMessaging? messaging,
    PushDeviceRegistrar? registrar,
    String? platform,
  }) : _messaging = messaging ?? FirebasePushMessaging(),
       _registrar = registrar ?? const ApiPushDeviceRegistrar(),
       _platform = platform ?? (Platform.isIOS ? 'ios' : 'android');

  final PushMessaging _messaging;
  final PushDeviceRegistrar _registrar;
  final String _platform;

  PushToken? _token;
  StreamSubscription<String>? _refresh;
  bool _started = false;

  @override
  Future<PushToken?> currentToken() async {
    final cached = _token;
    if (cached != null) return cached;
    try {
      await _messaging.initialize();
      final token = await _messaging.getToken();
      if (token == null || token.isEmpty) return null;
      return PushToken(token: token, platform: _platform);
    } catch (error) {
      debugPrint('Push notifications unavailable: $error');
      return null;
    }
  }

  @override
  Future<void> start() async {
    if (_started) return;
    _started = true;
    try {
      await _messaging.initialize();
      final granted = await _messaging.requestPermission();
      if (!granted) {
        debugPrint('Push notifications: permission not granted.');
        return;
      }
      final token = await _messaging.getToken();
      if (token != null && token.isNotEmpty) {
        await _register(token);
      }
      _refresh = _messaging.tokenRefreshes.listen(_onRefresh);
    } catch (error) {
      // Missing Firebase config or an offline network must not break startup.
      _started = false;
      debugPrint('Push notifications unavailable: $error');
    }
  }

  @override
  Future<void> stop() async {
    await _refresh?.cancel();
    _refresh = null;
    _started = false;
    final token = _token?.token;
    _token = null;
    if (token == null) return;
    try {
      await _registrar.unregister(token);
    } catch (error) {
      debugPrint('Push unregister failed: $error');
    }
  }

  Future<void> _onRefresh(String token) async {
    if (token.isEmpty || token == _token?.token) return;
    try {
      final previous = _token?.token;
      if (previous != null) await _registrar.unregister(previous);
      await _register(token);
    } catch (error) {
      debugPrint('Push token refresh failed: $error');
    }
  }

  Future<void> _register(String token) async {
    final pushToken = PushToken(token: token, platform: _platform);
    await _registrar.register(pushToken);
    _token = pushToken;
  }
}

PushTokenAdapter createPushTokenAdapter() {
  if (!Platform.isAndroid && !Platform.isIOS) {
    return const UnavailablePushTokenAdapter();
  }
  return FirebasePushTokenAdapter();
}
