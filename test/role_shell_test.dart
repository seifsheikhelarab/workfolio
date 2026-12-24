import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/widgets/common.dart';
import 'package:workfolio/widgets/navigation.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    final account = AccountStore.instance;
    account.accountType = 'Freelancer';
    account.platformRole = '';
    account.isVerified = false;
    account.companyTermsAccepted = false;
    account.verificationFiles = const [];
    account.accountEmail = '';
    account.activeOrganizationId = null;
    account.company = null;
    account.organizations = const [];
  });

  Future<void> pumpShell(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TopBar(
            compact: false,
            current: Section.feed,
            onSelect: (_) {},
            search: TextEditingController(),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('freelancer sees the base sections and no Admin', (tester) async {
    AccountStore.instance.accountType = 'Freelancer';
    await pumpShell(tester);
    expect(find.text('Feed'), findsOneWidget);
    expect(find.text('Jobs'), findsOneWidget);
    expect(find.text('Hire'), findsNothing);
    expect(find.text('Business Suite'), findsNothing);
    expect(find.text('Admin'), findsNothing);
  });

  testWidgets('hirer sees Hire but no Admin or Business Suite', (tester) async {
    AccountStore.instance.accountType = 'Hirer';
    await pumpShell(tester);
    expect(find.text('Hire'), findsOneWidget);
    expect(find.text('Business Suite'), findsNothing);
    expect(find.text('Admin'), findsNothing);
  });

  testWidgets('company with an active term sees Business Suite and Hire', (
    tester,
  ) async {
    final account = AccountStore.instance;
    account.accountType = 'Company';
    account.accountEmail = 'company@example.com';
    account.isVerified = true;
    account.companyTermsAccepted = true;
    account.verificationFiles = const ['registration.pdf', 'tax.pdf'];
    account.applyConfirmedCompanySubscription(
      companyAccountEmail: 'company@example.com',
      expiresAt: DateTime.now().add(const Duration(days: 30)),
    );
    expect(account.companySubscriptionActive, isTrue);
    await pumpShell(tester);
    expect(find.text('Business Suite'), findsOneWidget);
    expect(find.text('Hire'), findsOneWidget);
    expect(find.text('Admin'), findsNothing);
  });

  testWidgets('platform admin sees Admin, Business Suite and Hire', (
    tester,
  ) async {
    AccountStore.instance.accountType = 'Freelancer';
    AccountStore.instance.platformRole = 'admin';
    await pumpShell(tester);
    expect(find.text('Admin'), findsOneWidget);
    expect(find.text('Business Suite'), findsOneWidget);
    expect(find.text('Hire'), findsOneWidget);
  });
}
