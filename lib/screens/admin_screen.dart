import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/account_store.dart';
import '../data/api_client.dart';
import '../data/payment_data.dart';
import '../widgets/common.dart';

/// Admin console: the platform moderation queues.
///
/// Every queue calls `/api/v1/admin/*`; the server is the authority and answers
/// 403 for non-admins. The section is only linked for [AccountRole.platformAdmin]
/// and the page also guards itself, so a stale navigation state cannot render
/// admin data to anyone else.
class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  static const _queues = <(String, String, IconData)>[
    ('verification', 'Verification', Icons.verified_user_outlined),
    ('reports', 'Reports', Icons.flag_outlined),
    ('feedback', 'Feedback', Icons.feedback_outlined),
    ('disputes', 'Disputes', Icons.gavel_outlined),
    ('payouts', 'Payouts', Icons.account_balance_wallet_outlined),
    ('safety', 'Chat safety', Icons.shield_outlined),
    ('consultations', 'Consultations', Icons.support_agent_rounded),
    ('users', 'Users', Icons.manage_accounts_outlined),
  ];

  String _selected = 'verification';

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AccountStore.instance,
    builder: (context, _) {
      if (!AccountStore.instance.isAdmin) {
        return const PageFrame(
          child: CardBox(
            key: ValueKey('admin-access-denied'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  'Admin access required',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 8),
                AppText(
                  'This area is restricted to platform administrators. '
                  'You do not have permission to view admin screens or data.',
                ),
              ],
            ),
          ),
        );
      }
      return PageFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        'Admin console',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color:
                              (Theme.of(context).brightness == Brightness.dark
                              ? canvas
                              : navy),
                          fontFamily: displayFont,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const AppText(
                        'Moderation queues. Sensitive actions ask for confirmation '
                        'and a reason, and the server records the reviewer.',
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final queue in _queues)
                  ChoiceChip(
                    key: ValueKey('admin-queue-${queue.$1}'),
                    avatar: Icon(queue.$3, size: 17),
                    label: AppText(queue.$2),
                    selected: _selected == queue.$1,
                    onSelected: (_) => setState(() => _selected = queue.$1),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            switch (_selected) {
              'reports' => const AdminReportsQueue(),
              'feedback' => const AdminFeedbackQueue(),
              'disputes' => const AdminDisputesQueue(),
              'payouts' => const AdminPayoutsQueue(),
              'safety' => const AdminSafetyAlertsQueue(),
              'consultations' => const AdminConsultationsQueue(),
              'users' => const AdminUserModeration(),
              _ => const AdminVerificationQueue(),
            },
          ],
        ),
      );
    },
  );
}

// ---------------------------------------------------------------------------
// Shared pieces.
// ---------------------------------------------------------------------------

String _adminDate(Object? value) {
  final date = DateTime.tryParse(value?.toString() ?? '');
  if (date == null) return '—';
  final local = date.toLocal();
  return '${local.day.toString().padLeft(2, '0')}/'
      '${local.month.toString().padLeft(2, '0')}/${local.year}';
}

String _adminTitle(String value) => value.isEmpty
    ? 'Unknown'
    : value
          .split('_')
          .map(
            (part) => part.isEmpty
                ? part
                : '${part[0].toUpperCase()}${part.substring(1)}',
          )
          .join(' ');

String _adminError(Object error) {
  if (error is ApiException) {
    return switch (error.statusCode) {
      401 => 'Your session expired. Sign in again.',
      403 => 'Admin access required (403): ${error.message}',
      _ => error.message,
    };
  }
  return 'Could not reach the server.';
}

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.status);
  final String status;

  @override
  Widget build(BuildContext context) {
    final value = status.toLowerCase();
    final positive =
        value.contains('approved') ||
        value.contains('resolved') ||
        value == 'reviewed' ||
        value == 'paid' ||
        value == 'answered';
    final negative = value == 'rejected' || value == 'dismissed';
    final background = positive
        ? const Color(0xffe8f4ec)
        : negative
        ? const Color(0xffeceff3)
        : const Color(0xfffff0e8);
    final foreground = positive
        ? Colors.green
        : negative
        ? Colors.blueGrey
        : const Color(0xffb95026);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: AppText(
        _adminTitle(status),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: foreground,
        ),
      ),
    );
  }
}

class _QueueFilters extends StatelessWidget {
  const _QueueFilters({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<(String, String?)> options;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final option in options)
        ChoiceChip(
          label: AppText(option.$1),
          selected: selected == option.$2,
          onSelected: (_) => onSelected(option.$2),
        ),
    ],
  );
}

class _QueueBody extends StatelessWidget {
  const _QueueBody({
    required this.loading,
    required this.error,
    required this.onRetry,
    required this.empty,
    required this.children,
  });

  final bool loading;
  final String? error;
  final VoidCallback onRetry;
  final String empty;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (error != null) {
      return CardBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(error!),
            const SizedBox(height: 8),
            TextButton(onPressed: onRetry, child: const AppText('Retry')),
          ],
        ),
      );
    }
    if (children.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: AppText(empty),
      );
    }
    return Column(
      children: [
        for (final child in children)
          Padding(padding: const EdgeInsets.only(bottom: 10), child: child),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 130, child: AppText(label)),
        const SizedBox(width: 8),
        Expanded(
          child: AppText(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

/// Shows a signed document URL inline when the server returned one.
class _SignedPreview extends StatelessWidget {
  const _SignedPreview({required this.label, this.url, this.fileKey});
  final String label;
  final String? url;
  final String? fileKey;

  @override
  Widget build(BuildContext context) {
    final signed = url ?? '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          if (signed.isEmpty)
            AppText(
              fileKey == null || fileKey!.isEmpty
                  ? 'Not provided'
                  : 'No signed preview link · $fileKey',
              style: const TextStyle(fontSize: 12),
            )
          else ...[
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                signed,
                height: 150,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stack) => const Row(
                  children: [
                    Icon(Icons.image_not_supported_outlined, size: 18),
                    SizedBox(width: 6),
                    AppText('Preview unavailable for this file type'),
                  ],
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: signed));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: AppText('Signed link copied.')),
                  );
                }
              },
              icon: const Icon(Icons.link, size: 17),
              label: const AppText('Copy signed link'),
            ),
          ],
        ],
      ),
    );
  }
}

Future<bool> _confirmAdminAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: AppText(title),
      content: AppText(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const AppText('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('admin-confirm-action'),
          style: destructive
              ? FilledButton.styleFrom(backgroundColor: orange)
              : null,
          onPressed: () => Navigator.pop(dialogContext, true),
          child: AppText(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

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

// ---------------------------------------------------------------------------
// Reports queue.
// ---------------------------------------------------------------------------

class AdminReportsQueue extends StatefulWidget {
  const AdminReportsQueue({super.key});

  @override
  State<AdminReportsQueue> createState() => _AdminReportsQueueState();
}

class _AdminReportsQueueState extends State<AdminReportsQueue> {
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
      final items = await ApiClient.instance.adminReports(status: _status);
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

  Future<void> _resolve(Map<String, dynamic> item) async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => _ReportResolveDialog(item: item),
    );
    if (changed == true) await _load();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const AppText(
        'User reports with optional takedown or author ban.',
        style: TextStyle(fontSize: 13),
      ),
      const SizedBox(height: 10),
      _QueueFilters(
        options: const [
          ('All', null),
          ('Open', 'open'),
          ('Reviewed', 'reviewed'),
          ('Dismissed', 'dismissed'),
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
        empty: 'No reports in this filter.',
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
                          '${_adminTitle(item['targetType'] as String? ?? '')} report',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _StatusChip(item['status'] as String? ?? 'open'),
                    ],
                  ),
                  const SizedBox(height: 5),
                  AppText(
                    'Target ${item['targetId'] ?? ''} · '
                    'reported ${_adminDate(item['createdAt'])}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  AppText(item['reason'] as String? ?? ''),
                  if (item['action'] != null)
                    AppText(
                      'Previous action: ${_adminTitle(item['action'] as String)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: OutlinedButton.icon(
                      key: ValueKey('report-open-${item['id']}'),
                      onPressed: () => _resolve(item),
                      icon: const Icon(Icons.gavel_outlined, size: 18),
                      label: const AppText('Resolve'),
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

class _ReportResolveDialog extends StatefulWidget {
  const _ReportResolveDialog({required this.item});
  final Map<String, dynamic> item;

  @override
  State<_ReportResolveDialog> createState() => _ReportResolveDialogState();
}

class _ReportResolveDialogState extends State<_ReportResolveDialog> {
  final _note = TextEditingController();
  final _expires = TextEditingController();
  String _status = 'reviewed';
  String _action = 'none';
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    _expires.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final expiresInDays = int.tryParse(_expires.text.trim());
    final ban = _action == 'ban_user';
    final confirmed = await _confirmAdminAction(
      context,
      title: ban
          ? 'Ban the reported author?'
          : _action == 'takedown'
          ? 'Take down the reported content?'
          : 'Resolve this report?',
      message: [
        'The report will be marked $_status.',
        if (_action == 'takedown')
          'The reported content is soft-deleted and disappears from the app.',
        if (ban)
          'The reported author is banned${expiresInDays == null ? ' permanently' : ' for $expiresInDays day(s)'}. The reason is stored on the account.',
        'This decision is recorded against your admin account.',
      ].join('\n'),
      confirmLabel: ban
          ? 'Ban author'
          : _action == 'takedown'
          ? 'Take down'
          : 'Resolve',
      destructive: ban || _action == 'takedown',
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ApiClient.instance.adminResolveReport(
        widget.item['id'] as String,
        status: _status,
        action: _action,
        note: _note.text.trim(),
        expiresInDays: ban ? expiresInDays : null,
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
    return AlertDialog(
      title: const AppText('Resolve report'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailRow(
                'Target',
                '${item['targetType']} · ${item['targetId']}',
              ),
              _DetailRow('Reason', item['reason'] as String? ?? ''),
              _DetailRow(
                'Status',
                _adminTitle(item['status'] as String? ?? ''),
              ),
              const Divider(height: 20),
              DropdownButtonFormField<String>(
                key: const ValueKey('report-status'),
                initialValue: _status,
                decoration: const InputDecoration(
                  labelText: 'Resolution status',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'reviewed',
                    child: AppText('Reviewed'),
                  ),
                  DropdownMenuItem(
                    value: 'dismissed',
                    child: AppText('Dismissed'),
                  ),
                ],
                onChanged: (value) =>
                    setState(() => _status = value ?? 'reviewed'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                key: const ValueKey('report-action'),
                initialValue: _action,
                decoration: const InputDecoration(
                  labelText: 'Moderation action',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'none', child: AppText('No action')),
                  DropdownMenuItem(
                    value: 'takedown',
                    child: AppText('Take down content'),
                  ),
                  DropdownMenuItem(
                    value: 'ban_user',
                    child: AppText('Ban author'),
                  ),
                ],
                onChanged: (value) => setState(() => _action = value ?? 'none'),
              ),
              if (_action != 'none') ...[
                const SizedBox(height: 10),
                TextField(
                  key: const ValueKey('report-note'),
                  controller: _note,
                  maxLength: 1000,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Reason / note (audit record)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
              if (_action == 'ban_user') ...[
                const SizedBox(height: 10),
                TextField(
                  key: const ValueKey('report-expires'),
                  controller: _expires,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Ban duration in days (empty = permanent)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 10),
                AppText(_error!, style: const TextStyle(color: orange)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: const AppText('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('report-confirm'),
          onPressed: _busy ? null : _submit,
          child: const AppText('Apply'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Feedback queue.
// ---------------------------------------------------------------------------

class AdminFeedbackQueue extends StatefulWidget {
  const AdminFeedbackQueue({super.key});

  @override
  State<AdminFeedbackQueue> createState() => _AdminFeedbackQueueState();
}

class _AdminFeedbackQueueState extends State<AdminFeedbackQueue> {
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
      final items = await ApiClient.instance.adminFeedback(status: _status);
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

  Future<void> _triage(Map<String, dynamic> item) async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => _FeedbackTriageDialog(item: item),
    );
    if (changed == true) await _load();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const AppText(
        'Product feedback submitted by users.',
        style: TextStyle(fontSize: 13),
      ),
      const SizedBox(height: 10),
      _QueueFilters(
        options: const [
          ('All', null),
          ('Open', 'open'),
          ('Triaged', 'triaged'),
          ('Resolved', 'resolved'),
          ('Dismissed', 'dismissed'),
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
        empty: 'No feedback in this filter.',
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
                          item['subject'] as String? ?? 'Feedback',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _StatusChip(item['status'] as String? ?? 'open'),
                    ],
                  ),
                  const SizedBox(height: 5),
                  AppText(
                    '${_adminTitle(item['type'] as String? ?? '')} · '
                    '${item['userName'] ?? item['userEmail'] ?? 'Guest'} · '
                    '${_adminDate(item['createdAt'])}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  AppText(
                    item['body'] as String? ?? '',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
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
                      key: ValueKey('feedback-open-${item['id']}'),
                      onPressed: () => _triage(item),
                      icon: const Icon(Icons.rate_review_outlined, size: 18),
                      label: const AppText('Triage'),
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

class _FeedbackTriageDialog extends StatefulWidget {
  const _FeedbackTriageDialog({required this.item});
  final Map<String, dynamic> item;

  @override
  State<_FeedbackTriageDialog> createState() => _FeedbackTriageDialogState();
}

class _FeedbackTriageDialogState extends State<_FeedbackTriageDialog> {
  final _note = TextEditingController();
  late String _status = widget.item['status'] as String? ?? 'open';
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ApiClient.instance.adminTriageFeedback(
        widget.item['id'] as String,
        status: _status,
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
    return AlertDialog(
      title: AppText(item['subject'] as String? ?? 'Feedback'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailRow('From', item['userName'] as String? ?? 'Guest'),
              _DetailRow('Email', item['userEmail'] as String? ?? '—'),
              _DetailRow('Type', _adminTitle(item['type'] as String? ?? '')),
              const SizedBox(height: 6),
              AppText(item['body'] as String? ?? ''),
              const Divider(height: 22),
              DropdownButtonFormField<String>(
                key: const ValueKey('feedback-status'),
                initialValue: _status,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'open', child: AppText('Open')),
                  DropdownMenuItem(value: 'triaged', child: AppText('Triaged')),
                  DropdownMenuItem(
                    value: 'resolved',
                    child: AppText('Resolved'),
                  ),
                  DropdownMenuItem(
                    value: 'dismissed',
                    child: AppText('Dismissed'),
                  ),
                ],
                onChanged: (value) => setState(() => _status = value ?? 'open'),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const ValueKey('feedback-note'),
                controller: _note,
                maxLength: 2000,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Review note',
                  border: OutlineInputBorder(),
                ),
              ),
              if (_error != null)
                AppText(_error!, style: const TextStyle(color: orange)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: const AppText('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('feedback-confirm'),
          onPressed: _busy ? null : _submit,
          child: const AppText('Save triage'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Disputes queue.
// ---------------------------------------------------------------------------

class AdminDisputesQueue extends StatefulWidget {
  const AdminDisputesQueue({super.key});

  @override
  State<AdminDisputesQueue> createState() => _AdminDisputesQueueState();
}

class _AdminDisputesQueueState extends State<AdminDisputesQueue> {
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
      final items = await ApiClient.instance.adminDisputes(status: _status);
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

  Future<void> _inspect(Map<String, dynamic> item) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _DisputeInspectDialog(
        disputeId: item['id'] as String,
        onResolved: _load,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const AppText(
        'Workspace disputes. Resolving settles held escrow.',
        style: TextStyle(fontSize: 13),
      ),
      const SizedBox(height: 10),
      _QueueFilters(
        options: const [
          ('All', null),
          ('Open', 'open'),
          ('Released', 'resolved_release'),
          ('Refunded', 'resolved_refund'),
          ('Partial', 'resolved_partial'),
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
        empty: 'No disputes in this filter.',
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
                          item['workspaceTitle'] as String? ?? 'Workspace',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _StatusChip(item['status'] as String? ?? 'open'),
                    ],
                  ),
                  const SizedBox(height: 5),
                  AppText(
                    '${item['reason'] ?? ''} · opened ${_adminDate(item['createdAt'])}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  AppText(
                    'Release ${egp((item['releaseMinor'] as num?)?.toInt() ?? 0)} · '
                    'Refund ${egp((item['refundMinor'] as num?)?.toInt() ?? 0)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: OutlinedButton.icon(
                      key: ValueKey('dispute-open-${item['id']}'),
                      onPressed: () => _inspect(item),
                      icon: const Icon(Icons.gavel_outlined, size: 18),
                      label: const AppText('Inspect'),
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

class _DisputeInspectDialog extends StatefulWidget {
  const _DisputeInspectDialog({
    required this.disputeId,
    required this.onResolved,
  });
  final String disputeId;
  final Future<void> Function() onResolved;

  @override
  State<_DisputeInspectDialog> createState() => _DisputeInspectDialogState();
}

class _DisputeInspectDialogState extends State<_DisputeInspectDialog> {
  Map<String, dynamic>? _dispute;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final dispute = await ApiClient.instance.adminDispute(widget.disputeId);
      if (!mounted) return;
      setState(() {
        _dispute = dispute;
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

  Future<void> _resolve() async {
    final dispute = _dispute;
    if (dispute == null) return;
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => _DisputeResolveDialog(dispute: dispute),
    );
    if (changed == true) {
      await widget.onResolved();
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dispute = _dispute;
    final workspace = dispute?['workspace'] as Map<String, dynamic>?;
    final evidence = (dispute?['evidence'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
    return AlertDialog(
      title: AppText(dispute?['workspaceTitle'] as String? ?? 'Dispute'),
      content: SizedBox(
        width: 640,
        child: _loading
            ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 30),
                child: Center(child: CircularProgressIndicator()),
              )
            : _error != null
            ? AppText(_error!)
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DetailRow(
                      'Status',
                      _adminTitle(dispute?['status'] as String? ?? ''),
                    ),
                    _DetailRow('Reason', dispute?['reason'] as String? ?? ''),
                    AppText(dispute?['description'] as String? ?? ''),
                    const Divider(height: 22),
                    if (workspace != null) ...[
                      _DetailRow(
                        'Client',
                        workspace['clientName'] as String? ?? '',
                      ),
                      _DetailRow(
                        'Freelancer',
                        workspace['freelancerName'] as String? ?? '',
                      ),
                      _DetailRow(
                        'Amount',
                        egp((workspace['amountMinor'] as num?)?.toInt() ?? 0),
                      ),
                      _DetailRow(
                        'Payment',
                        _adminTitle(
                          workspace['paymentStatus'] as String? ?? '',
                        ),
                      ),
                      _DetailRow(
                        'Work',
                        _adminTitle(workspace['workStatus'] as String? ?? ''),
                      ),
                    ],
                    const Divider(height: 22),
                    const AppText(
                      'Evidence',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if (evidence.isEmpty)
                      const AppText('No evidence attached.'),
                    for (final item in evidence)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              item['submittedByName'] as String? ??
                                  'Participant',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if ((item['note'] as String? ?? '').isNotEmpty)
                              AppText(item['note'] as String),
                            SelectableText(
                              item['downloadUrl'] as String? ??
                                  item['fileKey'] as String? ??
                                  '',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const AppText('Close'),
        ),
        if (dispute?['status'] == 'open')
          FilledButton(
            key: const ValueKey('dispute-resolve'),
            onPressed: _resolve,
            child: const AppText('Resolve dispute'),
          ),
      ],
    );
  }
}

class _DisputeResolveDialog extends StatefulWidget {
  const _DisputeResolveDialog({required this.dispute});
  final Map<String, dynamic> dispute;

  @override
  State<_DisputeResolveDialog> createState() => _DisputeResolveDialogState();
}

class _DisputeResolveDialogState extends State<_DisputeResolveDialog> {
  final _release = TextEditingController();
  final _refund = TextEditingController();
  final _note = TextEditingController();
  String _outcome = 'release';
  bool _busy = false;
  String? _error;

  int get _amountMinor {
    final workspace = widget.dispute['workspace'] as Map<String, dynamic>?;
    return (workspace?['amountMinor'] as num?)?.toInt() ?? 0;
  }

  @override
  void dispose() {
    _release.dispose();
    _refund.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    int? releaseMinor;
    int? refundMinor;
    if (_outcome == 'partial') {
      releaseMinor = parseEgpMinor(_release.text);
      refundMinor = parseEgpMinor(_refund.text);
      if (releaseMinor == null ||
          refundMinor == null ||
          releaseMinor <= 0 ||
          refundMinor <= 0 ||
          releaseMinor + refundMinor != _amountMinor) {
        setState(
          () => _error =
              'Both amounts must be positive and add up to ${egp(_amountMinor)}.',
        );
        return;
      }
    }
    final confirmed = await _confirmAdminAction(
      context,
      title: 'Resolve dispute: $_outcome?',
      message: _outcome == 'release'
          ? 'The freelancer receives ${egp(_amountMinor)}. The workspace is marked completed.'
          : _outcome == 'refund'
          ? 'The client is refunded ${egp(_amountMinor)}. The workspace is cancelled.'
          : 'Release ${egp(releaseMinor!)} and refund ${egp(refundMinor!)}. The workspace is marked completed.',
      confirmLabel: 'Record resolution',
      destructive: _outcome == 'refund',
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ApiClient.instance.adminResolveDispute(
        widget.dispute['id'] as String,
        outcome: _outcome,
        releaseMinor: releaseMinor,
        refundMinor: refundMinor,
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
  Widget build(BuildContext context) => AlertDialog(
    title: const AppText('Resolve dispute'),
    content: SizedBox(
      width: 560,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText('Workspace amount ${egp(_amountMinor)}'),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: const ValueKey('dispute-outcome'),
              initialValue: _outcome,
              decoration: const InputDecoration(
                labelText: 'Outcome',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'release',
                  child: AppText('Release to freelancer'),
                ),
                DropdownMenuItem(
                  value: 'refund',
                  child: AppText('Refund to client'),
                ),
                DropdownMenuItem(
                  value: 'partial',
                  child: AppText('Partial split'),
                ),
              ],
              onChanged: (value) =>
                  setState(() => _outcome = value ?? 'release'),
            ),
            if (_outcome == 'partial') ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('dispute-release'),
                      controller: _release,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Release (EGP)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      key: const ValueKey('dispute-refund'),
                      controller: _refund,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Refund (EGP)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('dispute-note'),
              controller: _note,
              maxLength: 2000,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Resolution note (audit record)',
                border: OutlineInputBorder(),
              ),
            ),
            if (_error != null)
              AppText(_error!, style: const TextStyle(color: orange)),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: const AppText('Cancel'),
      ),
      FilledButton(
        key: const ValueKey('dispute-confirm'),
        onPressed: _busy ? null : _submit,
        child: const AppText('Resolve'),
      ),
    ],
  );
}

// ---------------------------------------------------------------------------
// Payouts queue.
// ---------------------------------------------------------------------------

class AdminPayoutsQueue extends StatefulWidget {
  const AdminPayoutsQueue({super.key});

  @override
  State<AdminPayoutsQueue> createState() => _AdminPayoutsQueueState();
}

class _AdminPayoutsQueueState extends State<AdminPayoutsQueue> {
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
      final items = await ApiClient.instance.adminPayouts(status: _status);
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

  Future<void> _process(Map<String, dynamic> item) async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => _PayoutProcessDialog(item: item),
    );
    if (changed == true) await _load();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const AppText(
        'Withdrawal requests. Paying writes a ledger entry.',
        style: TextStyle(fontSize: 13),
      ),
      const SizedBox(height: 10),
      _QueueFilters(
        options: const [
          ('All', null),
          ('Pending', 'pending'),
          ('Approved', 'approved'),
          ('Rejected', 'rejected'),
          ('Paid', 'paid'),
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
        empty: 'No payout requests in this filter.',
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
                          item['userName'] as String? ?? 'Freelancer',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _StatusChip(item['status'] as String? ?? 'pending'),
                    ],
                  ),
                  const SizedBox(height: 5),
                  AppText(
                    '${egp((item['amountMinor'] as num?)?.toInt() ?? 0)} · '
                    'method ${item['methodId'] ?? ''} · '
                    '${_adminDate(item['createdAt'])}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  if ((item['note'] as String? ?? '').isNotEmpty)
                    AppText(item['note'] as String),
                  const SizedBox(height: 8),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: OutlinedButton.icon(
                      key: ValueKey('payout-open-${item['id']}'),
                      onPressed: () => _process(item),
                      icon: const Icon(Icons.payments_outlined, size: 18),
                      label: const AppText('Process'),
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

class _PayoutProcessDialog extends StatefulWidget {
  const _PayoutProcessDialog({required this.item});
  final Map<String, dynamic> item;

  @override
  State<_PayoutProcessDialog> createState() => _PayoutProcessDialogState();
}

class _PayoutProcessDialogState extends State<_PayoutProcessDialog> {
  final _note = TextEditingController();
  late String? _status = _allowedStatuses.isEmpty
      ? null
      : _allowedStatuses.first;
  bool _busy = false;
  String? _error;

  List<String> get _allowedStatuses => switch (widget.item['status']) {
    'pending' => const ['approved', 'rejected'],
    'approved' => const ['paid', 'rejected'],
    _ => const <String>[],
  };

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final status = _status;
    if (status == null) return;
    final confirmed = await _confirmAdminAction(
      context,
      title: status == 'paid'
          ? 'Mark payout as paid?'
          : status == 'approved'
          ? 'Approve this payout?'
          : 'Reject this payout?',
      message: status == 'paid'
          ? 'This records the payment in the ledger and notifies the freelancer. It cannot be undone.'
          : 'The request moves to $status and the freelancer is notified.',
      confirmLabel: _adminTitle(status),
      destructive: status == 'rejected',
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ApiClient.instance.adminProcessPayout(
        widget.item['id'] as String,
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
  Widget build(BuildContext context) => AlertDialog(
    title: const AppText('Process payout'),
    content: SizedBox(
      width: 520,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DetailRow(
              'Request',
              '${egp((widget.item['amountMinor'] as num?)?.toInt() ?? 0)} · '
                  '${widget.item['status']}',
            ),
            _DetailRow('User', widget.item['userName'] as String? ?? ''),
            const Divider(height: 20),
            if (_allowedStatuses.isEmpty)
              const AppText('This request has already been finalized.')
            else
              DropdownButtonFormField<String>(
                key: const ValueKey('payout-status'),
                initialValue: _status,
                decoration: const InputDecoration(
                  labelText: 'New status',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final status in _allowedStatuses)
                    DropdownMenuItem(
                      value: status,
                      child: AppText(_adminTitle(status)),
                    ),
                ],
                onChanged: (value) => setState(() => _status = value),
              ),
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('payout-note'),
              controller: _note,
              maxLength: 500,
              decoration: const InputDecoration(
                labelText: 'Processing note',
                border: OutlineInputBorder(),
              ),
            ),
            if (_error != null)
              AppText(_error!, style: const TextStyle(color: orange)),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: const AppText('Cancel'),
      ),
      FilledButton(
        key: const ValueKey('payout-confirm'),
        onPressed: _busy || _status == null ? null : _submit,
        child: const AppText('Apply'),
      ),
    ],
  );
}

// ---------------------------------------------------------------------------
// Chat safety alerts.
// ---------------------------------------------------------------------------

class AdminSafetyAlertsQueue extends StatefulWidget {
  const AdminSafetyAlertsQueue({super.key});

  @override
  State<AdminSafetyAlertsQueue> createState() => _AdminSafetyAlertsQueueState();
}

class _AdminSafetyAlertsQueueState extends State<AdminSafetyAlertsQueue> {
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
      final items = await ApiClient.instance.adminSafetyAlerts(status: _status);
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

  Future<void> _inspect(Map<String, dynamic> item) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _AlertMessagesDialog(alert: item),
    );
  }

  Future<void> _resolve(Map<String, dynamic> item) async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => _AlertResolveDialog(alert: item),
    );
    if (changed == true) await _load();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const AppText(
        'Flagged conversations. Message inspection is written to the audit log.',
        style: TextStyle(fontSize: 13),
      ),
      const SizedBox(height: 10),
      _QueueFilters(
        options: const [
          ('All', null),
          ('Open', 'open'),
          ('Reviewed', 'reviewed'),
          ('Dismissed', 'dismissed'),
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
        empty: 'No safety alerts in this filter.',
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
                          _adminTitle(item['reason'] as String? ?? ''),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _StatusChip(item['status'] as String? ?? 'open'),
                    ],
                  ),
                  const SizedBox(height: 5),
                  AppText(
                    'Sender ${(item['sender'] as Map?)?['name'] ?? 'unknown'} · '
                    'reporter ${(item['reporter'] as Map?)?['name'] ?? 'none'} · '
                    '${_adminDate(item['createdAt'])}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  if ((item['participants'] as List<dynamic>? ?? const [])
                      .isNotEmpty)
                    AppText(
                      'Participants: '
                      '${(item['participants'] as List<dynamic>).map((person) => (person as Map)['name']).join(', ')}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  const SizedBox(height: 4),
                  AppText(
                    '“${item['excerpt'] ?? ''}”',
                    style: const TextStyle(fontStyle: FontStyle.italic),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    alignment: WrapAlignment.end,
                    children: [
                      OutlinedButton.icon(
                        key: ValueKey('alert-inspect-${item['id']}'),
                        onPressed: () => _inspect(item),
                        icon: const Icon(Icons.forum_outlined, size: 18),
                        label: const AppText('Inspect messages'),
                      ),
                      FilledButton.icon(
                        key: ValueKey('alert-resolve-${item['id']}'),
                        onPressed: () => _resolve(item),
                        icon: const Icon(Icons.check, size: 18),
                        label: const AppText('Resolve'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    ],
  );
}

class _AlertMessagesDialog extends StatefulWidget {
  const _AlertMessagesDialog({required this.alert});
  final Map<String, dynamic> alert;

  @override
  State<_AlertMessagesDialog> createState() => _AlertMessagesDialogState();
}

class _AlertMessagesDialogState extends State<_AlertMessagesDialog> {
  List<Map<String, dynamic>> _items = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await ApiClient.instance.adminSafetyAlertMessages(
        widget.alert['id'] as String,
      );
      if (!mounted) return;
      setState(() {
        _items = items;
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

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const AppText('Conversation messages'),
    content: SizedBox(
      width: 680,
      child: _loading
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: Center(child: CircularProgressIndicator()),
            )
          : _error != null
          ? AppText(_error!)
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppText(
                    'Access to these messages is recorded in the moderation '
                    'audit log with your admin id.',
                    style: TextStyle(fontSize: 12, color: orange),
                  ),
                  const SizedBox(height: 10),
                  if (_items.isEmpty) const AppText('No messages found.'),
                  for (final message in _items)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.surface.withValues(alpha: .5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: AppText(
                                  'Sender ${message['senderId'] ?? ''}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              AppText(
                                _adminDate(message['createdAt']),
                                style: const TextStyle(fontSize: 11),
                              ),
                            ],
                          ),
                          if (message['id'] == widget.alert['messageId'])
                            const AppText(
                              'Flagged message',
                              style: TextStyle(fontSize: 11, color: orange),
                            ),
                          const SizedBox(height: 4),
                          AppText(
                            message['body'] as String? ??
                                '(${message['kind'] ?? 'message'})',
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const AppText('Close'),
      ),
    ],
  );
}

class _AlertResolveDialog extends StatefulWidget {
  const _AlertResolveDialog({required this.alert});
  final Map<String, dynamic> alert;

  @override
  State<_AlertResolveDialog> createState() => _AlertResolveDialogState();
}

class _AlertResolveDialogState extends State<_AlertResolveDialog> {
  String _status = 'reviewed';
  bool _busy = false;
  String? _error;

  Future<void> _submit() async {
    final confirmed = await _confirmAdminAction(
      context,
      title: 'Mark alert ${_adminTitle(_status).toLowerCase()}?',
      message:
          'Your admin id is stored on the alert. Use reviewed when you acted '
          'on it and dismissed when it was a false positive.',
      confirmLabel: 'Save',
      destructive: _status == 'dismissed',
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ApiClient.instance.adminResolveSafetyAlert(
        widget.alert['id'] as String,
        _status,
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
  Widget build(BuildContext context) => AlertDialog(
    title: const AppText('Resolve safety alert'),
    content: SizedBox(
      width: 480,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(widget.alert['excerpt'] as String? ?? ''),
          const SizedBox(height: 12),
          Row(
            children: [
              ChoiceChip(
                key: const ValueKey('alert-status-reviewed'),
                label: const AppText('Reviewed'),
                selected: _status == 'reviewed',
                onSelected: (_) => setState(() => _status = 'reviewed'),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                key: const ValueKey('alert-status-dismissed'),
                label: const AppText('Dismissed'),
                selected: _status == 'dismissed',
                onSelected: (_) => setState(() => _status = 'dismissed'),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            AppText(_error!, style: const TextStyle(color: orange)),
          ],
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: const AppText('Cancel'),
      ),
      FilledButton(
        key: const ValueKey('alert-confirm'),
        onPressed: _busy ? null : _submit,
        child: const AppText('Save'),
      ),
    ],
  );
}

// ---------------------------------------------------------------------------
// Consultations queue.
// ---------------------------------------------------------------------------

class AdminConsultationsQueue extends StatefulWidget {
  const AdminConsultationsQueue({super.key});

  @override
  State<AdminConsultationsQueue> createState() =>
      _AdminConsultationsQueueState();
}

class _AdminConsultationsQueueState extends State<AdminConsultationsQueue> {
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
      final data = await ApiClient.instance.adminConsultations(status: _status);
      final items = (data['data'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>();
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

  Future<void> _answer(Map<String, dynamic> item) async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => _ConsultationAnswerDialog(item: item),
    );
    if (changed == true) await _load();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const AppText(
        'Questions sent to the Workfolio team.',
        style: TextStyle(fontSize: 13),
      ),
      const SizedBox(height: 10),
      _QueueFilters(
        options: const [
          ('All', null),
          ('Pending', 'pending'),
          ('Answered', 'answered'),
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
        empty: 'No consultations in this filter.',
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
                          item['subject'] as String? ?? 'Consultation',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _StatusChip(item['status'] as String? ?? 'pending'),
                    ],
                  ),
                  const SizedBox(height: 5),
                  AppText(
                    '${_adminTitle(item['category'] as String? ?? '')} · '
                    '${_adminDate(item['createdAt'])}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  AppText(
                    item['question'] as String? ?? '',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if ((item['response'] as String? ?? '').isNotEmpty)
                    AppText(
                      'Answer: ${item['response']}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: OutlinedButton.icon(
                      key: ValueKey('consultation-open-${item['id']}'),
                      onPressed: () => _answer(item),
                      icon: const Icon(Icons.reply_outlined, size: 18),
                      label: AppText(
                        item['status'] == 'answered' ? 'View' : 'Answer',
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

class _ConsultationAnswerDialog extends StatefulWidget {
  const _ConsultationAnswerDialog({required this.item});
  final Map<String, dynamic> item;

  @override
  State<_ConsultationAnswerDialog> createState() =>
      _ConsultationAnswerDialogState();
}

class _ConsultationAnswerDialogState extends State<_ConsultationAnswerDialog> {
  final _response = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _response.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _response.text.trim();
    if (text.isEmpty) return;
    final confirmed = await _confirmAdminAction(
      context,
      title: 'Send this answer?',
      message:
          'The user is notified and the consultation becomes answered. '
          'Answers cannot be edited from this screen.',
      confirmLabel: 'Send answer',
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ApiClient.instance.answerConsultation(
        widget.item['id'] as String,
        text,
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
  Widget build(BuildContext context) => AlertDialog(
    title: AppText(widget.item['subject'] as String? ?? 'Consultation'),
    content: SizedBox(
      width: 560,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(widget.item['question'] as String? ?? ''),
            const Divider(height: 22),
            if ((widget.item['response'] as String? ?? '').isNotEmpty)
              AppText('Existing answer: ${widget.item['response']}')
            else
              TextField(
                key: const ValueKey('consultation-response'),
                controller: _response,
                minLines: 4,
                maxLines: 8,
                maxLength: 4000,
                decoration: const InputDecoration(
                  labelText: 'Response',
                  border: OutlineInputBorder(),
                ),
              ),
            if (_error != null)
              AppText(_error!, style: const TextStyle(color: orange)),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: const AppText('Close'),
      ),
      if ((widget.item['response'] as String? ?? '').isEmpty)
        FilledButton(
          key: const ValueKey('consultation-answer-confirm'),
          onPressed: _busy ? null : _submit,
          child: const AppText('Send answer'),
        ),
    ],
  );
}

// ---------------------------------------------------------------------------
// User moderation.
// ---------------------------------------------------------------------------

class AdminUserModeration extends StatefulWidget {
  const AdminUserModeration({super.key});

  @override
  State<AdminUserModeration> createState() => _AdminUserModerationState();
}

class _AdminUserModerationState extends State<AdminUserModeration> {
  final _userId = TextEditingController();
  final _reason = TextEditingController();
  String _action = 'ban';
  String _duration = 'permanent';
  bool _busy = false;
  String? _error;
  Map<String, dynamic>? _result;

  static const _durations = <(String, int?)>[
    ('permanent', null),
    ('7 days', 7),
    ('30 days', 30),
    ('90 days', 90),
  ];

  @override
  void dispose() {
    _userId.dispose();
    _reason.dispose();
    super.dispose();
  }

  int? get _expiresInDays => switch (_duration) {
    '7 days' => 7,
    '30 days' => 30,
    '90 days' => 90,
    _ => null,
  };

  Future<void> _submit() async {
    final id = _userId.text.trim();
    if (id.isEmpty) {
      setState(() => _error = 'Enter the user id.');
      return;
    }
    final ban = _action == 'ban';
    final days = ban ? _expiresInDays : null;
    final confirmed = await _confirmAdminAction(
      context,
      title: ban
          ? days == null
                ? 'Ban this user?'
                : 'Suspend this user for $days days?'
          : 'Unban this user?',
      message: ban
          ? 'The user is signed out of app access until '
                '${days == null ? 'an admin unbans them' : 'the suspension expires'}. '
                'The reason is stored on the account.'
          : 'The ban is lifted and the user can sign in again.',
      confirmLabel: ban ? (days == null ? 'Ban' : 'Suspend') : 'Unban',
      destructive: ban,
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
      _result = null;
    });
    try {
      final result = await ApiClient.instance.adminModerateUser(
        id,
        action: _action,
        reason: _reason.text.trim(),
        expiresInDays: days,
      );
      if (!mounted) return;
      setState(() {
        _result = result;
        _busy = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _adminError(error);
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => CardBox(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppText(
          'Ban, suspend or unban a user',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        const AppText(
          'The server moderates by user id: open a profile, a report or a '
          'safety alert to find it. Suspending is a ban with an expiry.',
          style: TextStyle(fontSize: 12),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('moderation-user-id'),
          controller: _userId,
          decoration: const InputDecoration(
            labelText: 'User id',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                key: const ValueKey('moderation-action'),
                initialValue: _action,
                decoration: const InputDecoration(
                  labelText: 'Action',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'ban',
                    child: AppText('Ban / suspend'),
                  ),
                  DropdownMenuItem(value: 'unban', child: AppText('Unban')),
                ],
                onChanged: (value) => setState(() => _action = value ?? 'ban'),
              ),
            ),
            if (_action == 'ban') ...[
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: const ValueKey('moderation-duration'),
                  initialValue: _duration,
                  decoration: const InputDecoration(
                    labelText: 'Duration',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final option in _durations)
                      DropdownMenuItem(
                        value: option.$1,
                        child: AppText(option.$1),
                      ),
                  ],
                  onChanged: (value) =>
                      setState(() => _duration = value ?? 'permanent'),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          key: const ValueKey('moderation-reason'),
          controller: _reason,
          maxLength: 500,
          decoration: const InputDecoration(
            labelText: 'Reason (stored on the account)',
            border: OutlineInputBorder(),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          AppText(_error!, style: const TextStyle(color: orange)),
        ],
        if (_result != null) ...[
          const SizedBox(height: 8),
          AppText(
            _result!['banned'] == true
                ? 'User banned: ${_result!['banReason'] ?? ''}'
                : 'User is not banned.',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          if (_result!['banExpires'] != null)
            AppText('Expires ${_adminDate(_result!['banExpires'])}'),
        ],
        const SizedBox(height: 10),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton.icon(
            key: const ValueKey('moderation-submit'),
            onPressed: _busy ? null : _submit,
            icon: const Icon(Icons.manage_accounts_outlined, size: 18),
            label: const AppText('Apply moderation'),
          ),
        ),
      ],
    ),
  );
}
