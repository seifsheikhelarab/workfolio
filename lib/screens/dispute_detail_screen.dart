import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/api_client.dart';
import '../data/artifact_picker.dart';
import '../data/payment_data.dart';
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
        _error = 'Could not load this dispute. Check your connection.';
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
      _toast('Evidence added.');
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
        title: const AppText('Add evidence'),
        content: TextField(
          maxLines: 3,
          maxLength: 2000,
          onChanged: (value) => note = value,
          decoration: const InputDecoration(
            labelText: 'What does this file show? (optional)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, note.trim()),
            child: const AppText('Attach evidence'),
          ),
        ],
      ),
    );
  }

  Future<void> _copy(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (mounted) _toast('Link copied.');
  }

  @override
  Widget build(BuildContext context) {
    final dispute = _dispute;
    final viewerRole = dispute?['viewerRole'] as String? ?? '';
    final participant = viewerRole == 'client' || viewerRole == 'freelancer';
    final status = dispute?['status'] as String? ?? '';
    return Scaffold(
      appBar: AppBar(
        title: const AppText('Dispute'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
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
                      child: const AppText('Retry'),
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
                                    'Workspace dispute',
                                style: const TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Chip(label: AppText(_statusLabel(status))),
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
                          'Viewer role: ${viewerRole.isEmpty ? 'participant' : viewerRole}',
                        ),
                        if (dispute['workspace'] is Map)
                          AppText(
                            'Workspace: ${dispute['workspace']['title'] ?? ''} · '
                            '${egp((dispute['workspace']['amountMinor'] as num?)?.toInt() ?? 0)}',
                          ),
                        if (status == 'open')
                          const AppText(
                            'Resolution is handled by platform administrators.',
                            style: TextStyle(color: orange),
                          ),
                        if (participant && status == 'open') ...[
                          const SizedBox(height: 8),
                          FilledButton.icon(
                            key: const ValueKey('dispute-add-evidence'),
                            onPressed: _busy ? null : _addEvidence,
                            icon: const Icon(Icons.attach_file),
                            label: const AppText('Add evidence'),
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
                        const AppText(
                          'Evidence',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if ((dispute['evidence'] as List<dynamic>? ?? const [])
                            .isEmpty) ...[
                          const SizedBox(height: 8),
                          const AppText('No evidence attached yet.'),
                        ],
                        for (final evidence
                            in (dispute['evidence'] as List<dynamic>? ?? const [])
                                .cast<Map<String, dynamic>>()) ...[
                          const Divider(height: 26),
                          AppText(
                            evidence['submittedByName'] as String? ??
                                'Participant',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          if ((evidence['note'] as String? ?? '').isNotEmpty)
                            AppText(evidence['note'] as String),
                          AppText(
                            'File: ${(evidence['fileKey'] as String? ?? '').split('/').last}',
                          ),
                          if ((evidence['downloadUrl'] as String? ?? '')
                              .isNotEmpty)
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: TextButton.icon(
                                onPressed: () => _copy(
                                  evidence['downloadUrl'] as String,
                                ),
                                icon: const Icon(Icons.link, size: 18),
                                label: const AppText('Copy download link'),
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

String _statusLabel(Object? status) {
  final value = status?.toString() ?? '';
  if (value.isEmpty) return 'Unknown';
  return value
      .split('_')
      .map(
        (part) => part.isEmpty
            ? part
            : '${part[0].toUpperCase()}${part.substring(1)}',
      )
      .join(' ');
}
