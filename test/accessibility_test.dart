import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workfolio/data/payment_data.dart';
import 'package:workfolio/screens/login_screen.dart';
import 'package:workfolio/screens/payments_screen.dart';

Widget _reducedMotion(Widget home) => MaterialApp(
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: child ?? const SizedBox.shrink(),
  ),
  home: home,
);

void main() {
  testWidgets('login icon buttons are labeled and reduced motion stops them', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _reducedMotion(LoginScreen(onAuthenticated: () {})),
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
      expect(find.byTooltip(button.tooltip!), findsWidgets);
    }
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets(
    'checkout icon buttons are labeled and reduced motion is honored',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1000, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        _reducedMotion(
          const Scaffold(
            body: PaymentCheckoutDialog(
              quote: PaymentQuote(
                purpose: PaymentPurpose.project,
                title: 'Landing page',
                recipient: 'Freelancer',
                amountMinor: 250000,
                workspaceId: 'workspace-1',
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(
        MediaQuery.of(
          tester.element(find.byType(PaymentCheckoutDialog)),
        ).disableAnimations,
        isTrue,
      );
      final buttons = tester.widgetList<IconButton>(find.byType(IconButton));
      expect(buttons, isNotEmpty);
      for (final button in buttons) {
        expect(
          button.tooltip,
          isNotNull,
          reason: 'Every IconButton needs a tooltip or semantics label',
        );
        expect(find.byTooltip(button.tooltip!), findsWidgets);
      }
      expect(tester.binding.transientCallbackCount, 0);
    },
  );
}
