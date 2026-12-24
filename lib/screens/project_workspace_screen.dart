import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../data/account_store.dart';
import '../data/api_client.dart';
import '../data/payment_data.dart';
import '../l10n/enum_labels.dart';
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
          if (mounted) {
            paymentErrors[id] = context.l10n.noticeCouldNotLoadReceipts;
          }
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
        _error = context.l10n.noticeCouldNotLoadWorkspace;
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
        SnackBar(content: AppText(context.l10n.serverUnreachable)),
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
          AppText(
            context.l10n.messagesprojectWorkspace,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          AppText(context.l10n.workspaceofficialOffersLiveProjectsDeliverables),
          if (AccountStore.instance.accountRole == AccountRole.freelancer) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const ValueKey('my-team-contracts'),
              onPressed: () => Navigator.push<void>(
                context,
                MaterialPageRoute(builder: (_) => const TeamContractsPage()),
              ),
              icon: const Icon(Icons.description_outlined),
              label: AppText(context.l10n.workspacemyTeamContracts),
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
                  TextButton(
                    onPressed: _load,
                    child: AppText(context.l10n.commonRetry),
                  ),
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
                _EmptyCard(
                  icon: Icons.work_outline,
                  title: context.l10n.emptyNoActiveProjects,
                  detail: context.l10n.workspaceProjectOpensOnOffer,
                ),
              ]
            : [for (final workspace in _workspaces) _workspaceCard(workspace)];
      case 'Official offers':
        return _offers.isEmpty
            ? [
                _EmptyCard(
                  icon: Icons.description_outlined,
                  title: context.l10n.emptyNoOfficialOffers,
                  detail: context.l10n.messagesCreateConversationFrom,
                ),
              ]
            : [for (final offer in _offers) _offerCard(offer)];
      case 'Applications':
        return _applications.isEmpty
            ? [
                _EmptyCard(
                  icon: Icons.send_outlined,
                  title: context.l10n.emptyNoProjectProposals,
                  detail: context.l10n.jobsProposalsAppearHere,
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
                              context.l10n.workspaceProjectProposal,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Chip(
                          label: AppText(
                            localizedEnumLabel(context, application['status']),
                          ),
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
            _EmptyCard(
              icon: Icons.payments_outlined,
              title: context.l10n.emptyNoProjectPayments,
              detail: context.l10n.workspaceEscrowEmpty,
            ),
          ];
        }
        return [for (final workspace in _workspaces) _paymentsCard(workspace)];
      case 'Disputes':
        return _disputes.isEmpty
            ? [
                _EmptyCard(
                  icon: Icons.gavel_outlined,
                  title: context.l10n.emptyNoDisputes,
                  detail: context.l10n.workspaceOpenDisputeHint,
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
                                    context.l10n.workspaceDisputeTitle,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Chip(
                              label: AppText(
                                localizedEnumLabel(context, dispute['status']),
                              ),
                            ),
                          ],
                        ),
                        AppText(dispute['reason'] as String? ?? ''),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () => _openDispute(dispute),
                          icon: const Icon(Icons.open_in_new),
                          label: AppText(context.l10n.workspaceopenDispute),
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
                  workspace['title'] as String? ?? context.l10n.enumProject,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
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
          AppText(
            context.l10n.workspaceClientFreelancer(
              workspace['clientName'] as String? ?? context.l10n.enumClient,
              workspace['freelancerName'] as String? ??
                  context.l10n.enumFreelancer,
            ),
          ),
          AppText(
            context.l10n.workspacePaymentAmountStatus(
              egp((workspace['amountMinor'] as num?)?.toInt() ?? 0),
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
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _openWorkspace(workspace),
                icon: const Icon(Icons.open_in_new),
                label: AppText(context.l10n.workspaceopenWorkspace),
              ),
              if (_canFund(workspace))
                FilledButton.icon(
                  key: ValueKey('fund-escrow-${workspace['id']}'),
                  onPressed: () => _fundEscrow(workspace),
                  icon: const Icon(Icons.lock_outline),
                  label: AppText(context.l10n.workspacefundEscrow),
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
                  offer['title'] as String? ??
                      context.l10n.messagesofficialOffer,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Chip(label: AppText(localizedEnumLabel(context, status))),
            ],
          ),
          AppText(
            context.l10n.workspaceOfferParties(
              offer['senderName'] as String? ?? context.l10n.commonSender,
              offer['recipientName'] as String? ?? context.l10n.commonRecipient,
            ),
          ),
          AppText(
            context.l10n.workspaceOfferAmountSummary(
              egp(amount),
              egp((offer['commissionMinor'] as num?)?.toInt() ?? 0),
              egp((offer['netMinor'] as num?)?.toInt() ?? 0),
            ),
          ),
          if (deadline != null)
            AppText(
              context.l10n.deadlineLabel(
                MaterialLocalizations.of(
                  context,
                ).formatMediumDate(deadline.toLocal()),
              ),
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
                  child: AppText(context.l10n.workspaceedit),
                ),
                FilledButton(
                  key: ValueKey('offer-send-$id'),
                  onPressed: () => _runAction(
                    () => ApiClient.instance.sendOffer(id),
                    context.l10n.workspaceOfferSent,
                  ),
                  child: AppText(context.l10n.workspacesend),
                ),
              ],
              if (isSender && status == 'sent')
                OutlinedButton(
                  key: ValueKey('offer-withdraw-$id'),
                  onPressed: () => _runAction(
                    () => ApiClient.instance.withdrawOffer(id),
                    context.l10n.workspaceOfferWithdrawn,
                  ),
                  child: AppText(context.l10n.workspacewithdraw),
                ),
              if (isRecipient && status == 'sent') ...[
                FilledButton(
                  key: ValueKey('offer-accept-$id'),
                  onPressed: () => _runAction(
                    () => ApiClient.instance.acceptOffer(id),
                    context.l10n.workspaceOfferAccepted,
                  ),
                  child: AppText(context.l10n.workspaceaccept),
                ),
                OutlinedButton(
                  key: ValueKey('offer-decline-$id'),
                  onPressed: () => _runAction(
                    () => ApiClient.instance.declineOffer(id),
                    context.l10n.workspaceOfferDeclined,
                  ),
                  child: AppText(context.l10n.workspacedecline),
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
                    workspace['title'] as String? ?? context.l10n.enumProject,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Chip(label: AppText(localizedEnumLabel(context, status))),
              ],
            ),
            AppText(
              context.l10n.workspacePaymentsMeta(
                egp((workspace['amountMinor'] as num?)?.toInt() ?? 0),
                workspace['clientName'] as String? ?? context.l10n.enumClient,
                workspace['freelancerName'] as String? ??
                    context.l10n.enumFreelancer,
              ),
            ),
            if (_canFund(workspace)) ...[
              const SizedBox(height: 8),
              FilledButton.icon(
                key: ValueKey('payments-fund-$id'),
                onPressed: () => _fundEscrow(workspace),
                icon: const Icon(Icons.lock_outline),
                label: AppText(context.l10n.workspacefundEscrow),
              ),
            ],
            const SizedBox(height: 10),
            if (error != null)
              AppText(error, style: const TextStyle(color: orange))
            else if (items.isEmpty)
              AppText(context.l10n.emptyNoReceipts)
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
                              localizedEnumLabel(context, item['type']),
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

/// Creates or edits an official offer on the server and optionally sends it.
Future<Map<String, dynamic>?> showOfferDraft(
  BuildContext context, {
  required String recipientId,
  required String recipientName,
  Map<String, dynamic>? offer,
}) {
  if (recipientId.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: AppText(context.l10n.workspacethisProfileHasNoServer)),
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
    context.l10n.paymentsAgreedPriceEgp: TextEditingController(
      text: widget.offer == null
          ? ''
          : NumberFormat(
              '0.00',
              Localizations.localeOf(context).toString(),
            ).format(
              ((widget.offer!['amountMinor'] as num?)?.toInt() ?? 0) / 100,
            ),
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
      setState(() => _error = context.l10n.workspaceSelectDeadlineContinue);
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
            ? context.l10n.workspaceOfferDialogCreateTitle(widget.recipientName)
            : context.l10n.workspaceOfferDialogEditTitle(widget.recipientName),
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
                    context.l10n.commissionAmount(
                      egp(projectCommissionMinor(amount)),
                    ),
                  ),
                  AppText(
                    context.l10n.netFreelancerEarnings(
                      egp(projectNetMinor(amount)),
                    ),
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
          child: AppText(context.l10n.profileclose),
        ),
        OutlinedButton(
          key: const ValueKey('offer-save-draft'),
          onPressed: _saving ? null : () => _save(send: false),
          child: AppText(context.l10n.workspacesaveDraft),
        ),
        FilledButton(
          key: const ValueKey('offer-save-send'),
          onPressed: _saving ? null : () => _save(send: true),
          child: AppText(context.l10n.workspacesaveSend),
        ),
      ],
    );
  }
}
