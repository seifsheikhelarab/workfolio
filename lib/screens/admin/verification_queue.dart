part of '../admin_screen.dart';

// ---------------------------------------------------------------------------
// Verification queue.
// ---------------------------------------------------------------------------

class AdminVerificationQueue extends StatefulWidget {
  const AdminVerificationQueue({super.key});

  @override
  State<AdminVerificationQueue> createState() => _AdminVerificationQueueState();
}

class _AdminVerificationQueueState extends State<AdminVerificationQueue> {
  String? _status;
  List<Map<String, dynamic>> _items = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final items = await ApiClient.instance.adminVerifications(
        status: _status,
      );
      if (!mounted) return;
      setState(() {
        _items = items;
        _error = null;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _adminError(error);
        _loading = false;
      });
    }
  }

  Future<void> _open(Map<String, dynamic> item) async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => _VerificationReviewDialog(item: item),
    );
    if (changed == true) await _load();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const AppText(
        'Identity and company documents awaiting review.',
        style: TextStyle(fontSize: 13),
      ),
      const SizedBox(height: 10),
      _QueueFilters(
        options: const [
          ('All', null),
          ('Pending', 'pending'),
          ('Approved', 'approved'),
          ('Rejected', 'rejected'),
        ],
        selected: _status,
        onSelected: (value) {
          setState(() => _status = value);
          _load();
        },
      ),
      const SizedBox(height: 14),
      _QueueBody(
        loading: _loading,
        error: _error,
        onRetry: _load,
        empty: 'No verification requests in this filter.',
        children: [
          for (final item in _items)
            CardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AppText(
                          item['subjectName'] as String? ??
                              item['subjectId'] as String? ??
                              'Account',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _StatusChip(item['status'] as String? ?? 'pending'),
                    ],
                  ),
                  const SizedBox(height: 5),
                  AppText(
                    '${_adminTitle(item['subjectType'] as String? ?? '')} · '
                    '${item['subjectId'] ?? ''} · '
                    'submitted ${_adminDate(item['submittedAt'])}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  if ((item['reviewNote'] as String? ?? '').isNotEmpty)
                    AppText(
                      'Review note: ${item['reviewNote']}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: OutlinedButton.icon(
                      key: ValueKey('verification-open-${item['id']}'),
                      onPressed: () => _open(item),
                      icon: const Icon(Icons.visibility_outlined, size: 18),
                      label: AppText(
                        item['status'] == 'pending' ? 'Review' : 'View',
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ],
  );
}

class _VerificationReviewDialog extends StatefulWidget {
  const _VerificationReviewDialog({required this.item});
  final Map<String, dynamic> item;

  @override
  State<_VerificationReviewDialog> createState() =>
      _VerificationReviewDialogState();
}

class _VerificationReviewDialogState extends State<_VerificationReviewDialog> {
  final _note = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _decide(String status) async {
    final item = widget.item;
    final approved = status == 'approved';
    final confirmed = await _confirmAdminAction(
      context,
      title: approved ? 'Approve verification?' : 'Reject verification?',
      message: approved
          ? 'This grants verified status to ${item['subjectName'] ?? item['subjectId']}. The decision is recorded and the account is notified.'
          : 'This marks ${item['subjectName'] ?? item['subjectId']} as rejected. Add a note so the account knows what to fix.',
      confirmLabel: approved ? 'Approve' : 'Reject',
      destructive: !approved,
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ApiClient.instance.adminReviewVerification(
        item['id'] as String,
        status: status,
        note: _note.text.trim(),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = _adminError(error);
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final documents = (item['documents'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
    return AlertDialog(
      title: AppText(item['subjectName'] as String? ?? 'Verification request'),
      content: SizedBox(
        width: 620,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _DetailRow('Subject', item['subjectId'] as String? ?? ''),
              _DetailRow(
                'Type',
                _adminTitle(item['subjectType'] as String? ?? ''),
              ),
              _DetailRow(
                'Status',
                _adminTitle(item['status'] as String? ?? ''),
              ),
              _DetailRow('Submitted', _adminDate(item['submittedAt'])),
              if (item['reviewedAt'] != null)
                _DetailRow('Reviewed', _adminDate(item['reviewedAt'])),
              const Divider(height: 22),
              const AppText(
                'Signed document previews',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _SignedPreview(
                label: 'ID photo',
                url: item['idPhotoUrl'] as String?,
                fileKey: item['idPhotoKey'] as String?,
              ),
              _SignedPreview(
                label: 'Selfie',
                url: item['selfieUrl'] as String?,
                fileKey: item['selfieKey'] as String?,
              ),
              for (final document in documents)
                _SignedPreview(
                  label: _adminTitle(
                    document['category'] as String? ?? 'Document',
                  ),
                  url: document['url'] as String?,
                  fileKey: document['key'] as String?,
                ),
              if (item['status'] == 'pending') ...[
                const Divider(height: 22),
                TextField(
                  key: const ValueKey('verification-note'),
                  controller: _note,
                  maxLength: 1000,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Review note (shared with the account)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 8),
                AppText(_error!, style: const TextStyle(color: orange)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: const AppText('Close'),
        ),
        if (item['status'] == 'pending') ...[
          OutlinedButton(
            key: const ValueKey('verification-reject'),
            onPressed: _busy ? null : () => _decide('rejected'),
            child: const AppText('Reject'),
          ),
          FilledButton(
            key: const ValueKey('verification-approve'),
            onPressed: _busy ? null : () => _decide('approved'),
            child: _busy
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const AppText('Approve'),
          ),
        ],
      ],
    );
  }
}
