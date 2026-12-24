import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/data/api_client.dart';
import 'package:workfolio/main.dart';
import 'package:workfolio/screens/search_screen.dart';
import 'package:workfolio/widgets/navigation.dart';

import 'support/mock_api.dart';

void main() {
  testWidgets('top bar search query is handed to the search page', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'auth_token': 'test-token'});
    await ApiClient.instance.restoreSession();
    installMockApi(
      me: {
        'user': {
          'id': 'user-me',
          'name': 'Example User',
          'email': 'example@example.com',
          'accountType': 'freelancer',
          'role': 'user',
        },
      },
    );
    await AccountStore.instance.initialize();
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: WorkfolioHome(
          textScale: 1,
          language: 'English',
          onLanguageChanged: (_) {},
          onTextScaleChanged: (_) {},
          darkMode: false,
          onDarkModeChanged: (_) {},
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    final topSearch = find.descendant(
      of: find.byType(TopBar),
      matching: find.byType(TextField),
    );
    expect(topSearch, findsOneWidget);
    await tester.enterText(topSearch, 'designer');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(SearchPage), findsOneWidget);
    final pageSearch = find.descendant(
      of: find.byType(SearchPage),
      matching: find.byType(TextField),
    );
    expect(tester.widget<TextField>(pageSearch).controller!.text, 'designer');
  });
}
