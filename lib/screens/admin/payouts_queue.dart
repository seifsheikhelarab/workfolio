part of '../admin_screen.dart';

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
        _error = _adminError(context, error);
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
      AppText(
        context.l10n.adminwithdrawalRequestsPayingWritesA,
        style: const TextStyle(fontSize: 13),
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
        empty: context.l10n.adminNoPayoutRequestsFilter,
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
                    context.l10n.adminPayoutMeta(
                      egp((item['amountMinor'] as num?)?.toInt() ?? 0),
                      '${item['methodId'] ?? ''}',
                      _adminDate(context, item['createdAt']),
                    ),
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
                      label: AppText(context.l10n.adminprocess),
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
          ? context.l10n.adminMarkPayoutPaidConfirm
          : status == 'approved'
          ? context.l10n.adminApprovePayoutConfirm
          : context.l10n.adminRejectPayoutConfirm,
      message: status == 'paid'
          ? context.l10n.adminPayoutIrreversible
          : context.l10n.adminPayoutMovesTo(
              localizedEnumLabel(context, status),
            ),
      confirmLabel: _adminTitle(context, status),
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
          _error = _adminError(context, error);
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: AppText(context.l10n.adminprocessPayout),
    content: SizedBox(
      width: 520,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DetailRow(
              'Request',
              context.l10n.metaPair(
                egp((widget.item['amountMinor'] as num?)?.toInt() ?? 0),
                localizedEnumLabel(context, widget.item['status']),
              ),
            ),
            _DetailRow('User', widget.item['userName'] as String? ?? ''),
            const Divider(height: 20),
            if (_allowedStatuses.isEmpty)
              AppText(context.l10n.adminthisRequestHasAlreadyBeen)
            else
              DropdownButtonFormField<String>(
                key: const ValueKey('payout-status'),
                initialValue: _status,
                decoration: InputDecoration(
                  labelText: context.l10n.adminNewStatus,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  for (final status in _allowedStatuses)
                    DropdownMenuItem(
                      value: status,
                      child: AppText(_adminTitle(context, status)),
                    ),
                ],
                onChanged: (value) => setState(() => _status = value),
              ),
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('payout-note'),
              controller: _note,
              maxLength: 500,
              decoration: InputDecoration(
                labelText: context.l10n.adminProcessingNote,
                border: const OutlineInputBorder(),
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
        child: AppText(context.l10n.commonCancel),
      ),
      FilledButton(
        key: const ValueKey('payout-confirm'),
        onPressed: _busy || _status == null ? null : _submit,
        child: AppText(context.l10n.adminapply),
      ),
    ],
  );
}
