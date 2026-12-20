import 'package:flutter/foundation.dart';

/// Receives uncaught application errors.
///
/// The default only writes to the console. Replace [instance] with an adapter
/// for a crash-reporting service when one is available.
abstract class ErrorReporter {
  static ErrorReporter instance = const ConsoleErrorReporter();

  void report(Object error, StackTrace? stack, {String context = 'app'});

  /// Routes Flutter framework and platform errors to [instance].
  static void install() {
    FlutterError.onError = (details) {
      instance.report(details.exception, details.stack, context: 'flutter');
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      instance.report(error, stack, context: 'platform');
      return true;
    };
  }
}

/// Writes a structured line in debug builds and a terse line in release.
class ConsoleErrorReporter implements ErrorReporter {
  const ConsoleErrorReporter();

  @override
  void report(Object error, StackTrace? stack, {String context = 'app'}) {
    if (kReleaseMode) {
      debugPrint('[error] context=$context type=${error.runtimeType}');
      return;
    }
    debugPrint(
      '[error] context=$context type=${error.runtimeType} message=$error',
    );
    if (stack != null) debugPrint(stack.toString());
  }
}
