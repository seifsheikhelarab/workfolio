import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The deployed CSP is the only place these rules live, so guard it here:
/// Flutter's web file pickers read selected files through blob: URLs.
void main() {
  test('web CSP allows blob URLs used by file pickers', () {
    final headers = File('web/_headers').readAsStringSync();
    final csp = headers
        .split('\n')
        .firstWhere((line) => line.contains('Content-Security-Policy:'));

    String directive(String name) {
      final match = RegExp('$name ([^;]+)').firstMatch(csp);
      expect(match, isNotNull, reason: 'missing $name directive');
      return match!.group(1)!;
    }

    expect(directive('connect-src'), contains('blob:'));
    expect(directive('img-src'), contains('blob:'));
  });
}
