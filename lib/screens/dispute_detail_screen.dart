import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../data/api_client.dart';
import '../data/artifact_picker.dart';
import '../data/payment_data.dart';
import '../l10n/enum_labels.dart';
import '../widgets/common.dart';

class DisputeDetailPage extends StatefulWidget {
  const DisputeDetailPage({
    super.key,
    required this.disputeId,
    this.pickArtifacts = pickArtifactFiles,
  });

  final String disputeId;
  final Future<List<PickedArtifact>> Function() pickArtifacts;

  @override
  State<DisputeDetailPage> createState() => _DisputeDetailPageState();
}

class _DisputeDetailPageState extends State<DisputeDetailPage> {
  Map<String, dynamic>? _dispute;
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
      final dispute = await ApiClient.instance.dispute(widget.disputeId);
      if (!mounted) return;
      setState(() {
        _dispute = dispute;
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
        _error = context.l10n.noticeCouldNotLoadDispute;
        _loading = false;
      });
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: AppText(message)));
  }

  Future<void> _addEvidence() async {
    final artifacts = await widget.pickArtifacts();
    if (artifacts.isEmpty || !mounted) return;
    final note = await _noteDialog();
    if (note == null || !mounted) return;
    setState(() => _busy = true);
    try {
      for (final artifact in artifacts) {
        final key = await ApiClient.instance.uploadBytes(
          area: 'dispute_evidence',
          contentType: contentTypeForDocument(artifact.name, artifact.bytes),
          bytes: artifact.bytes,
        );
        await ApiClient.instance.addDisputeEvidence(
          widget.disputeId,
          fileKey: key,
          note: note,
        );
      }
      if (!mounted) return;
      _toast(context.l10n.workspaceEvidenceAdded);
      await _load();
    } on ApiException catch (error) {
      if (mounted) _toast(error.message);
    } catch (_) {
      if (mounted) _toast('Could not reach the server.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _noteDialog() {
    var note = '';
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: AppText(context.l10n.workspaceaddEvidence),
        content: TextField(
          maxLines: 3,
          maxLength: 2000,
          onChanged: (value) => note = value,
          decoration: InputDecoration(
            labelText: context.l10n.disputeWhatDoesFileShow,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: AppText(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, note.trim()),
            child: AppText(context.l10n.workspaceattachEvidence),
          ),
        ],
      ),
    );
  }

  Future<void> _copy(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (mounted) _toast(context.l10n.commonLinkCopied);
  }

  @override
  Widget build(BuildContext context) {
    final dispute = _dispute;
    final viewerRole = dispute?['viewerRole'] as String? ?? '';
    final participant = viewerRole == 'client' || viewerRole == 'freelancer';
    final status = dispute?['status'] as String? ?? '';
    return Scaffold(
      appBar: AppBar(
        title: AppText(context.l10n.workspacedispute),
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
            : _error != null || dispute == null
            ? CardBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      _error ?? 'Dispute not found',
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
                  CardBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: AppText(
                                dispute['workspaceTitle'] as String? ??
                                    context.l10n.workspaceDisputeTitle,
                                style: const TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Chip(
                              label: AppText(
                                localizedEnumLabel(context, status),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        AppText(
                          dispute['reason'] as String? ?? '',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        AppText(dispute['description'] as String? ?? ''),
                        const SizedBox(height: 8),
                        AppText(
                          context.l10n.disputeViewerRole(
                            viewerRole.isEmpty
                                ? context.l10n.enumParticipant
                                : localizedEnumLabel(context, viewerRole),
                          ),
                        ),
                        if (dispute['workspace'] is Map)
                          AppText(
                            context.l10n.disputeWorkspaceMeta(
                              dispute['workspace']['title'] as String? ?? '',
                              egp(
                                (dispute['workspace']['amountMinor'] as num?)
                                        ?.toInt() ??
                                    0,
                              ),
                            ),
                          ),
                        if (status == 'open')
                          AppText(
                            context.l10n.workspaceresolutionIsHandledByPlatform,
                            style: const TextStyle(color: orange),
                          ),
                        if (participant && status == 'open') ...[
                          const SizedBox(height: 8),
                          FilledButton.icon(
                            key: const ValueKey('dispute-add-evidence'),
                            onPressed: _busy ? null : _addEvidence,
                            icon: const Icon(Icons.attach_file),
                            label: AppText(context.l10n.workspaceaddEvidence),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  CardBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          context.l10n.workspaceevidence,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if ((dispute['evidence'] as List<dynamic>? ?? const [])
                            .isEmpty) ...[
                          const SizedBox(height: 8),
                          AppText(context.l10n.workspacenoEvidenceAttachedYet),
                        ],
                        for (final evidence
                            in (dispute['evidence'] as List<dynamic>? ??
                                    const [])
                                .cast<Map<String, dynamic>>()) ...[
                          const Divider(height: 26),
                          AppText(
                            evidence['submittedByName'] as String? ??
                                context.l10n.enumParticipant,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          if ((evidence['note'] as String? ?? '').isNotEmpty)
                            AppText(evidence['note'] as String),
                          AppText(
                            context.l10n.disputeEvidenceFile(
                              (evidence['fileKey'] as String? ?? '')
                                  .split('/')
                                  .last,
                            ),
                          ),
                          if ((evidence['downloadUrl'] as String? ?? '')
                              .isNotEmpty)
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: TextButton.icon(
                                onPressed: () =>
                                    _copy(evidence['downloadUrl'] as String),
                                icon: const Icon(Icons.link, size: 18),
                                label: AppText(
                                  context.l10n.workspacecopyDownloadLink,
                                ),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
