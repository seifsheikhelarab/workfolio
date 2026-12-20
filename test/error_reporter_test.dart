import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workfolio/data/error_reporter.dart';

class _RecordingReporter implements ErrorReporter {
  final reports = <(Object, StackTrace?, String)>[];

  @override
  void report(Object error, StackTrace? stack, {String context = 'app'}) {
    reports.add((error, stack, context));
  }
}

void main() {
  test('the reporter seam is replaceable', () {
    final original = ErrorReporter.instance;
    final recording = _RecordingReporter();
    ErrorReporter.instance = recording;
    addTearDown(() => ErrorReporter.instance = original);

    ErrorReporter.instance.report(
      StateError('boom'),
      StackTrace.current,
      context: 'unit',
    );

    expect(recording.reports, hasLength(1));
    expect(recording.reports.single.$1, isA<StateError>());
    expect(recording.reports.single.$3, 'unit');
  });

  test('the console reporter writes structured debug output', () {
    final lines = <String>[];
    final original = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) lines.add(message);
    };
    addTearDown(() => debugPrint = original);

    const ConsoleErrorReporter().report(
      StateError('boom'),
      StackTrace.current,
      context: 'unit',
    );

    expect(lines.first, contains('context=unit'));
    expect(lines.first, contains('StateError'));
  });

  test('the Sentry reporter is a console no-op without a DSN', () {
    final lines = <String>[];
    final original = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) lines.add(message);
    };
    addTearDown(() => debugPrint = original);

    const SentryErrorReporter(
      enabled: false,
    ).report(StateError('boom'), StackTrace.current, context: 'unit');

    expect(lines.first, contains('context=unit'));
    expect(lines.first, contains('StateError'));
  });
}
