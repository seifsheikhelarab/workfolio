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
/// FCM pushes. Mobile builds install `FirebasePushTokenAdapter`; web and
/// desktop builds keep the no-op stub. A host can also plug one in before
/// `runApp`:
///
/// ```dart
/// PushTokenAdapter.instance = MyFirebaseAdapter();
/// ```
///
/// `start()` runs after a signed-in account loads (register the device), and
/// `stop()` runs on sign-out (unregister it). Implementations must never throw
/// into app startup: log provider and network failures and continue.
abstract class PushTokenAdapter {
  const PushTokenAdapter();

  static PushTokenAdapter instance = const UnavailablePushTokenAdapter();

  Future<PushToken?> currentToken();

  /// Registers this device for the signed-in account. Safe to call repeatedly.
  Future<void> start() async {}

  /// Unregisters this device and cancels listeners. Safe to call repeatedly.
  Future<void> stop() async {}
}

class UnavailablePushTokenAdapter extends PushTokenAdapter {
  const UnavailablePushTokenAdapter();

  @override
  Future<PushToken?> currentToken() async => null;
}
