part of '../admin_screen.dart';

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
        _error = _adminError(context, error);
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
      AppText(
        context.l10n.adminworkspaceDisputesResolvingSettlesHeld,
        style: const TextStyle(fontSize: 13),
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
        empty: context.l10n.adminNoDisputesFilter,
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
                    context.l10n.adminDisputeMeta(
                      '${item['reason'] ?? ''}',
                      _adminDate(context, item['createdAt']),
                    ),
                    style: const TextStyle(fontSize: 12),
                  ),
                  AppText(
                    context.l10n.adminDisputeAmounts(
                      egp((item['releaseMinor'] as num?)?.toInt() ?? 0),
                      egp((item['refundMinor'] as num?)?.toInt() ?? 0),
                    ),
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: OutlinedButton.icon(
                      key: ValueKey('dispute-open-${item['id']}'),
                      onPressed: () => _inspect(item),
                      icon: const Icon(Icons.gavel_outlined, size: 18),
                      label: AppText(context.l10n.admininspect),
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
        _error = _adminError(context, error);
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
                      _adminTitle(context, dispute?['status'] as String? ?? ''),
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
                          context,
                          workspace['paymentStatus'] as String? ?? '',
                        ),
                      ),
                      _DetailRow(
                        'Work',
                        _adminTitle(
                          context,
                          workspace['workStatus'] as String? ?? '',
                        ),
                      ),
                    ],
                    const Divider(height: 22),
                    AppText(
                      context.l10n.workspaceevidence,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if (evidence.isEmpty)
                      AppText(context.l10n.adminnoEvidenceAttached),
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
          child: AppText(context.l10n.profileclose),
        ),
        if (dispute?['status'] == 'open')
          FilledButton(
            key: const ValueKey('dispute-resolve'),
            onPressed: _resolve,
            child: AppText(context.l10n.adminresolveDispute),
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
          () => _error = context.l10n.adminDisputeAmountsMustMatch(
            egp(_amountMinor),
          ),
        );
        return;
      }
    }
    final confirmed = await _confirmAdminAction(
      context,
      title: context.l10n.adminResolveDisputeConfirm(
        _outcome == 'release'
            ? context.l10n.adminreleaseToFreelancer
            : _outcome == 'refund'
            ? context.l10n.adminrefundToClient
            : context.l10n.adminpartialSplit,
      ),
      message: _outcome == 'release'
          ? context.l10n.adminDisputeReleaseMessage(egp(_amountMinor))
          : _outcome == 'refund'
          ? context.l10n.adminDisputeRefundMessage(egp(_amountMinor))
          : context.l10n.adminDisputePartialMessage(
              egp(releaseMinor!),
              egp(refundMinor!),
            ),
      confirmLabel: context.l10n.adminRecordResolution,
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
          _error = _adminError(context, error);
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: AppText(context.l10n.adminresolveDispute),
    content: SizedBox(
      width: 560,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(context.l10n.adminWorkspaceAmount(egp(_amountMinor))),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: const ValueKey('dispute-outcome'),
              initialValue: _outcome,
              decoration: InputDecoration(
                labelText: context.l10n.adminOutcome,
                border: const OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(
                  value: 'release',
                  child: AppText(context.l10n.adminreleaseToFreelancer),
                ),
                DropdownMenuItem(
                  value: 'refund',
                  child: AppText(context.l10n.adminrefundToClient),
                ),
                DropdownMenuItem(
                  value: 'partial',
                  child: AppText(context.l10n.adminpartialSplit),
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
                      decoration: InputDecoration(
                        labelText: context.l10n.adminReleaseEgp,
                        border: const OutlineInputBorder(),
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
                      decoration: InputDecoration(
                        labelText: context.l10n.adminRefundEgp,
                        border: const OutlineInputBorder(),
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
              decoration: InputDecoration(
                labelText: context.l10n.adminResolutionNoteAudit,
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
        key: const ValueKey('dispute-confirm'),
        onPressed: _busy ? null : _submit,
        child: AppText(context.l10n.adminresolve),
      ),
    ],
  );
}
