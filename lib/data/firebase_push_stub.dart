import 'push_token.dart';

/// No-op push adapter for web and desktop builds.
///
/// Web push needs a VAPID key, a Firebase web app config and a service worker
/// (`firebase-messaging-sw.js`); none ship yet, so this stays a no-op. Desktop
/// has no Firebase Messaging plugin.
class FirebasePushTokenAdapter extends UnavailablePushTokenAdapter {
  const FirebasePushTokenAdapter();
}

PushTokenAdapter createPushTokenAdapter() => const FirebasePushTokenAdapter();
