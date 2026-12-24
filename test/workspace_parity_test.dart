import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/account_store.dart';
import 'package:workfolio/data/api_client.dart';
import 'package:workfolio/data/artifact_picker.dart';
import 'package:workfolio/screens/dispute_detail_screen.dart';
import 'package:workfolio/screens/project_workspace_screen.dart';
import 'package:workfolio/screens/workspace_detail_screen.dart';

import 'support/mock_api.dart';

Future<void> pumpPage(
  WidgetTester tester,
  Widget page, {
  Size size = const Size(1200, 1600),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: page)));
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<List<PickedArtifact>> fakeArtifacts() async => [
  PickedArtifact(name: 'final.pdf', bytes: Uint8List.fromList([1, 2, 3])),
];

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AccountStore.instance.userId = '';
  });

  test(
    'offers create, list, edit, send, accept, decline and withdraw',
    () async {
      final requests = <http.Request>[];
      installMockApi(
        requests: requests,
        offers: [
          offerFixture(id: 'offer-sent', status: 'sent'),
          offerFixture(
            id: 'offer-received',
            status: 'sent',
            senderId: 'user-sara',
            senderName: 'Sara Mohamed',
            recipientId: 'user-me',
            recipientName: 'Me',
          ),
        ],
      );

      final created = await ApiClient.instance.createOffer({
        'recipientId': 'user-sara',
        'title': 'Logo project',
        'description': 'Create a logo',
        'deliverables': 'SVG and PNG',
        'terms': 'Two revisions',
        'deadline': '2027-01-01T00:00:00.000Z',
        'amountMinor': 100000,
      });
      expect(created['status'], 'draft');
      expect(created['recipientId'], 'user-sara');

      final listed = await ApiClient.instance.offers();
      expect(listed['items'], hasLength(3));
      expect(
        (await ApiClient.instance.offer('offer-sent'))['id'],
        'offer-sent',
      );

      final edited = await ApiClient.instance.updateOffer(
        created['id'] as String,
        {'title': 'Logo project v2', 'amountMinor': 120000},
      );
      expect(edited['title'], 'Logo project v2');

      await ApiClient.instance.sendOffer(created['id'] as String);
      final accepted = await ApiClient.instance.acceptOffer('offer-received');
      expect(accepted['offer']['status'], 'accepted');
      expect(accepted['workspace']['id'], isNotNull);
      await ApiClient.instance.declineOffer('offer-sent');
      await ApiClient.instance.withdrawOffer('offer-sent');

      expect(
        requests.map((request) => '${request.method} ${request.url.path}'),
        [
          'POST /api/v1/offers',
          'GET /api/v1/offers',
          'GET /api/v1/offers/offer-sent',
          'PATCH /api/v1/offers/offer-new-1',
          'POST /api/v1/offers/offer-new-1/send',
          'POST /api/v1/offers/offer-received/accept',
          'POST /api/v1/offers/offer-sent/decline',
          'POST /api/v1/offers/offer-sent/withdraw',
        ],
      );
    },
  );

  test(
    'workspace lifecycle: submit, approve, revise, download and extend',
    () async {
      final requests = <http.Request>[];
      installMockApi(
        requests: requests,
        workspaces: [
          workspaceFixture(
            id: 'ws-1',
            deliverables: [deliverableFixture(id: 'del-1')],
            extensions: [extensionFixture(id: 'ext-1')],
          ),
        ],
      );

      final listed = await ApiClient.instance.workspaces();
      expect(listed.single['id'], 'ws-1');
      final detail = await ApiClient.instance.workspace('ws-1');
      expect(detail['deliverables'], hasLength(1));
      expect(detail['extensions'], hasLength(1));

      final key = await ApiClient.instance.uploadBytes(
        area: 'deliverable',
        contentType: 'application/pdf',
        bytes: Uint8List.fromList([1, 2, 3]),
      );
      expect(key, startsWith('deliverable/'));
      final submitted = await ApiClient.instance.submitDeliverable(
        'ws-1',
        fileKeys: [key],
        note: 'Final files',
      );
      expect(submitted['status'], 'submitted');

      final approved = await ApiClient.instance.approveDeliverable(
        'ws-1',
        'del-1',
      );
      expect(approved['status'], 'approved');

      final revised = await ApiClient.instance.requestRevision(
        'ws-1',
        'del-1',
        reviewNote: 'Please fix the spacing',
      );
      expect(revised['reviewNote'], 'Please fix the spacing');

      final download = await ApiClient.instance.deliverableDownload(
        'ws-1',
        'del-1',
        'deliverable/file-1',
      );
      expect(download['url'], 'https://files.example.test/deliverable/file-1');
      expect(download['expiresIn'], 3600);

      final extension = await ApiClient.instance.requestDeadlineExtension(
        'ws-1',
        proposedDeadline: DateTime.utc(2027, 2, 1),
        reason: 'Scope grew',
      );
      expect(extension['status'], 'pending');
      final responded = await ApiClient.instance.respondToDeadlineExtension(
        'ws-1',
        'ext-1',
        'approved',
      );
      expect(responded['status'], 'approved');

      final paths = requests.map((request) => request.url.path).toList();
      expect(paths, contains('/api/v1/uploads/presign'));
      expect(paths, contains('/api/v1/workspaces/ws-1/deliverables'));
      expect(
        paths,
        contains('/api/v1/workspaces/ws-1/deliverables/del-1/approve'),
      );
      expect(
        paths,
        contains('/api/v1/workspaces/ws-1/deliverables/del-1/request-revision'),
      );
      expect(
        paths,
        contains('/api/v1/workspaces/ws-1/deliverables/del-1/download'),
      );
      expect(paths, contains('/api/v1/workspaces/ws-1/deadline-extensions'));
      expect(
        paths,
        contains('/api/v1/workspaces/ws-1/deadline-extensions/ext-1'),
      );
      expect(
        requests
            .firstWhere((request) => request.url.path.endsWith('/download'))
            .url
            .queryParameters,
        {'key': 'deliverable/file-1'},
      );

      final submit = requests.firstWhere(
        (request) => request.url.path == '/api/v1/workspaces/ws-1/deliverables',
      );
      expect(jsonDecode(submit.body), {
        'fileKeys': [key],
        'note': 'Final files',
      });
      final presign = requests.firstWhere(
        (request) => request.url.path == '/api/v1/uploads/presign',
      );
      expect(jsonDecode(presign.body)['area'], 'deliverable');
    },
  );

  test('disputes open, list, show details and attach evidence', () async {
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      workspaces: [workspaceFixture(id: 'ws-1')],
      disputes: [disputeFixture(id: 'dispute-1')],
    );

    final opened = await ApiClient.instance.openDispute(
      'ws-1',
      reason: 'Scope mismatch',
      description: 'Files differ from the brief',
    );
    expect(opened['status'], 'open');
    expect(opened['workspaceTitle'], 'Website redesign');

    final listed = await ApiClient.instance.disputes();
    expect(listed, hasLength(2));
    final detail = await ApiClient.instance.dispute('dispute-1');
    expect(detail['workspace']['title'], 'Website redesign');
    expect(detail['evidence'], isEmpty);

    final key = await ApiClient.instance.uploadBytes(
      area: 'dispute_evidence',
      contentType: 'image/png',
      bytes: Uint8List.fromList([9, 9]),
    );
    expect(key, startsWith('dispute_evidence/'));
    final evidence = await ApiClient.instance.addDisputeEvidence(
      'dispute-1',
      fileKey: key,
      note: 'Signed brief',
    );
    expect(evidence['note'], 'Signed brief');
    expect(evidence['downloadUrl'], contains(key));

    final presign = requests.firstWhere(
      (request) => request.url.path == '/api/v1/uploads/presign',
    );
    expect(jsonDecode(presign.body)['area'], 'dispute_evidence');
  });

  test('outsider and wrong-role errors surface as ApiException', () async {
    installMockApi(
      handler: (request) {
        if (request.url.path == '/api/v1/workspaces/ws-other') {
          return Future.value(
            http.Response(
              jsonEncode({
                'error': {
                  'code': 'not_found',
                  'message': 'Workspace not found',
                },
              }),
              404,
            ),
          );
        }
        if (request.url.path == '/api/v1/workspaces/ws-1/deliverables') {
          return Future.value(
            http.Response(
              jsonEncode({
                'error': {
                  'code': 'forbidden',
                  'message': 'Only the freelancer can perform this action',
                },
              }),
              403,
            ),
          );
        }
        return null;
      },
    );

    await expectLater(
      ApiClient.instance.workspace('ws-other'),
      throwsA(
        isA<ApiException>()
            .having((error) => error.statusCode, 'status', 404)
            .having((error) => error.code, 'code', 'not_found'),
      ),
    );
    await expectLater(
      ApiClient.instance.submitDeliverable(
        'ws-1',
        fileKeys: ['deliverable/file-1'],
      ),
      throwsA(
        isA<ApiException>()
            .having((error) => error.statusCode, 'status', 403)
            .having((error) => error.code, 'code', 'forbidden'),
      ),
    );
  });

  testWidgets('offer cards expose only the actions for my side of the deal', (
    tester,
  ) async {
    AccountStore.instance.userId = 'user-me';
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      offers: [
        offerFixture(id: 'offer-sent', status: 'sent'),
        offerFixture(
          id: 'offer-received',
          status: 'sent',
          senderId: 'user-sara',
          senderName: 'Sara Mohamed',
          recipientId: 'user-me',
          recipientName: 'Me',
        ),
        offerFixture(id: 'offer-draft', status: 'draft'),
      ],
    );
    await pumpPage(tester, const ProjectWorkspacePage());

    await tapVisible(
      tester,
      find.widgetWithText(ChoiceChip, 'Official offers'),
    );

    expect(
      find.byKey(const ValueKey('offer-withdraw-offer-sent')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('offer-accept-offer-received')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('offer-decline-offer-received')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('offer-accept-offer-sent')), findsNothing);
    expect(
      find.byKey(const ValueKey('offer-send-offer-draft')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('offer-edit-offer-draft')),
      findsOneWidget,
    );

    await tapVisible(
      tester,
      find.byKey(const ValueKey('offer-accept-offer-received')),
    );
    expect(
      requests.any(
        (request) => request.url.path == '/api/v1/offers/offer-received/accept',
      ),
      isTrue,
    );
  });

  testWidgets('workspace tabs render server projects, proposals and disputes', (
    tester,
  ) async {
    installMockApi(
      workspaces: [workspaceFixture(id: 'ws-1', title: 'Website redesign')],
      myProjectApplications: [
        {
          'id': 'app-1',
          'projectId': 'project-1',
          'projectTitle': 'Identity refresh',
          'status': 'pending',
          'proposal': 'I can do this in two weeks',
          'createdAt': '2026-12-20T00:00:00.000Z',
        },
      ],
      disputes: [disputeFixture(id: 'dispute-1')],
    );
    await pumpPage(tester, const ProjectWorkspacePage());

    expect(find.text('Website redesign'), findsOneWidget);

    await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Applications'));
    expect(find.text('Identity refresh'), findsOneWidget);
    expect(find.text('I can do this in two weeks'), findsOneWidget);

    await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Disputes'));
    expect(find.text('Scope mismatch'), findsOneWidget);
    expect(find.text('Open dispute'), findsOneWidget);
  });

  testWidgets('client workspace shows review and extension responses only', (
    tester,
  ) async {
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      workspaces: [
        workspaceFixture(
          id: 'ws-1',
          viewerRole: 'client',
          workStatus: 'submitted',
          deliverables: [
            deliverableFixture(id: 'del-revise'),
            deliverableFixture(id: 'del-approve'),
          ],
          extensions: [extensionFixture(id: 'ext-1')],
        ),
      ],
    );
    await pumpPage(tester, const WorkspaceDetailPage(workspaceId: 'ws-1'));

    expect(
      find.byKey(const ValueKey('deliverable-approve-del-revise')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('deliverable-revision-del-revise')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('extension-approve-ext-1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('extension-reject-ext-1')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('workspace-submit')), findsNothing);
    expect(
      find.byKey(const ValueKey('workspace-request-extension')),
      findsNothing,
    );

    await tapVisible(
      tester,
      find.byKey(const ValueKey('deliverable-revision-del-revise')),
    );
    await tester.enterText(find.byType(TextField).last, 'Fix the spacing');
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Send request'));
    final revision = requests.firstWhere(
      (request) => request.url.path.endsWith('/request-revision'),
    );
    expect(jsonDecode(revision.body), {'reviewNote': 'Fix the spacing'});

    await tapVisible(
      tester,
      find.byKey(const ValueKey('deliverable-approve-del-approve')),
    );
    expect(
      requests.any(
        (request) =>
            request.url.path.endsWith('/deliverables/del-approve/approve'),
      ),
      isTrue,
    );

    await tapVisible(
      tester,
      find.byKey(const ValueKey('extension-approve-ext-1')),
    );
    final extension = requests.firstWhere(
      (request) => request.url.path.endsWith('/deadline-extensions/ext-1'),
    );
    expect(jsonDecode(extension.body), {'status': 'approved'});
  });

  testWidgets('freelancer workspace submits files and requests an extension', (
    tester,
  ) async {
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      workspaces: [workspaceFixture(id: 'ws-1', viewerRole: 'freelancer')],
    );
    await pumpPage(
      tester,
      const WorkspaceDetailPage(
        workspaceId: 'ws-1',
        pickArtifacts: fakeArtifacts,
      ),
    );

    expect(find.byKey(const ValueKey('workspace-submit')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('workspace-request-extension')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('deliverable-approve-del-1')),
      findsNothing,
    );

    await tapVisible(tester, find.byKey(const ValueKey('workspace-submit')));
    await tester.enterText(find.byType(TextField).last, 'Final files');
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Send deliverable'),
    );
    final submit = requests.firstWhere(
      (request) => request.url.path == '/api/v1/workspaces/ws-1/deliverables',
    );
    expect(jsonDecode(submit.body)['note'], 'Final files');
    expect(jsonDecode(submit.body)['fileKeys'], hasLength(1));

    await tapVisible(
      tester,
      find.byKey(const ValueKey('workspace-request-extension')),
    );
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).last,
      'More time for revisions',
    );
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Request extension'),
    );
    final extension = requests.firstWhere(
      (request) =>
          request.url.path == '/api/v1/workspaces/ws-1/deadline-extensions',
    );
    expect(jsonDecode(extension.body)['reason'], 'More time for revisions');
  });

  testWidgets('a participant opens a dispute from the workspace', (
    tester,
  ) async {
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      workspaces: [workspaceFixture(id: 'ws-1', viewerRole: 'client')],
    );
    await pumpPage(tester, const WorkspaceDetailPage(workspaceId: 'ws-1'));

    await tapVisible(
      tester,
      find.byKey(const ValueKey('workspace-open-dispute')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('dispute-reason')),
      'Late delivery',
    );
    await tester.enterText(
      find.byKey(const ValueKey('dispute-description')),
      'The files are two weeks late',
    );
    await tapVisible(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Open dispute'),
      ),
    );

    final open = requests.firstWhere(
      (request) => request.url.path == '/api/v1/workspaces/ws-1/disputes',
    );
    expect(jsonDecode(open.body), {
      'reason': 'Late delivery',
      'description': 'The files are two weeks late',
    });
    expect(find.byType(DisputeDetailPage), findsOneWidget);
  });

  testWidgets('dispute detail lets a participant attach evidence', (
    tester,
  ) async {
    final requests = <http.Request>[];
    installMockApi(
      requests: requests,
      disputes: [disputeFixture(id: 'dispute-1')],
    );
    await pumpPage(
      tester,
      const DisputeDetailPage(
        disputeId: 'dispute-1',
        pickArtifacts: fakeArtifacts,
      ),
    );

    expect(find.text('Scope mismatch'), findsOneWidget);
    expect(find.text('No evidence attached yet.'), findsOneWidget);

    await tapVisible(
      tester,
      find.byKey(const ValueKey('dispute-add-evidence')),
    );
    await tester.enterText(find.byType(TextField).last, 'Signed contract');
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Attach evidence'),
    );

    expect(
      requests.any(
        (request) => request.url.path == '/api/v1/disputes/dispute-1/evidence',
      ),
      isTrue,
    );
    expect(find.text('Signed contract'), findsOneWidget);
  });

  testWidgets('an outsider sees no workspace actions on a 404', (tester) async {
    installMockApi(
      handler: (request) => request.url.path == '/api/v1/workspaces/ws-other'
          ? Future.value(
              http.Response(
                jsonEncode({
                  'error': {
                    'code': 'not_found',
                    'message': 'Workspace not found',
                  },
                }),
                404,
              ),
            )
          : null,
    );
    await pumpPage(tester, const WorkspaceDetailPage(workspaceId: 'ws-other'));

    expect(find.text('Workspace not found'), findsOneWidget);
    expect(find.byKey(const ValueKey('workspace-submit')), findsNothing);
    expect(find.byKey(const ValueKey('workspace-open-dispute')), findsNothing);
  });
}
