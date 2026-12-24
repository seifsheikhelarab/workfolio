import 'package:material_ui/material_ui.dart';

import '../data/api_client.dart';
import '../data/payment_data.dart';
import '../l10n/enum_labels.dart';
import '../widgets/common.dart';

/// The freelancer side of team contracts: contracts assigned to me and my
/// accept or decline response.
class TeamContractsPage extends StatefulWidget {
  const TeamContractsPage({super.key});

  @override
  State<TeamContractsPage> createState() => _TeamContractsPageState();
}

class _TeamContractsPageState extends State<TeamContractsPage> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) setState(() => _loading = true);
    try {
      final items = await ApiClient.instance.myTeamContracts();
      if (!mounted) return;
      setState(() {
        _items = items;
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
        _error = context.l10n.noticeCouldNotLoadTeamContracts;
      });
    }
  }

  Future<void> _respond(
    Map<String, dynamic> item, {
    required bool accept,
  }) async {
    final contract = item['contract'] as Map<String, dynamic>? ?? const {};
    final id = contract['id'] as String? ?? '';
    if (id.isEmpty) return;
    try {
      await ApiClient.instance.respondToTeamContract(id, accept: accept);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: AppText(
              accept
                  ? context.l10n.workspaceTeamContractAccepted
                  : context.l10n.workspaceTeamContractDeclined,
            ),
          ),
        );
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

  @override
  Widget build(BuildContext context) => PageFrame(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          context.l10n.workspacemyTeamContracts,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        AppText(context.l10n.workspaceteamContractsAssignedToYou),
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
        else if (_items.isEmpty)
          CardBox(child: AppText(context.l10n.emptyNoTeamContracts))
        else
          for (final item in _items) _contractCard(item),
      ],
    ),
  );

  Widget _contractCard(Map<String, dynamic> item) {
    final contract = item['contract'] as Map<String, dynamic>? ?? const {};
    final participant =
        item['participant'] as Map<String, dynamic>? ?? const {};
    final id = contract['id'] as String? ?? '';
    final contractStatus = contract['status'] as String? ?? '';
    final participantStatus = participant['status'] as String? ?? '';
    final deadline = DateTime.tryParse(contract['deadline'] as String? ?? '');
    final canRespond =
        contractStatus == 'sent' && participantStatus == 'invited';
    return CardBox(
      key: ValueKey('my-team-contract-$id'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  contract['title'] as String? ??
                      context.l10n.workspaceTeamContractTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Chip(label: AppText(localizedEnumLabel(context, contractStatus))),
            ],
          ),
          AppText(
            item['organizationName'] as String? ?? context.l10n.commonCompany,
          ),
          AppText(
            context.l10n.workspaceRoleAmount(
              participant['roleTitle'] as String? ??
                  context.l10n.commonTeamMember,
              egp((participant['amountMinor'] as num?)?.toInt() ?? 0),
            ),
          ),
          if (deadline != null)
            AppText(
              context.l10n.deadlineLabel(
                MaterialLocalizations.of(context).formatMediumDate(deadline),
              ),
            ),
          if ((contract['scope'] as String? ?? '').isNotEmpty)
            AppText(contract['scope'] as String),
          if ((contract['terms'] as String? ?? '').isNotEmpty)
            AppText(
              contract['terms'] as String,
              style: const TextStyle(fontSize: 12),
            ),
          const SizedBox(height: 6),
          Chip(
            label: AppText(
              context.l10n.workspaceMyResponse(
                localizedEnumLabel(context, participantStatus),
              ),
            ),
          ),
          if (canRespond) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  key: ValueKey('team-contract-accept-$id'),
                  onPressed: () => _respond(item, accept: true),
                  child: AppText(context.l10n.workspaceaccept),
                ),
                OutlinedButton(
                  key: ValueKey('team-contract-decline-$id'),
                  onPressed: () => _respond(item, accept: false),
                  child: AppText(context.l10n.workspacedecline),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
