import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/data/api_client.dart';
import 'package:workfolio/data/feed_store.dart';
import 'package:workfolio/l10n/enum_labels.dart';
import 'package:workfolio/screens/admin_screen.dart';
import 'package:workfolio/screens/feed_screen.dart';
import 'package:workfolio/screens/jobs_screen.dart';
import 'package:workfolio/screens/messages_screen.dart';
import 'package:workfolio/screens/payments_screen.dart';
import 'package:workfolio/screens/profile_screen.dart';
import 'package:workfolio/screens/settings_screen.dart';
import 'package:workfolio/widgets/localized_text.dart';

import 'support/mock_api.dart';

MaterialApp _app(Locale locale, Widget child) => MaterialApp(
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  home: child,
);

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FeedStore.instance.clear();
    await AccountStore.instance.clearLocalData();
    await ApiClient.instance.restoreSession();
    installMockApi();
  });

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_app(const Locale('ar'), Scaffold(body: screen)));
    await tester.pumpAndSettle();
  }

  testWidgets('feed screen renders Arabic copy', (tester) async {
    await pumpScreen(
      tester,
      FeedPage(onHire: (_) {}, onJobs: () {}, onSkillTap: (_) {}),
    );
    expect(
      find.text('تعرّف على مجتمعك. اعثر على فرصتك القادمة.'),
      findsOneWidget,
    );
  });

  testWidgets('jobs screen renders Arabic copy', (tester) async {
    await pumpScreen(tester, const JobsPage());
    expect(find.text('اعثر على فرصتك القادمة'), findsOneWidget);
  });

  testWidgets('profile screen renders Arabic copy', (tester) async {
    await pumpScreen(tester, const ProfilePage());
    expect(find.text('الوسائط / المعرض'), findsOneWidget);
  });

  testWidgets('messages screen renders Arabic copy', (tester) async {
    await pumpScreen(tester, const MessagesPage());
    expect(find.text('أكمل من حيث يبدأ تعاونك الرائع القادم.'), findsOneWidget);
  });

  testWidgets('payments screen renders Arabic copy', (tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _app(const Locale('ar'), const PaymentCenterScreen()),
    );
    // The ambient background animates forever, so settle would time out.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('المدفوعات'), findsOneWidget);
  });

  testWidgets('admin screen renders Arabic copy', (tester) async {
    await pumpScreen(tester, const AdminPage());
    expect(find.text('الوصول مطلوب للمشرف'), findsOneWidget);
  });

  testWidgets('settings screen renders Arabic copy', (tester) async {
    await pumpScreen(
      tester,
      SettingsPage(
        textScale: 1,
        onTextScaleChanged: (_) {},
        language: 'العربية',
        onLanguageChanged: (_) {},
        darkMode: false,
        onDarkModeChanged: (_) {},
      ),
    );
    final ar = lookupAppLocalizations(const Locale('ar'));
    expect(find.text('Settings'), findsNothing);
    expect(find.text(ar.settingsTitle), findsOneWidget);
    expect(find.text(ar.settingsDescription), findsOneWidget);
    expect(find.text(ar.settingsAccount), findsOneWidget);
    expect(find.text(ar.settingsAccountSub), findsOneWidget);
    expect(find.text(ar.settingsNotifications), findsOneWidget);
    expect(find.text(ar.settingsPush), findsOneWidget);
  });

  testWidgets('plural and placeholder messages render in Arabic', (
    tester,
  ) async {
    late AppLocalizations l10n;
    await tester.pumpWidget(
      _app(
        const Locale('ar'),
        Builder(
          builder: (context) {
            l10n = context.l10n;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(l10n.commentsCount(0), 'لا تعليقات');
    expect(l10n.commentsCount(3), '3 تعليقات');
    expect(l10n.replyingTo('Sara'), contains('Sara'));
  });

  testWidgets('composite messages and enum labels render in Arabic', (
    tester,
  ) async {
    late AppLocalizations l10n;
    late String pendingLabel;
    late String unknownLabel;
    await tester.pumpWidget(
      _app(
        const Locale('ar'),
        Builder(
          builder: (context) {
            l10n = context.l10n;
            pendingLabel = localizedEnumLabel(context, 'pending');
            unknownLabel = localizedEnumLabel(context, 'brand_new_value');
            return const SizedBox();
          },
        ),
      ),
    );
    expect(l10n.workspaceContractSummary('100', '6', '94'), contains('100'));
    expect(
      l10n.workspaceContractSummary('100', '6', '94'),
      isNot(contains('Contract')),
    );
    expect(pendingLabel, 'قيد الانتظار');
    expect(unknownLabel, 'brand_new_value');
  });

  testWidgets('English plural forms stay grammatical', (tester) async {
    late AppLocalizations l10n;
    await tester.pumpWidget(
      _app(
        const Locale('en'),
        Builder(
          builder: (context) {
            l10n = context.l10n;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(l10n.commentsCount(0), 'No comments');
    expect(l10n.commentsCount(1), '1 comment');
    expect(l10n.commentsCount(2), '2 comments');
    expect(l10n.replyingTo('Sara'), 'Replying to Sara');
  });

  testWidgets('context.l10n falls back to English without a delegate', (
    tester,
  ) async {
    late AppLocalizations l10n;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            l10n = context.l10n;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(l10n.navSettings, 'Settings');
  });
}
