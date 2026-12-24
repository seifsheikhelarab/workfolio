import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../data/api_client.dart';
import '../data/artifact_picker.dart';
import '../data/payment_data.dart';
import '../l10n/enum_labels.dart';
import '../widgets/common.dart';
import 'dispute_detail_screen.dart';

class WorkspaceDetailPage extends StatefulWidget {
  const WorkspaceDetailPage({
    super.key,
    required this.workspaceId,
    this.pickArtifacts = pickArtifactFiles,
  });

  final String workspaceId;
  final Future<List<PickedArtifact>> Function() pickArtifacts;

  @override
  State<WorkspaceDetailPage> createState() => _WorkspaceDetailPageState();
}

class _WorkspaceDetailPageState extends State<WorkspaceDetailPage> {
  Map<String, dynamic>? _workspace;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) setState(() => _loading = true);
    try {
      final workspace = await ApiClient.instance.workspace(widget.workspaceId);
      if (!mounted) return;
      setState(() {
        _workspace = workspace;
        _error = null;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = context.l10n.noticeCouldNotLoadProject;
        _loading = false;
      });
    }
  }

  String get _role => _workspace?['viewerRole'] as String? ?? '';
  bool get _isClient => _role == 'client';
  bool get _isFreelancer => _role == 'freelancer';
  String get _workStatus => _workspace?['workStatus'] as String? ?? '';

  bool get _canSubmit =>
      _isFreelancer &&
      (_workStatus == 'active' || _workStatus == 'revision_requested');
  bool get _canExtend =>
      _isFreelancer &&
      _workStatus != 'completed' &&
      _workStatus != 'cancelled' &&
      _workStatus != 'disputed';
  bool get _canDispute =>
      _role.isNotEmpty &&
      (_workStatus == 'active' ||
          _workStatus == 'submitted' ||
          _workStatus == 'revision_requested');

  List<Map<String, dynamic>> _rows(String key) =>
      (_workspace?[key] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>();

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: AppText(message)));
  }

  Future<void> _run(Future<void> Function() action, String success) async {
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return;
      _toast(success);
      await _load();
    } on ApiException catch (error) {
      if (mounted) _toast(error.message);
    } catch (_) {
      if (mounted) _toast('Could not reach the server.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _approve(Map<String, dynamic> deliverable) => _run(
    () => ApiClient.instance.approveDeliverable(
      widget.workspaceId,
      deliverable['id'] as String,
    ),
    context.l10n.workspaceDeliverableApproved,
  );

  Future<void> _requestRevision(Map<String, dynamic> deliverable) async {
    final note = await _textDialog(
      title: context.l10n.workspaceRequestRevisionTitle,
      label: context.l10n.workspaceWhatShouldChange,
      action: 'Send request',
    );
    if (note == null || !mounted) return;
    await _run(
      () => ApiClient.instance.requestRevision(
        widget.workspaceId,
        deliverable['id'] as String,
        reviewNote: note,
      ),
      context.l10n.workspaceRevisionRequested,
    );
  }

  Future<void> _download(Map<String, dynamic> deliverable, String key) async {
    try {
      final data = await ApiClient.instance.deliverableDownload(
        widget.workspaceId,
        deliverable['id'] as String,
        key,
      );
      if (!mounted) return;
      await _showLink(data['url'] as String? ?? '');
    } on ApiException catch (error) {
      if (mounted) _toast(error.message);
    } catch (_) {
      if (mounted) _toast('Could not reach the server.');
    }
  }

  Future<void> _showLink(String url) => showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: AppText(context.l10n.workspaceauthorizedDownloadLink),
      content: SelectableText(url),
      actions: [
        TextButton(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: url));
            if (dialogContext.mounted) Navigator.pop(dialogContext);
          },
          child: AppText(context.l10n.workspacecopyLink),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: AppText(context.l10n.profileclose),
        ),
      ],
    ),
  );

  Future<String?> _textDialog({
    required String title,
    required String label,
    required String action,
  }) {
    var text = '';
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: AppText(title),
        content: TextField(
          maxLines: 3,
          maxLength: 2000,
          onChanged: (value) => text = value,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: AppText(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, text.trim()),
            child: AppText(action),
          ),
        ],
      ),
    );
  }

  Future<void> _submitDeliverable() async {
    final artifacts = await widget.pickArtifacts();
    if (artifacts.isEmpty || !mounted) return;
    final note = await _textDialog(
      title: context.l10n.workspacesubmitDeliverable,
      label: context.l10n.workspaceNoteForClient,
      action: 'Send deliverable',
    );
    if (note == null || !mounted) return;
    await _run(() async {
      final keys = <String>[];
      for (final artifact in artifacts) {
        keys.add(
          await ApiClient.instance.uploadBytes(
            area: 'deliverable',
            contentType: contentTypeForDocument(artifact.name, artifact.bytes),
            bytes: artifact.bytes,
          ),
        );
      }
      await ApiClient.instance.submitDeliverable(
        widget.workspaceId,
        fileKeys: keys,
        note: note,
      );
    }, context.l10n.workspaceDeliverableSubmitted);
  }

  Future<void> _requestExtension() async {
    final current = DateTime.tryParse(_workspace?['deadline'] as String? ?? '');
    final initial = (current ?? DateTime.now()).add(const Duration(days: 7));
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (date == null || !mounted) return;
    final reason = await _textDialog(
      title: context.l10n.workspaceRequestDeadlineExtension,
      label: context.l10n.workspaceWhyMoreTime,
      action: 'Request extension',
    );
    if (reason == null || !mounted) return;
    await _run(
      () => ApiClient.instance.requestDeadlineExtension(
        widget.workspaceId,
        proposedDeadline: date,
        reason: reason,
      ),
      context.l10n.workspaceExtensionRequested,
    );
  }

  Future<void> _respondExtension(
    Map<String, dynamic> extension,
    String status,
  ) => _run(
    () => ApiClient.instance.respondToDeadlineExtension(
      widget.workspaceId,
      extension['id'] as String,
      status,
    ),
    status == 'approved' ? 'Deadline extended.' : 'Extension rejected.',
  );

  Future<void> _openDispute() async {
    var reason = '';
    var description = '';
    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: AppText(context.l10n.workspaceopenADispute),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const ValueKey('dispute-reason'),
                maxLength: 200,
                onChanged: (value) => reason = value,
                decoration: InputDecoration(
                  labelText: context.l10n.workspaceReason,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('dispute-description'),
                maxLines: 4,
                maxLength: 4000,
                onChanged: (value) => description = value,
                decoration: InputDecoration(
                  labelText: context.l10n.workspaceWhatHappened,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: AppText(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () {
              if (reason.trim().isEmpty || description.trim().isEmpty) {
                return;
              }
              Navigator.pop(dialogContext, true);
            },
            child: AppText(context.l10n.workspaceopenDispute),
          ),
        ],
      ),
    );
    if (submitted != true || !mounted) return;
    try {
      final dispute = await ApiClient.instance.openDispute(
        widget.workspaceId,
        reason: reason.trim(),
        description: description.trim(),
      );
      if (!mounted) return;
      _toast(context.l10n.workspaceDisputeOpenedFrozen);
      await _load();
      if (!mounted) return;
      await Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => DisputeDetailPage(disputeId: dispute['id'] as String),
        ),
      );
      if (mounted) await _load();
    } on ApiException catch (error) {
      if (mounted) _toast(error.message);
    } catch (_) {
      if (mounted) _toast('Could not reach the server.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final workspace = _workspace;
    return Scaffold(
      appBar: AppBar(
        title: AppText(context.l10n.messagesprojectWorkspace),
        actions: [
          IconButton(
            tooltip: context.l10n.workspaceRefresh,
            onPressed: _busy ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: PageFrame(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null || workspace == null
            ? CardBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      _error ?? 'Workspace not found',
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _load,
                      child: AppText(context.l10n.commonRetry),
                    ),
                  ],
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(workspace),
                  const SizedBox(height: 16),
                  _deliverables(),
                  const SizedBox(height: 16),
                  _extensions(),
                ],
              ),
      ),
    );
  }

  Widget _header(Map<String, dynamic> workspace) {
    final deadline = DateTime.tryParse(workspace['deadline'] as String? ?? '');
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  workspace['title'] as String? ?? 'Project',
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Chip(
                label: AppText(
                  localizedEnumLabel(context, workspace['workStatus']),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          AppText(
            context.l10n.workspaceParties(
              workspace['clientName'] as String? ?? context.l10n.enumClient,
              workspace['freelancerName'] as String? ??
                  context.l10n.enumFreelancer,
            ),
          ),
          const SizedBox(height: 8),
          AppText(
            context.l10n.workspaceContractSummary(
              egp((workspace['amountMinor'] as num?)?.toInt() ?? 0),
              egp((workspace['commissionMinor'] as num?)?.toInt() ?? 0),
              egp((workspace['netMinor'] as num?)?.toInt() ?? 0),
            ),
          ),
          AppText(
            context.l10n.workspacePaymentStatus(
              localizedEnumLabel(context, workspace['paymentStatus']),
            ),
          ),
          if (deadline != null)
            AppText(
              context.l10n.deadlineLabel(
                DateFormat.yMMMd(
                  Localizations.localeOf(context).toString(),
                ).format(deadline),
              ),
            ),
          const SizedBox(height: 8),
          Chip(
            avatar: const Icon(Icons.person_outline, size: 18),
            label: AppText(
              context.l10n.workspaceYourRole(
                _role.isEmpty
                    ? context.l10n.enumParticipant
                    : localizedEnumLabel(context, _role),
              ),
            ),
          ),
          if (_workStatus == 'disputed')
            AppText(
              context.l10n.workspaceanOpenDisputeFreezesDeliverable,
              style: const TextStyle(color: orange),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (_canSubmit)
                FilledButton.icon(
                  key: const ValueKey('workspace-submit'),
                  onPressed: _busy ? null : _submitDeliverable,
                  icon: const Icon(Icons.upload_file),
                  label: AppText(context.l10n.workspacesubmitDeliverable),
                ),
              if (_canExtend)
                OutlinedButton.icon(
                  key: const ValueKey('workspace-request-extension'),
                  onPressed: _busy ? null : _requestExtension,
                  icon: const Icon(Icons.event_available_outlined),
                  label: AppText(context.l10n.workspacerequestExtension),
                ),
              if (_canDispute)
                OutlinedButton.icon(
                  key: const ValueKey('workspace-open-dispute'),
                  onPressed: _busy ? null : _openDispute,
                  icon: const Icon(Icons.gavel_outlined),
                  label: AppText(context.l10n.workspaceopenDispute),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _deliverables() {
    final deliverables = _rows('deliverables');
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            context.l10n.workspacedeliverables,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          if (deliverables.isEmpty) ...[
            const SizedBox(height: 8),
            AppText(context.l10n.emptyNoDeliverables),
          ],
          for (final deliverable in deliverables) ...[
            const Divider(height: 28),
            Row(
              children: [
                Expanded(
                  child: AppText(
                    context.l10n.workspaceSubmittedOn(
                      _shortDate(context, deliverable['createdAt']),
                    ),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Chip(
                  label: AppText(
                    localizedEnumLabel(context, deliverable['status']),
                  ),
                ),
              ],
            ),
            if ((deliverable['note'] as String? ?? '').isNotEmpty)
              AppText(deliverable['note'] as String),
            if ((deliverable['reviewNote'] as String? ?? '').isNotEmpty)
              AppText(
                context.l10n.workspaceReviewNote(
                  deliverable['reviewNote'] as String,
                ),
                style: const TextStyle(color: orange),
              ),
            const SizedBox(height: 6),
            for (final key
                in (deliverable['fileKeys'] as List<dynamic>? ?? const [])
                    .cast<String>())
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => _download(deliverable, key),
                  icon: const Icon(Icons.download_outlined, size: 18),
                  label: AppText(key.split('/').last),
                ),
              ),
            if (_isClient && deliverable['status'] == 'submitted') ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    key: ValueKey('deliverable-approve-${deliverable['id']}'),
                    onPressed: _busy ? null : () => _approve(deliverable),
                    child: AppText(context.l10n.workspaceapprove),
                  ),
                  OutlinedButton(
                    key: ValueKey('deliverable-revision-${deliverable['id']}'),
                    onPressed: _busy
                        ? null
                        : () => _requestRevision(deliverable),
                    child: AppText(context.l10n.workspacerequestRevision),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _extensions() {
    final extensions = _rows('extensions');
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            context.l10n.workspacedeadlineExtensions,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          if (extensions.isEmpty) ...[
            const SizedBox(height: 8),
            AppText(context.l10n.emptyNoExtensionRequests),
          ],
          for (final extension in extensions) ...[
            const Divider(height: 28),
            Row(
              children: [
                Expanded(
                  child: AppText(
                    context.l10n.workspaceProposedDeadline(
                      _shortDate(context, extension['proposedDeadline']),
                    ),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Chip(
                  label: AppText(
                    localizedEnumLabel(context, extension['status']),
                  ),
                ),
              ],
            ),
            if ((extension['reason'] as String? ?? '').isNotEmpty)
              AppText(extension['reason'] as String),
            if (_isClient && extension['status'] == 'pending') ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    key: ValueKey('extension-approve-${extension['id']}'),
                    onPressed: _busy
                        ? null
                        : () => _respondExtension(extension, 'approved'),
                    child: AppText(context.l10n.workspaceapprove),
                  ),
                  OutlinedButton(
                    key: ValueKey('extension-reject-${extension['id']}'),
                    onPressed: _busy
                        ? null
                        : () => _respondExtension(extension, 'rejected'),
                    child: AppText(context.l10n.workspacereject),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}

String _shortDate(BuildContext context, Object? value) {
  final date = DateTime.tryParse(value?.toString() ?? '');
  if (date == null) return '';
  return DateFormat.yMMMd(
    Localizations.localeOf(context).toString(),
  ).format(date.toLocal());
}
