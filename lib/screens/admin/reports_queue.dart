part of '../admin_screen.dart';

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
        _error = _adminError(context, error);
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
      AppText(
        context.l10n.adminuserReportsWithOptionalTakedown,
        style: const TextStyle(fontSize: 13),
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
        empty: context.l10n.adminNoReportsFilter,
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
                      label: AppText(context.l10n.adminresolve),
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
          ? context.l10n.adminBanReportedAuthorConfirm
          : _action == 'takedown'
          ? context.l10n.adminTakeDownContentConfirm
          : context.l10n.adminResolveReportConfirm,
      message: [
        'The report will be marked $_status.',
        if (_action == 'takedown') context.l10n.adminReportedContentRemoved,
        if (ban)
          'The reported author is banned${expiresInDays == null ? ' permanently' : ' for $expiresInDays day(s)'}. The reason is stored on the account.',
        context.l10n.adminDecisionRecorded,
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
          _error = _adminError(context, error);
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return AlertDialog(
      title: AppText(context.l10n.adminresolveReport),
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
                decoration: InputDecoration(
                  labelText: context.l10n.adminResolutionStatus,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'reviewed',
                    child: AppText(context.l10n.adminreviewed),
                  ),
                  DropdownMenuItem(
                    value: 'dismissed',
                    child: AppText(context.l10n.admindismissed),
                  ),
                ],
                onChanged: (value) =>
                    setState(() => _status = value ?? 'reviewed'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                key: const ValueKey('report-action'),
                initialValue: _action,
                decoration: InputDecoration(
                  labelText: context.l10n.adminModerationAction,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'none',
                    child: AppText(context.l10n.adminnoAction),
                  ),
                  DropdownMenuItem(
                    value: 'takedown',
                    child: AppText(context.l10n.admintakeDownContent),
                  ),
                  DropdownMenuItem(
                    value: 'ban_user',
                    child: AppText(context.l10n.adminbanAuthor),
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
                  decoration: InputDecoration(
                    labelText: context.l10n.adminReasonNoteAudit,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
              if (_action == 'ban_user') ...[
                const SizedBox(height: 10),
                TextField(
                  key: const ValueKey('report-expires'),
                  controller: _expires,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: context.l10n.adminBanDurationDays,
                    border: const OutlineInputBorder(),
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
          child: AppText(context.l10n.commonCancel),
        ),
        FilledButton(
          key: const ValueKey('report-confirm'),
          onPressed: _busy ? null : _submit,
          child: AppText(context.l10n.adminapply),
        ),
      ],
    );
  }
}
