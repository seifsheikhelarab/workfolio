part of '../admin_screen.dart';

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
        _error = _adminError(context, error);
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
      AppText(
        context.l10n.adminflaggedConversationsMessageInspectionIs,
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
        empty: context.l10n.adminNoSafetyAlertsFilter,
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
                          _adminTitle(context, item['reason'] as String? ?? ''),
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
                    context.l10n.adminSafetyMeta(
                      '${(item['sender'] as Map?)?['name'] ?? context.l10n.enumUnknown}',
                      '${(item['reporter'] as Map?)?['name'] ?? context.l10n.commonNone}',
                      _adminDate(context, item['createdAt']),
                    ),
                    style: const TextStyle(fontSize: 12),
                  ),
                  if ((item['participants'] as List<dynamic>? ?? const [])
                      .isNotEmpty)
                    AppText(
                      context.l10n.adminParticipantsNames(
                        (item['participants'] as List<dynamic>)
                            .map((person) => (person as Map)['name'])
                            .join(', '),
                      ),
                      style: const TextStyle(fontSize: 12),
                    ),
                  const SizedBox(height: 4),
                  AppText(
                    context.l10n.adminQuotedExcerpt('${item['excerpt'] ?? ''}'),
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
                        label: AppText(context.l10n.admininspectMessages),
                      ),
                      FilledButton.icon(
                        key: ValueKey('alert-resolve-${item['id']}'),
                        onPressed: () => _resolve(item),
                        icon: const Icon(Icons.check, size: 18),
                        label: AppText(context.l10n.adminresolve),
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
        _error = _adminError(context, error);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: AppText(context.l10n.adminconversationMessages),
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
                  AppText(
                    context.l10n.adminMessagesAccessNotice,
                    style: const TextStyle(fontSize: 12, color: orange),
                  ),
                  const SizedBox(height: 10),
                  if (_items.isEmpty)
                    AppText(context.l10n.adminnoMessagesFound),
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
                                  context.l10n.adminSenderId(
                                    '${message['senderId'] ?? ''}',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              AppText(
                                _adminDate(context, message['createdAt']),
                                style: const TextStyle(fontSize: 11),
                              ),
                            ],
                          ),
                          if (message['id'] == widget.alert['messageId'])
                            AppText(
                              context.l10n.adminflaggedMessage,
                              style: const TextStyle(
                                fontSize: 11,
                                color: orange,
                              ),
                            ),
                          const SizedBox(height: 4),
                          AppText(
                            message['body'] as String? ??
                                context.l10n.adminMessageKind(
                                  localizedEnumLabel(
                                    context,
                                    message['kind'] ?? 'message',
                                  ),
                                ),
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
        child: AppText(context.l10n.profileclose),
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
      title: context.l10n.adminMarkAlertConfirm(_adminTitle(context, _status)),
      message: context.l10n.adminReviewedDismissedNote,
      confirmLabel: context.l10n.save,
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
          _error = _adminError(context, error);
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: AppText(context.l10n.adminresolveSafetyAlert),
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
                label: AppText(context.l10n.adminreviewed),
                selected: _status == 'reviewed',
                onSelected: (_) => setState(() => _status = 'reviewed'),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                key: const ValueKey('alert-status-dismissed'),
                label: AppText(context.l10n.admindismissed),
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
        child: AppText(context.l10n.commonCancel),
      ),
      FilledButton(
        key: const ValueKey('alert-confirm'),
        onPressed: _busy ? null : _submit,
        child: AppText(context.l10n.save),
      ),
    ],
  );
}
