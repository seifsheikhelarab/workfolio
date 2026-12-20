import 'package:flutter/material.dart';

import '../data/account_store.dart';
import '../data/api_client.dart';
import '../data/payment_data.dart';
import '../widgets/common.dart';
import 'dispute_detail_screen.dart';
import 'payments_screen.dart';
import 'team_contracts_screen.dart';
import 'workspace_detail_screen.dart';

class ProjectWorkspacePage extends StatefulWidget {
  const ProjectWorkspacePage({super.key});

  @override
  State<ProjectWorkspacePage> createState() => _ProjectWorkspacePageState();
}

class _ProjectWorkspacePageState extends State<ProjectWorkspacePage> {
  static const _sections = [
    'Active projects',
    'Official offers',
    'Applications',
    'Payments',
    'Disputes',
  ];

  String section = 'Active projects';
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _workspaces = const [];
  List<Map<String, dynamic>> _offers = const [];
  List<Map<String, dynamic>> _applications = const [];
  List<Map<String, dynamic>> _disputes = const [];
  final Map<String, Map<String, dynamic>> _workspacePayments = {};
  final Map<String, String> _workspacePaymentErrors = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) setState(() => _loading = true);
    try {
      final results = await Future.wait<Object>([
        ApiClient.instance.workspaces(),
        ApiClient.instance.offers(),
        ApiClient.instance.myProjectApplications(),
        ApiClient.instance.disputes(),
      ]);
      final workspaces = results[0] as List<Map<String, dynamic>>;
      final payments = <String, Map<String, dynamic>>{};
      final paymentErrors = <String, String>{};
      for (final workspace in workspaces) {
        final id = workspace['id'] as String;
        try {
          payments[id] = await ApiClient.instance.workspacePayments(id);
        } on ApiException catch (error) {
          paymentErrors[id] = error.message;
        } catch (_) {
          paymentErrors[id] = 'Could not load receipts.';
        }
      }
      if (!mounted) return;
      setState(() {
        _workspaces = workspaces;
        _offers =
            ((results[1] as Map<String, dynamic>)['items'] as List<dynamic>? ??
                    const [])
                .cast<Map<String, dynamic>>();
        _applications = results[2] as List<Map<String, dynamic>>;
        _disputes = results[3] as List<Map<String, dynamic>>;
        _workspacePayments
          ..clear()
          ..addAll(payments);
        _workspacePaymentErrors
          ..clear()
          ..addAll(paymentErrors);
        _loading = false;
        _error = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load your workspace. Check your connection.';
      });
    }
  }

  Future<void> _runAction(
    Future<Map<String, dynamic>> Function() action,
    String success,
  ) async {
    try {
      await action();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: AppText(success)));
      await _load();
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText(error.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: AppText('Could not reach the server.')),
      );
    }
  }

  Future<void> _openWorkspace(Map<String, dynamic> workspace) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            WorkspaceDetailPage(workspaceId: workspace['id'] as String),
      ),
    );
    if (mounted) await _load();
  }

  Future<void> _openDispute(Map<String, dynamic> dispute) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => DisputeDetailPage(disputeId: dispute['id'] as String),
      ),
    );
    if (mounted) await _load();
  }

  bool _canFund(Map<String, dynamic> workspace) =>
      workspace['viewerRole'] == 'client' &&
      workspace['paymentStatus'] == 'unfunded' &&
      workspace['workStatus'] != 'completed' &&
      workspace['workStatus'] != 'cancelled';

  Future<void> _fundEscrow(Map<String, dynamic> workspace) async {
    await openPaymentCheckout(
      context,
      projectQuote(
        workspaceId: workspace['id'] as String,
        title: workspace['title'] as String? ?? 'Project escrow',
        recipient: workspace['freelancerName'] as String? ?? 'Freelancer',
        amountMinor: (workspace['amountMinor'] as num?)?.toInt(),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText(
            'Project workspace',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const AppText(
            'Official offers, live projects, deliverables, extensions and disputes.',
          ),
          if (AccountStore.instance.accountRole == AccountRole.freelancer) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const ValueKey('my-team-contracts'),
              onPressed: () => Navigator.push<void>(
                context,
                MaterialPageRoute(builder: (_) => const TeamContractsPage()),
              ),
              icon: const Icon(Icons.description_outlined),
              label: const AppText('My team contracts'),
            ),
          ],
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final label in _sections)
                ChoiceChip(
                  label: AppText(label),
                  selected: section == label,
                  onSelected: (_) => setState(() => section = label),
                ),
            ],
          ),
          const SizedBox(height: 18),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            CardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(_error!),
                  const SizedBox(height: 8),
                  TextButton(onPressed: _load, child: const AppText('Retry')),
                ],
              ),
            )
          else
            ..._sectionBody(),
        ],
      ),
    );
  }

  List<Widget> _sectionBody() {
    switch (section) {
      case 'Active projects':
        return _workspaces.isEmpty
            ? [
                const _EmptyCard(
                  icon: Icons.work_outline,
                  title: 'No active projects yet',
                  detail:
                      'A project opens here when an official offer is accepted.',
                ),
              ]
            : [for (final workspace in _workspaces) _workspaceCard(workspace)];
      case 'Official offers':
        return _offers.isEmpty
            ? [
                const _EmptyCard(
                  icon: Icons.description_outlined,
                  title: 'No official offers yet',
                  detail:
                      'Create one from a talent profile, a message, or the hiring page.',
                ),
              ]
            : [for (final offer in _offers) _offerCard(offer)];
      case 'Applications':
        return _applications.isEmpty
            ? [
                const _EmptyCard(
                  icon: Icons.send_outlined,
                  title: 'No project proposals yet',
                  detail:
                      'Proposals you send to project listings appear here with their status.',
                ),
              ]
            : [
                for (final application in _applications)
                  CardBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          application['projectTitle'] as String? ??
                              'Project proposal',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Chip(
                          label: AppText(_statusLabel(application['status'])),
                        ),
                        if ((application['proposal'] as String? ?? '')
                            .isNotEmpty)
                          AppText(application['proposal'] as String),
                      ],
                    ),
                  ),
              ];
      case 'Payments':
        if (_workspaces.isEmpty) {
          return [
            const _EmptyCard(
              icon: Icons.payments_outlined,
              title: 'No project payments yet',
              detail:
                  'Escrow funding and receipts appear once you have an active project.',
            ),
          ];
        }
        return [for (final workspace in _workspaces) _paymentsCard(workspace)];
      case 'Disputes':
        return _disputes.isEmpty
            ? [
                const _EmptyCard(
                  icon: Icons.gavel_outlined,
                  title: 'No disputes',
                  detail:
                      'Open a dispute from an active project when a delivery or payment is contested.',
                ),
              ]
            : [
                for (final dispute in _disputes)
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
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Chip(
                              label: AppText(_statusLabel(dispute['status'])),
                            ),
                          ],
                        ),
                        AppText(dispute['reason'] as String? ?? ''),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () => _openDispute(dispute),
                          icon: const Icon(Icons.open_in_new),
                          label: const AppText('Open dispute'),
                        ),
                      ],
                    ),
                  ),
              ];
      default:
        return const [];
    }
  }

  Widget _workspaceCard(Map<String, dynamic> workspace) {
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
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Chip(label: AppText(_statusLabel(workspace['workStatus']))),
            ],
          ),
          AppText(
            '${workspace['clientName'] ?? 'Client'} · ${workspace['freelancerName'] ?? 'Freelancer'}',
          ),
          AppText(
            '${egp((workspace['amountMinor'] as num?)?.toInt() ?? 0)} · Payment ${_statusLabel(workspace['paymentStatus'])}',
          ),
          if (deadline != null)
            AppText(
              'Deadline: ${MaterialLocalizations.of(context).formatMediumDate(deadline)}',
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _openWorkspace(workspace),
                icon: const Icon(Icons.open_in_new),
                label: const AppText('Open workspace'),
              ),
              if (_canFund(workspace))
                FilledButton.icon(
                  key: ValueKey('fund-escrow-${workspace['id']}'),
                  onPressed: () => _fundEscrow(workspace),
                  icon: const Icon(Icons.lock_outline),
                  label: const AppText('Fund escrow'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _offerCard(Map<String, dynamic> offer) {
    final id = offer['id'] as String? ?? '';
    final status = offer['status'] as String? ?? 'draft';
    final senderId = offer['senderId'] as String? ?? '';
    final recipientId = offer['recipientId'] as String? ?? '';
    final me = AccountStore.instance.userId;
    final isSender = me.isNotEmpty && senderId == me;
    final isRecipient = me.isNotEmpty && recipientId == me;
    final deadline = DateTime.tryParse(offer['deadline'] as String? ?? '');
    final amount = (offer['amountMinor'] as num?)?.toInt() ?? 0;

    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  offer['title'] as String? ?? 'Official offer',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Chip(label: AppText(_statusLabel(status))),
            ],
          ),
          AppText(
            '${offer['senderName'] ?? 'Sender'} → ${offer['recipientName'] ?? 'Recipient'}',
          ),
          AppText(
            '${egp(amount)} · Commission ${egp((offer['commissionMinor'] as num?)?.toInt() ?? 0)} · Net ${egp((offer['netMinor'] as num?)?.toInt() ?? 0)}',
          ),
          if (deadline != null)
            AppText(
              'Deadline: ${MaterialLocalizations.of(context).formatMediumDate(deadline)}',
            ),
          if ((offer['description'] as String? ?? '').isNotEmpty)
            AppText(offer['description'] as String),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (isSender && status == 'draft') ...[
                OutlinedButton(
                  key: ValueKey('offer-edit-$id'),
                  onPressed: () => _editOffer(offer),
                  child: const AppText('Edit'),
                ),
                FilledButton(
                  key: ValueKey('offer-send-$id'),
                  onPressed: () => _runAction(
                    () => ApiClient.instance.sendOffer(id),
                    'Offer sent.',
                  ),
                  child: const AppText('Send'),
                ),
              ],
              if (isSender && status == 'sent')
                OutlinedButton(
                  key: ValueKey('offer-withdraw-$id'),
                  onPressed: () => _runAction(
                    () => ApiClient.instance.withdrawOffer(id),
                    'Offer withdrawn.',
                  ),
                  child: const AppText('Withdraw'),
                ),
              if (isRecipient && status == 'sent') ...[
                FilledButton(
                  key: ValueKey('offer-accept-$id'),
                  onPressed: () => _runAction(
                    () => ApiClient.instance.acceptOffer(id),
                    'Offer accepted. The project workspace is open.',
                  ),
                  child: const AppText('Accept'),
                ),
                OutlinedButton(
                  key: ValueKey('offer-decline-$id'),
                  onPressed: () => _runAction(
                    () => ApiClient.instance.declineOffer(id),
                    'Offer declined.',
                  ),
                  child: const AppText('Decline'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _paymentsCard(Map<String, dynamic> workspace) {
    final id = workspace['id'] as String;
    final data = _workspacePayments[id];
    final items = (data?['items'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
    final status =
        data?['paymentStatus'] as String? ??
        workspace['paymentStatus'] as String? ??
        'unfunded';
    final error = _workspacePaymentErrors[id];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CardBox(
        key: ValueKey('workspace-payments-$id'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: AppText(
                    workspace['title'] as String? ?? 'Project',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Chip(label: AppText(_statusLabel(status))),
              ],
            ),
            AppText(
              '${egp((workspace['amountMinor'] as num?)?.toInt() ?? 0)} · '
              '${workspace['clientName'] ?? 'Client'} · ${workspace['freelancerName'] ?? 'Freelancer'}',
            ),
            if (_canFund(workspace)) ...[
              const SizedBox(height: 8),
              FilledButton.icon(
                key: ValueKey('payments-fund-$id'),
                onPressed: () => _fundEscrow(workspace),
                icon: const Icon(Icons.lock_outline),
                label: const AppText('Fund escrow'),
              ),
            ],
            const SizedBox(height: 10),
            if (error != null)
              AppText(error, style: const TextStyle(color: orange))
            else if (items.isEmpty)
              const AppText('No receipts yet.')
            else
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        item['direction'] == 'in'
                            ? Icons.south_west
                            : Icons.north_east,
                        size: 17,
                        color: item['direction'] == 'in' ? sky : orange,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              (item['type'] as String? ?? '').replaceAll(
                                '_',
                                ' ',
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if ((item['note'] as String? ?? '').isNotEmpty)
                              AppText(
                                item['note'] as String,
                                style: const TextStyle(fontSize: 12),
                              ),
                          ],
                        ),
                      ),
                      AppText(
                        '${item['direction'] == 'in' ? '+' : '-'}'
                        '${egp((item['amountMinor'] as num?)?.toInt() ?? 0)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Future<void> _editOffer(Map<String, dynamic> offer) async {
    final updated = await showOfferDraft(
      context,
      recipientId: offer['recipientId'] as String? ?? '',
      recipientName: offer['recipientName'] as String? ?? 'Recipient',
      offer: offer,
    );
    if (updated != null && mounted) await _load();
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => CardBox(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 32, color: sky),
        const SizedBox(height: 10),
        AppText(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        AppText(detail),
      ],
    ),
  );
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

/// Creates or edits an official offer on the server and optionally sends it.
Future<Map<String, dynamic>?> showOfferDraft(
  BuildContext context, {
  required String recipientId,
  required String recipientName,
  Map<String, dynamic>? offer,
}) {
  if (recipientId.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: AppText('This profile has no server account to hire.'),
      ),
    );
    return Future.value();
  }
  return showDialog<Map<String, dynamic>>(
    context: context,
    builder: (_) => _OfferDraftDialog(
      recipientId: recipientId,
      recipientName: recipientName,
      offer: offer,
    ),
  );
}

class _OfferDraftDialog extends StatefulWidget {
  const _OfferDraftDialog({
    required this.recipientId,
    required this.recipientName,
    this.offer,
  });

  final String recipientId;
  final String recipientName;
  final Map<String, dynamic>? offer;

  @override
  State<_OfferDraftDialog> createState() => _OfferDraftDialogState();
}

class _OfferDraftDialogState extends State<_OfferDraftDialog> {
  final _form = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _fields = {
    'Project title': TextEditingController(
      text: widget.offer?['title'] as String? ?? '',
    ),
    'Description': TextEditingController(
      text: widget.offer?['description'] as String? ?? '',
    ),
    'Agreed price (EGP)': TextEditingController(
      text: widget.offer == null
          ? ''
          : (((widget.offer!['amountMinor'] as num?)?.toInt() ?? 0) / 100)
                .toStringAsFixed(2),
    ),
    'Deliverables': TextEditingController(
      text: widget.offer?['deliverables'] as String? ?? '',
    ),
    'Terms and conditions': TextEditingController(
      text: widget.offer?['terms'] as String? ?? '',
    ),
  };
  DateTime? _deadline;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _deadline = DateTime.tryParse(widget.offer?['deadline'] as String? ?? '');
  }

  @override
  void dispose() {
    for (final field in _fields.values) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _save({required bool send}) async {
    if (!_form.currentState!.validate()) return;
    if (_deadline == null) {
      setState(() => _error = 'Select a deadline before continuing.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final body = <String, dynamic>{
        'title': _fields['Project title']!.text.trim(),
        'description': _fields['Description']!.text.trim(),
        'deliverables': _fields['Deliverables']!.text.trim(),
        'terms': _fields['Terms and conditions']!.text.trim(),
        'deadline': _deadline!.toUtc().toIso8601String(),
        'amountMinor': parseEgpMinor(_fields['Agreed price (EGP)']!.text),
      };
      final existingId = widget.offer?['id'] as String?;
      final saved = existingId == null
          ? await ApiClient.instance.createOffer({
              ...body,
              'recipientId': widget.recipientId,
            })
          : await ApiClient.instance.updateOffer(existingId, body);
      final result = send
          ? await ApiClient.instance.sendOffer(saved['id'] as String)
          : saved;
      if (mounted) Navigator.pop(context, result);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not reach the server.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final amount = parseEgpMinor(_fields['Agreed price (EGP)']!.text);
    return AlertDialog(
      title: AppText(
        widget.offer == null
            ? 'Official offer · ${widget.recipientName}'
            : 'Edit offer · ${widget.recipientName}',
      ),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final field in _fields.entries) ...[
                  TextFormField(
                    key: ValueKey('offer-field-${field.key}'),
                    controller: field.value,
                    maxLines:
                        field.key == 'Description' ||
                            field.key == 'Deliverables' ||
                            field.key == 'Terms and conditions'
                        ? 3
                        : 1,
                    keyboardType: field.key.contains('price')
                        ? const TextInputType.numberWithOptions(decimal: true)
                        : null,
                    decoration: InputDecoration(
                      labelText: field.key,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {}),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Required';
                      }
                      if (field.key.contains('price') &&
                          parseEgpMinor(value) == null) {
                        return 'Enter a positive amount';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                OutlinedButton.icon(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate:
                          _deadline ??
                          DateTime.now().add(const Duration(days: 7)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 730)),
                    );
                    if (date != null && mounted) {
                      setState(() => _deadline = date);
                    }
                  },
                  icon: const Icon(Icons.calendar_month),
                  label: AppText(
                    _deadline == null
                        ? 'Select deadline'
                        : MaterialLocalizations.of(
                            context,
                          ).formatMediumDate(_deadline!),
                  ),
                ),
                if (amount != null && amount > 0) ...[
                  const SizedBox(height: 12),
                  AppText(
                    'Workfolio commission (6%): ${egp(projectCommissionMinor(amount))}',
                  ),
                  AppText(
                    'Net freelancer earnings (94%): ${egp(projectNetMinor(amount))}',
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  AppText(_error!, style: const TextStyle(color: orange)),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const AppText('Close'),
        ),
        OutlinedButton(
          key: const ValueKey('offer-save-draft'),
          onPressed: _saving ? null : () => _save(send: false),
          child: const AppText('Save draft'),
        ),
        FilledButton(
          key: const ValueKey('offer-save-send'),
          onPressed: _saving ? null : () => _save(send: true),
          child: const AppText('Save & send'),
        ),
      ],
    );
  }
}
