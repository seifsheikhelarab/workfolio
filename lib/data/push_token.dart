/// A push provider token for one device.
class PushToken {
  const PushToken({required this.token, required this.platform});

  final String token;

  /// One of the server's device platforms: `ios`, `android` or `web`.
  final String platform;
}

/// Adapter a host app plugs a push SDK into.
///
/// The Workfolio server already stores device tokens (`/me/devices`) and sends
/// FCM pushes, but this client ships no push SDK: Firebase needs native
/// platform configuration outside Dart plus provider credentials. A host can
/// plug one in before `runApp`:
///
/// ```dart
/// PushTokenAdapter.instance = MyFirebaseAdapter();
/// ```
///
/// where `currentToken()` returns `FirebaseMessaging.instance.getToken()` and
/// the matching platform. Until an adapter is installed, `currentToken()`
/// returns null: device registration and unregistration still work for tokens
/// obtained elsewhere, and push delivery stays deferred.
abstract class PushTokenAdapter {
  static PushTokenAdapter instance = const UnavailablePushTokenAdapter();

  Future<PushToken?> currentToken();
}

class UnavailablePushTokenAdapter implements PushTokenAdapter {
  const UnavailablePushTokenAdapter();

  @override
  Future<PushToken?> currentToken() async => null;
}
