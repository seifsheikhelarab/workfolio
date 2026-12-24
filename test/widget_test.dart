import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workfolio/main.dart';

void main() {
  testWidgets('WorkfolioApp smoke test', (WidgetTester tester) async {
    // بناء التطبيق مع تمرير المعاملات المطلوبة لـ WorkfolioApp
    await tester.pumpWidget(
      const WorkfolioApp(initialTextScale: 1.0, initialLanguage: 'English'),
    );

    // التحقق من أن التطبيق يعمل ويحتوي على MaterialApp
    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('light and dark themes keep dialogs centered and translucent', (
    WidgetTester tester,
  ) async {
    for (final darkMode in [false, true]) {
      await tester.pumpWidget(
        WorkfolioApp(
          initialTextScale: 1.0,
          initialLanguage: 'English',
          initialDarkMode: darkMode,
        ),
      );

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      final theme = darkMode ? app.darkTheme! : app.theme!;

      expect(theme.brightness, darkMode ? Brightness.dark : Brightness.light);
      expect(theme.dialogTheme.alignment, Alignment.center);
      expect(theme.dialogTheme.backgroundColor!.a, lessThan(1));
    }
  });
}
