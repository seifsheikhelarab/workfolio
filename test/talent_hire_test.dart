import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/screens/talent_profile_screen.dart';

import 'support/mock_api.dart';

void main() {
  testWidgets(
    'profile offers Hire alongside Follow and Message for the viewed talent',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      installMockApi(profile: profileDetailFixture());
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TalentProfile(
              userId: 'user-sara',
              onMessage: () {},
              onBack: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Follow'), findsOneWidget);
      expect(find.text('Message'), findsOneWidget);
      expect(find.text('Hire'), findsOneWidget);
      await tester.ensureVisible(find.text('Hire'));
      await tester.tap(find.text('Hire'));
      await tester.pumpAndSettle();
      expect(find.text('Official offer · Sara Mohamed'), findsOneWidget);
    },
  );

  testWidgets('Message invokes the conversation handler', (tester) async {
    SharedPreferences.setMockInitialValues({});
    installMockApi(profile: profileDetailFixture());
    var messaged = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TalentProfile(
            userId: 'user-sara',
            onMessage: () => messaged = true,
            onBack: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Message'));
    expect(messaged, isTrue);
  });
}
