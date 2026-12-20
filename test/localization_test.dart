import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workfolio/widgets/localized_text.dart';

Widget _app(Locale locale, Widget child) => MaterialApp(
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('migrated string renders from the generated resources', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const Locale('en'), const AppText('Settings')),
    );
    expect(find.text('Settings'), findsOneWidget);

    await tester.pumpWidget(
      _app(const Locale('ar'), const AppText('Settings')),
    );
    await tester.pumpAndSettle();
    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('Settings'), findsNothing);
  });

  testWidgets('placeholder message renders in Arabic', (tester) async {
    await tester.pumpWidget(
      _app(const Locale('ar'), const AppText('Select skills (2)')),
    );
    await tester.pumpAndSettle();
    expect(find.text('اختر المهارات (2)'), findsOneWidget);
  });

  testWidgets('unmigrated string falls back to English in Arabic', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const Locale('ar'), const AppText('Not migrated yet')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Not migrated yet'), findsOneWidget);
  });

  testWidgets('appString keeps English when no delegate is installed', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: AppText('Settings'))),
    );
    expect(find.text('Settings'), findsOneWidget);
  });
}
