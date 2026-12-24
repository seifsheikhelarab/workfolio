import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/screens/feed_screen.dart';

import 'support/mock_api.dart';

Map<String, dynamic> person(int index) => {
  'user': {'id': 'user-$index', 'name': 'Person $index'},
  'profile': {'headline': 'Designer $index'},
};

void main() {
  testWidgets('See all talent lists everyone and opens the chosen person', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    installMockApi(freelancers: [for (var i = 0; i < 5; i++) person(i)]);
    String? opened;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: TalentCard(onHire: (id) => opened = id)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Person 0'), findsOneWidget);
    expect(find.text('Person 4'), findsNothing);

    await tester.tap(find.textContaining('See all talent'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Person 4'), findsOneWidget);
    await tester.tap(find.text('Person 4'));
    await tester.pumpAndSettle();

    expect(opened, 'user-4');
  });
}
