import 'firebase_push_stub.dart'
    if (dart.library.io) 'firebase_push_io.dart'
    as platform;

import 'push_token.dart';

/// Creates the push adapter for this platform.
///
/// Android and iOS get the Firebase adapter; web and desktop get a no-op.
PushTokenAdapter createPushTokenAdapter() => platform.createPushTokenAdapter();
