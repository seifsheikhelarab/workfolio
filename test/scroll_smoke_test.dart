import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/data/api_client.dart';
import 'package:workfolio/data/feed_store.dart';
import 'package:workfolio/screens/feed_screen.dart';
import 'package:workfolio/screens/jobs_screen.dart';
import 'package:workfolio/screens/search_screen.dart';

import 'support/mock_api.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FeedStore.instance.clear();
    await AccountStore.instance.clearLocalData();
    await ApiClient.instance.restoreSession();
  });

  Future<void> pumpPage(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: page)));
    await tester.pumpAndSettle();
  }

  Finder pageScrollable() => find.byType(Scrollable).first;

  testWidgets('feed builds posts lazily while scrolling', (tester) async {
    installMockApi(
      posts: [
        for (var i = 0; i < 30; i++)
          postFixture(author: 'Author $i', body: 'Post $i'),
      ],
    );
    await pumpPage(
      tester,
      FeedPage(onHire: (_) {}, onJobs: () {}, onSkillTap: (_) {}),
    );

    expect(find.byType(CustomScrollView), findsOneWidget);
    expect(find.text('Post 0'), findsOneWidget);
    expect(find.text('Post 29', skipOffstage: false), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Post 29'),
      400,
      scrollable: pageScrollable(),
    );
    expect(find.text('Post 29'), findsOneWidget);
  });

  testWidgets('jobs builds opportunity cards lazily while scrolling', (
    tester,
  ) async {
    installMockApi(
      jobs: [
        for (var i = 0; i < 30; i++) jobFixture(title: 'Job $i', id: 'job-$i'),
      ],
    );
    await pumpPage(tester, const JobsPage());

    expect(find.byType(CustomScrollView), findsOneWidget);
    expect(find.text('Job 0'), findsOneWidget);
    expect(find.text('Job 29', skipOffstage: false), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Job 29'),
      400,
      scrollable: pageScrollable(),
    );
    expect(find.text('Job 29'), findsOneWidget);
  });

  testWidgets('search builds result rows lazily while scrolling', (
    tester,
  ) async {
    installMockApi(
      search: searchFixture(
        jobs: [
          for (var i = 0; i < 30; i++)
            jobFixture(title: 'Result $i', id: 'job-$i'),
        ],
      ),
    );
    await pumpPage(
      tester,
      SearchPage(query: '', onProfile: (_) {}, onJobs: (_, _) {}),
    );

    expect(find.byType(CustomScrollView), findsOneWidget);
    expect(find.text('Result 0'), findsOneWidget);
    expect(find.text('Result 29', skipOffstage: false), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Result 29'),
      400,
      scrollable: pageScrollable(),
    );
    expect(find.text('Result 29'), findsOneWidget);
  });
}
