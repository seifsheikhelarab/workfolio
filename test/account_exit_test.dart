import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/data/api_client.dart';
import 'package:workfolio/main.dart';
import 'package:workfolio/screens/feed_screen.dart';
import 'package:workfolio/screens/login_screen.dart';
import 'package:workfolio/screens/settings_screen.dart';
import 'package:workfolio/widgets/navigation.dart';

import 'support/mock_api.dart';

Future<void> pumpSignedInApp(WidgetTester tester) async {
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
        'hasPassword': true,
      },
    },
  );
  await AccountStore.instance.initialize();
  AccountStore.instance.hasPassword = true;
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
}

Future<void> openSettings(WidgetTester tester) async {
  final settings = find.descendant(
    of: find.byType(TopBar),
    matching: find.byIcon(Icons.settings_outlined),
  );
  await tester.tap(settings);
  await tester.pump(const Duration(milliseconds: 400));
  // Let the settings page finish loading its saved toggles.
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  testWidgets('deleting the account leaves the app on the login screen', (
    tester,
  ) async {
    await pumpSignedInApp(tester);
    await openSettings(tester);

    final delete = find.text('Delete account').first;
    await tester.ensureVisible(delete);
    await tester.tap(delete);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Continue'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(
      find.widgetWithText(TextField, 'Password to confirm'),
      'workfolio123',
    );
    await tester.tap(find.text('Delete my account'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(SettingsPage), findsNothing);
    expect(ApiClient.instance.isAuthenticated, isFalse);
    expect(AccountStore.instance.name, isEmpty);
  });

  testWidgets('logging out returns to login and the next session starts at '
      'the feed', (tester) async {
    await pumpSignedInApp(tester);
    await openSettings(tester);

    final logOut = find.text('Log out').first;
    await tester.ensureVisible(logOut);
    await tester.tap(logOut);
    await tester.pump(const Duration(milliseconds: 400));
    final confirm = find.text('Log out').last;
    await tester.ensureVisible(confirm);
    await tester.tap(confirm);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(LoginScreen), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'example@example.com');
    await tester.enterText(fields.at(1), 'workfolio123');
    await tester.tap(find.text('Sign in'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    // The section selected before logout must not leak into the new session.
    expect(find.byType(FeedPage), findsOneWidget);
    expect(find.byType(SettingsPage), findsNothing);
  });
}
