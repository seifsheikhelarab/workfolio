import 'package:flutter/foundation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Sentry DSN supplied at build time: `--dart-define=SENTRY_DSN=https://...`.
const sentryDsn = String.fromEnvironment('SENTRY_DSN');

/// Sentry environment: `--dart-define=SENTRY_ENVIRONMENT=...`.
///
/// Empty means the default for the build mode (debug, profile or release).
const sentryEnvironment = String.fromEnvironment('SENTRY_ENVIRONMENT');

/// Sentry release name: `--dart-define=SENTRY_RELEASE=...`.
const sentryRelease = String.fromEnvironment('SENTRY_RELEASE');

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

/// Sends uncaught errors to Sentry, and mirrors them to the console in debug.
///
/// When [enabled] is false (no DSN configured) this is a no-op apart from the
/// debug console output, so local builds keep working without a Sentry account.
class SentryErrorReporter implements ErrorReporter {
  const SentryErrorReporter({
    required this.enabled,
    this.console = const ConsoleErrorReporter(),
    this.capture = _captureToSentry,
  });

  final bool enabled;
  final ErrorReporter console;

  /// Delivers one error to Sentry; tests inject a recorder to stay offline.
  final void Function(Object error, StackTrace? stack, String context) capture;

  @override
  void report(Object error, StackTrace? stack, {String context = 'app'}) {
    if (kDebugMode) console.report(error, stack, context: context);
    if (!enabled) return;
    capture(error, stack, context);
  }
}

void _captureToSentry(Object error, StackTrace? stack, String context) {
  Sentry.captureException(
    error,
    stackTrace: stack,
    withScope: (scope) => scope.setTag('context', context),
  );
}
