import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workfolio/screens/login_screen.dart';

void main() {
  testWidgets('login icon buttons are labeled and reduced motion stops them', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child ?? const SizedBox.shrink(),
        ),
        home: LoginScreen(onAuthenticated: () {}),
      ),
    );
    await tester.pump();

    final buttons = tester.widgetList<IconButton>(find.byType(IconButton));
    expect(buttons, isNotEmpty);
    for (final button in buttons) {
      expect(
        button.tooltip,
        isNotNull,
        reason: 'Every IconButton needs a tooltip or semantics label',
      );
    }
    expect(tester.binding.transientCallbackCount, 0);
  });
}
