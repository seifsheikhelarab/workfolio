import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/screens/jobs_screen.dart';

import 'support/mock_api.dart';

void main() {
  setUp(() {
    installMockApi(
      jobs: [
        jobFixture(title: 'Product Designer'),
        jobFixture(
          title: 'Visual Designer',
          companyName: 'Palm Studio',
          employmentType: 'freelance',
          salaryText: 'Project based',
        ),
      ],
      projects: [
        projectFixture(
          title: 'Visual Designer',
          ownerName: 'Palm Studio',
          description: 'Project based design work',
        ),
      ],
    );
  });

  Future<void> setAccount({bool approved = false, bool pending = false}) async {
    SharedPreferences.setMockInitialValues({
      'account_type': 'Freelancer',
      'account_verified': approved,
      'verification_submitted': pending,
    });
    await AccountStore.instance.initialize();
  }

  Future<void> openJob(WidgetTester tester, {bool project = false}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: JobsPage(initialProjects: project)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(project ? 'Visual Designer' : 'Product Designer'),
    );
    await tester.pumpAndSettle();
  }

  Finder applyButton() => find.widgetWithText(ElevatedButton, 'Apply Now');

  testWidgets('unverified account can browse jobs but cannot apply', (
    tester,
  ) async {
    await setAccount();
    await openJob(tester);
    expect(find.text('Job Information'), findsOneWidget);
    expect(
      find.text('Verify your identity before applying for opportunities.'),
      findsOneWidget,
    );
    expect(tester.widget<ElevatedButton>(applyButton()).onPressed, isNull);
  });

  testWidgets(
    'pending verification blocks freelance project applications too',
    (tester) async {
      await setAccount(pending: true);
      await openJob(tester, project: true);
      expect(
        find.text(
          'Verification is pending. Applications unlock after approval.',
        ),
        findsOneWidget,
      );
      expect(tester.widget<ElevatedButton>(applyButton()).onPressed, isNull);
    },
  );

  testWidgets('approved account can proceed to application confirmation', (
    tester,
  ) async {
    await setAccount(approved: true);
    await openJob(tester);
    expect(tester.widget<ElevatedButton>(applyButton()).onPressed, isNotNull);
    await tester.tap(applyButton());
    await tester.pumpAndSettle();
    expect(find.text('Apply for this job?'), findsOneWidget);
  });
}
