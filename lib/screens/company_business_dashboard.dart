import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../data/account_store.dart';
import '../data/api_client.dart';
import '../data/business_suite.dart';
import '../data/payment_data.dart';
import '../l10n/enum_labels.dart';
import '../widgets/common.dart';
import 'opportunity_form.dart';
import 'payments_screen.dart';
import 'project_workspace_screen.dart';

/// Picks the brief documents attached to a team request.
typedef BriefPicker = Future<List<TeamBriefFile>> Function();

class TeamBriefFile {
  const TeamBriefFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}

Future<List<TeamBriefFile>> _pickBriefs() async {
  final selection = await FilePicker.platform.pickFiles(
    allowMultiple: true,
    withData: true,
  );
  return [
    for (final file in selection?.files ?? const <PlatformFile>[])
      if (file.bytes != null)
        TeamBriefFile(name: file.name, bytes: file.bytes!),
  ];
}

const _pipelineStages = [
  'applications',
  'shortlisted',
  'interviews',
  'offers',
  'hired',
];

String _initials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase());
  final value = parts.join();
  return value.isEmpty ? 'WF' : value;
}

Map<String, dynamic>? _map(Object? value) =>
    value is Map<String, dynamic> ? value : null;

class CompanyBusinessDashboard extends StatefulWidget {
  const CompanyBusinessDashboard({
    super.key,
    required this.onTalent,
    required this.onWorkspace,
    this.briefPicker,
  });

  final ValueChanged<String> onTalent;
  final VoidCallback onWorkspace;
  final BriefPicker? briefPicker;

  @override
  State<CompanyBusinessDashboard> createState() =>
      _CompanyBusinessDashboardState();
}

class _CompanyBusinessDashboardState extends State<CompanyBusinessDashboard> {
  Map<String, int> counts = {for (final stage in _pipelineStages) stage: 0};
  List<Map<String, dynamic>> pipeline = const [];
  List<Map<String, dynamic>> recommendations = const [];
  List<Map<String, dynamic>> teamRequests = const [];
  List<Map<String, dynamic>> contracts = const [];
  bool _loading = true;
  String? _error;
  bool _subscriptionRequired = false;

  String? get _organizationId =>
      AccountStore.instance.activeOrganizationId ??
      AccountStore.instance.company?.id;

  bool get _canManage => AccountStore.instance.canManageCompany;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    final organizationId = _organizationId;
    if (organizationId == null ||
        !AccountStore.instance.companySubscriptionActive) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final results = await Future.wait<Object>([
        ApiClient.instance.recruitmentPipeline(organizationId),
        ApiClient.instance.organizationRecommendations(organizationId),
        ApiClient.instance.teamRequests(organizationId),
        ApiClient.instance.teamContracts(organizationId),
      ]);
      if (!mounted) return;
      final recruitment = results[0] as Map<String, dynamic>;
      final rawCounts = _map(recruitment['counts']) ?? const {};
      setState(() {
        counts = {
          for (final stage in _pipelineStages)
            stage: (rawCounts[stage] as num?)?.toInt() ?? 0,
        };
        pipeline = (recruitment['items'] as List<dynamic>? ?? const [])
            .cast<Map<String, dynamic>>();
        recommendations = results[1] as List<Map<String, dynamic>>;
        teamRequests = results[2] as List<Map<String, dynamic>>;
        contracts = results[3] as List<Map<String, dynamic>>;
        _loading = false;
        _subscriptionRequired = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (error.code == 'subscription_required') {
          _subscriptionRequired = true;
        } else {
          _error = error.message;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = context.l10n.noticeCouldNotLoadBusinessSuite;
      });
    }
  }

  bool _handleError(Object error) {
    if (error is ApiException && error.code == 'subscription_required') {
      setState(() => _subscriptionRequired = true);
      return true;
    }
    if (mounted) {
      final message = error is ApiException
          ? error.message
          : context.l10n.serverUnreachable;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: AppText(message)));
    }
    return false;
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: AppText(message)));
  }

  Future<void> _openSubscriptionCheckout() async {
    final organizationId = _organizationId;
    if (organizationId == null) return;
    await openPaymentCheckout(
      context,
      companyQuote(
        organizationId: organizationId,
        amountMinor:
            AccountStore.instance.companySubscription.amountMinor ??
            businessSuiteAnnualMinor,
      ),
    );
    if (mounted) await _loadAll();
  }

  Future<void> _advance(Map<String, dynamic> item, String stage) async {
    final organizationId = _organizationId;
    if (organizationId == null || !_canManage) return;
    try {
      await ApiClient.instance.advancePipelineStage(
        organizationId,
        item['id'] as String,
        stage,
      );
      await _loadAll();
    } catch (error) {
      _handleError(error);
    }
  }

  Future<void> _createTeamRequest(_TeamRequestDraft draft) async {
    final organizationId = _organizationId;
    if (organizationId == null || !_canManage) return;
    try {
      final briefKeys = <String>[];
      for (final file in draft.files) {
        briefKeys.add(
          await ApiClient.instance.uploadBytes(
            area: 'brief',
            contentType: contentTypeForDocument(file.name, file.bytes),
            bytes: file.bytes,
          ),
        );
      }
      await ApiClient.instance.createTeamRequest(organizationId, {
        'title': draft.title,
        'description': draft.description,
        'roles': draft.roles.toList(),
        'briefKeys': briefKeys,
      });
      if (!mounted) return;
      _snack(context.l10n.workspaceTeamRequestSent);
      await _loadAll();
    } catch (error) {
      _handleError(error);
    }
  }

  Future<void> _createContract(Map<String, dynamic> body) async {
    final organizationId = _organizationId;
    if (organizationId == null || !_canManage) return;
    try {
      await ApiClient.instance.createTeamContract(organizationId, body);
      if (!mounted) return;
      _snack(context.l10n.workspaceTeamContractCreated);
      await _loadAll();
    } catch (error) {
      _handleError(error);
    }
  }

  Future<void> _contractAction(
    Map<String, dynamic> contract,
    Future<Map<String, dynamic>> Function(String organizationId, String id)
    action,
    String success,
  ) async {
    final organizationId = _organizationId;
    if (organizationId == null || !_canManage) return;
    try {
      await action(organizationId, contract['id'] as String);
      if (!mounted) return;
      _snack(success);
      await _loadAll();
    } catch (error) {
      _handleError(error);
    }
  }

  List<String> get _roleSuggestions {
    final roles = <String>{};
    for (final item in recommendations) {
      final profile = _map(item['profile']);
      final headline = profile?['headline'] as String? ?? '';
      if (headline.isNotEmpty) roles.add(headline);
      for (final skill
          in (profile?['skills'] as List<dynamic>? ?? const [])
              .cast<String>()) {
        if (skill.isNotEmpty) roles.add(skill);
      }
    }
    return roles.toList();
  }

  Future<void> _requestTeam() async {
    if (!_canManage) return;
    final draft = await showDialog<_TeamRequestDraft>(
      context: context,
      builder: (_) => _TeamRequestDialog(
        roles: _roleSuggestions,
        briefPicker: widget.briefPicker ?? _pickBriefs,
      ),
    );
    if (draft != null && mounted) await _createTeamRequest(draft);
  }

  Future<void> _prepareTeamContract() async {
    if (!_canManage || recommendations.isEmpty) return;
    final body = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _TeamContractDialog(talent: recommendations),
    );
    if (body != null && mounted) await _createContract(body);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AccountStore.instance,
    builder: (context, _) => _buildBody(context),
  );

  Widget _buildBody(BuildContext context) {
    final organizationId = _organizationId;
    if (organizationId == null) {
      return PageFrame(
        child: CardBox(
          child: AppText(context.l10n.companynoCompanyOrganizationIsConnected),
        ),
      );
    }
    if (!AccountStore.instance.companySubscriptionActive ||
        _subscriptionRequired) {
      return PageFrame(child: _subscriptionGate());
    }
    return PageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _headerCard(),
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
                    onPressed: _loadAll,
                    child: AppText(context.l10n.commonRetry),
                  ),
                ],
              ),
            )
          else ...[
            _pipelineCard(),
            const SizedBox(height: 18),
            _recommendationsCard(),
            const SizedBox(height: 18),
            _teamRequestsCard(),
            const SizedBox(height: 18),
            _contractsCard(),
          ],
        ],
      ),
    );
  }

  Widget _subscriptionGate() => CardBox(
    key: const ValueKey('business-subscription-gate'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Chip(
          avatar: const Icon(Icons.verified, color: sky),
          label: AppText(context.l10n.navBusinessSuitePro),
        ),
        AppText(
          context.l10n.companyanActiveBusinessSuitePro,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        AppText(context.l10n.companytheServerCheckedThisCompany),
        const SizedBox(height: 14),
        if (_canManage)
          FilledButton.icon(
            key: const ValueKey('business-subscription-checkout'),
            onPressed: _openSubscriptionCheckout,
            icon: const Icon(Icons.payments_outlined),
            label: AppText(context.l10n.companysubscribeToBusinessSuitePro),
          )
        else
          AppText(
            context.l10n.companyonlyCompanyOwnersAndAdmins,
            style: const TextStyle(fontSize: 12),
          ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _loadAll,
          child: AppText(context.l10n.companycheckAgain),
        ),
      ],
    ),
  );

  Widget _headerCard() => CardBox(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Chip(
          avatar: const Icon(Icons.verified, color: sky),
          label: AppText(context.l10n.navBusinessSuitePro),
        ),
        AppText(
          AccountStore.instance.companyName.isEmpty
              ? context.l10n.companyDashboard
              : context.l10n.companyDashboardNamed(
                  AccountStore.instance.companyName,
                ),
          style: const TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w800,
            fontFamily: displayFont,
          ),
        ),
        const SizedBox(height: 8),
        AppText(
          _canManage
              ? context.l10n.companyRecruitmentDescription
              : context.l10n.companyMemberViewDescription(
                  localizedEnumLabel(
                    context,
                    AccountStore.instance.companyRole.isEmpty
                        ? 'member'
                        : AccountStore.instance.companyRole,
                  ),
                ),
        ),
        const SizedBox(height: 15),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            const OpportunityPostingButton(),
            if (_canManage)
              OutlinedButton.icon(
                key: const ValueKey('team-request-open'),
                onPressed: _requestTeam,
                icon: const Icon(Icons.groups_outlined),
                label: AppText(context.l10n.companyrequestAFullTeam),
              ),
            OutlinedButton.icon(
              onPressed: widget.onWorkspace,
              icon: const Icon(Icons.work_outline),
              label: AppText(context.l10n.companyhiringWorkspace),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _pipelineCard() => CardBox(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          context.l10n.companyrecruitmentPipeline,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: [
            for (final stage in _pipelineStages)
              SizedBox(
                width: 150,
                child: CardBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(localizedEnumLabel(context, stage)),
                      AppText(
                        '${counts[stage] ?? 0}',
                        key: ValueKey('recruitment-count-$stage'),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        AppText(
          context.l10n.companywithdrawnApplicationsAreExcludedFrom,
          style: const TextStyle(fontSize: 12),
        ),
        if (pipeline.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: AppText(context.l10n.emptyNoApplications),
          )
        else
          for (final item in pipeline) _pipelineTile(item),
      ],
    ),
  );

  Widget _pipelineTile(Map<String, dynamic> item) {
    final applicant = _map(item['applicant']) ?? const {};
    final status = item['status'] as String? ?? '';
    final stage = item['stage'] as String? ?? 'applications';
    final withdrawn = status == 'withdrawn';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Avatar(
        initials: _initials(
          applicant['name'] as String? ?? context.l10n.enumFreelancer,
        ),
      ),
      title: AppText(
        applicant['name'] as String? ?? context.l10n.commonApplicant,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            context.l10n.metaPair(
              applicant['headline'] as String? ?? context.l10n.enumFreelancer,
              item['jobTitle'] as String? ?? context.l10n.commonJob,
            ),
            style: const TextStyle(fontSize: 12),
          ),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              Chip(label: AppText(localizedEnumLabel(context, stage))),
              if (status.isNotEmpty)
                Chip(
                  label: AppText(
                    withdrawn
                        ? context.l10n.enumWithdrawn
                        : localizedEnumLabel(context, status),
                  ),
                ),
            ],
          ),
        ],
      ),
      trailing: _canManage && !withdrawn
          ? PopupMenuButton<String>(
              key: ValueKey('pipeline-advance-${item['id']}'),
              tooltip: context.l10n.companyAdvanceStage,
              onSelected: (value) => _advance(item, value),
              itemBuilder: (_) => [
                for (final option in _pipelineStages)
                  if (option != stage)
                    PopupMenuItem(
                      value: option,
                      child: AppText(
                        context.l10n.companyMoveToStage(
                          localizedEnumLabel(context, option),
                        ),
                      ),
                    ),
              ],
              child: const Icon(Icons.arrow_forward),
            )
          : null,
    );
  }

  Widget _recommendationsCard() => CardBox(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          context.l10n.companytalentRecommendations,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        AppText(context.l10n.companyrankedVerifiedFreelancersFromThe),
        if (recommendations.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: AppText(context.l10n.emptyNoRecommendedFreelancers),
          )
        else
          for (final item in recommendations) _recommendationTile(item),
      ],
    ),
  );

  Widget _recommendationTile(Map<String, dynamic> item) {
    final person = _map(item['user']) ?? const {};
    final profile = _map(item['profile']) ?? const {};
    final name = person['name'] as String? ?? context.l10n.enumFreelancer;
    final id = person['id'] as String? ?? '';
    final skills = (profile['skills'] as List<dynamic>? ?? const [])
        .cast<String>();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Avatar(initials: _initials(name)),
      title: AppText(name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            context.l10n.metaPair(
              profile['headline'] as String? ?? context.l10n.commonCreative,
              profile['location'] as String? ?? '',
            ),
            style: const TextStyle(fontSize: 12),
          ),
          AppText(
            context.l10n.companyRecommendationStats(
              (item['rating'] as num?)?.toStringAsFixed(1) ??
                  context.l10n.companyNewTalent,
              (item['ratingCount'] as num?)?.toInt() ?? 0,
              (item['completedProjects'] as num?)?.toInt() ?? 0,
            ),
            style: const TextStyle(fontSize: 12),
          ),
          if (skills.isNotEmpty)
            Wrap(
              spacing: 4,
              children: [
                for (final skill in skills.take(4)) Chip(label: AppText(skill)),
              ],
            ),
        ],
      ),
      trailing: Wrap(
        spacing: 4,
        children: [
          IconButton(
            tooltip: context.l10n.hiringviewProfile,
            onPressed: id.isEmpty ? null : () => widget.onTalent(id),
            icon: const Icon(Icons.chevron_right),
          ),
          if (_canManage)
            OutlinedButton(
              onPressed: id.isEmpty
                  ? null
                  : () => showOfferDraft(
                      context,
                      recipientId: id,
                      recipientName: name,
                    ),
              child: AppText(context.l10n.navHire),
            ),
        ],
      ),
    );
  }

  Widget _teamRequestsCard() => CardBox(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: AppText(
                context.l10n.companyteamRequests,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (_canManage)
              FilledButton.icon(
                key: const ValueKey('team-request-create'),
                onPressed: _requestTeam,
                icon: const Icon(Icons.group_add_outlined),
                label: AppText(context.l10n.companycreateTeamRequest),
              ),
          ],
        ),
        const SizedBox(height: 8),
        AppText(context.l10n.companyuploadAProjectBriefSelect),
        if (teamRequests.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: AppText(context.l10n.companynoTeamRequestsYet),
          )
        else
          for (final request in teamRequests) _teamRequestTile(request),
      ],
    ),
  );

  Widget _teamRequestTile(Map<String, dynamic> request) {
    final roles = (request['roles'] as List<dynamic>? ?? const [])
        .cast<String>();
    final briefKeys = (request['briefKeys'] as List<dynamic>? ?? const [])
        .cast<String>();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Avatar(initials: 'TR'),
      title: AppText(
        request['title'] as String? ?? context.l10n.commonTeamRequest,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if ((request['description'] as String? ?? '').isNotEmpty)
            AppText(request['description'] as String),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final role in roles) Chip(label: AppText(role)),
              Chip(
                label: AppText(
                  localizedEnumLabel(context, request['status'] ?? 'open'),
                ),
              ),
              if (briefKeys.isNotEmpty)
                Chip(
                  label: AppText(context.l10n.briefsCount(briefKeys.length)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _contractsCard() => CardBox(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: AppText(
                context.l10n.companyteamContracts,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (_canManage)
              FilledButton.icon(
                key: const ValueKey('team-contract-create'),
                onPressed: recommendations.isEmpty
                    ? null
                    : _prepareTeamContract,
                icon: const Icon(Icons.description_outlined),
                label: AppText(context.l10n.companycreateContract),
              ),
          ],
        ),
        const SizedBox(height: 8),
        AppText(context.l10n.companycontractsAreCreatedAsDrafts),
        if (contracts.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: AppText(context.l10n.companynoTeamContractsYet),
          )
        else
          for (final contract in contracts) _contractTile(contract),
      ],
    ),
  );

  Widget _contractTile(Map<String, dynamic> contract) {
    final id = contract['id'] as String? ?? '';
    final status = contract['status'] as String? ?? 'draft';
    final deadline = DateTime.tryParse(contract['deadline'] as String? ?? '');
    final participants =
        (contract['participants'] as List<dynamic>? ?? const [])
            .cast<Map<String, dynamic>>();
    final canSend = _canManage && status == 'draft';
    final canCancel = _canManage && (status == 'draft' || status == 'sent');
    return CardBox(
      key: ValueKey('team-contract-$id'),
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
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Chip(label: AppText(localizedEnumLabel(context, status))),
            ],
          ),
          AppText(
            context.l10n.metaPair(
              egp((contract['amountMinor'] as num?)?.toInt() ?? 0),
              contract['currency'] as String? ?? 'EGP',
            ),
          ),
          if (deadline != null)
            AppText(
              context.l10n.deadlineLabel(
                MaterialLocalizations.of(context).formatMediumDate(deadline),
              ),
            ),
          const SizedBox(height: 6),
          for (final participant in participants)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  const Icon(Icons.person_outline, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: AppText(
                      context.l10n.metaPair(
                        participant['name'] as String? ??
                            context.l10n.enumParticipant,
                        participant['roleTitle'] as String? ??
                            context.l10n.commonTeamMember,
                      ),
                    ),
                  ),
                  AppText(
                    egp((participant['amountMinor'] as num?)?.toInt() ?? 0),
                  ),
                  const SizedBox(width: 8),
                  Chip(
                    label: AppText(
                      localizedEnumLabel(
                        context,
                        participant['status'] ?? 'invited',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (canSend || canCancel)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (canSend)
                  FilledButton(
                    key: ValueKey('team-contract-send-$id'),
                    onPressed: () => _contractAction(
                      contract,
                      ApiClient.instance.sendTeamContract,
                      context.l10n.workspaceTeamContractSent,
                    ),
                    child: AppText(context.l10n.companysendToParticipants),
                  ),
                if (canCancel)
                  OutlinedButton(
                    key: ValueKey('team-contract-cancel-$id'),
                    onPressed: () => _contractAction(
                      contract,
                      ApiClient.instance.cancelTeamContract,
                      context.l10n.workspaceTeamContractCancelled,
                    ),
                    child: AppText(context.l10n.companycancelContract),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _TeamRequestDraft {
  const _TeamRequestDraft({
    required this.title,
    required this.description,
    required this.roles,
    required this.files,
  });

  final String title;
  final String description;
  final Set<String> roles;
  final List<TeamBriefFile> files;
}

class _TeamRequestDialog extends StatefulWidget {
  const _TeamRequestDialog({required this.roles, required this.briefPicker});

  final List<String> roles;
  final BriefPicker briefPicker;

  @override
  State<_TeamRequestDialog> createState() => _TeamRequestDialogState();
}

class _TeamRequestDialogState extends State<_TeamRequestDialog> {
  final form = GlobalKey<FormState>();
  final title = TextEditingController();
  final description = TextEditingController();
  final customRole = TextEditingController();
  final Set<String> roles = {};
  List<TeamBriefFile> files = const [];

  @override
  void dispose() {
    title.dispose();
    description.dispose();
    customRole.dispose();
    super.dispose();
  }

  void _addCustomRole() {
    final value = customRole.text.trim();
    if (value.isEmpty) return;
    setState(() {
      roles.add(value);
      customRole.clear();
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: AppText(context.l10n.companyprojectTeamRequest),
    content: SizedBox(
      width: 500,
      child: SingleChildScrollView(
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const ValueKey('team-request-title'),
                controller: title,
                decoration: InputDecoration(
                  labelText: context.l10n.companyProjectTitle,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('team-request-description'),
                controller: description,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: context.l10n.companyProjectBriefDeliverables,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              AppText(
                context.l10n.companyrolesNeeded,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final role in widget.roles.toSet())
                    FilterChip(
                      label: AppText(role),
                      selected: roles.contains(role),
                      onSelected: (value) => setState(() {
                        if (value) {
                          roles.add(role);
                        } else {
                          roles.remove(role);
                        }
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('team-request-custom-role'),
                      controller: customRole,
                      decoration: InputDecoration(
                        labelText: context.l10n.companyAddAnotherRole,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      onSubmitted: (_) => _addCustomRole(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: context.l10n.companyAddRole,
                    onPressed: _addCustomRole,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                key: const ValueKey('team-request-attach'),
                onPressed: () async {
                  final picked = await widget.briefPicker();
                  if (mounted) setState(() => files = picked);
                },
                icon: const Icon(Icons.upload_file),
                label: AppText(context.l10n.companyattachProjectBrief),
              ),
              for (final file in files)
                Row(
                  children: [
                    const Icon(Icons.attach_file, size: 16),
                    const SizedBox(width: 4),
                    Expanded(child: AppText(file.name)),
                  ],
                ),
              const SizedBox(height: 8),
              AppText(
                context.l10n.companybriefDocumentsAreUploadedTo,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: AppText(context.l10n.commonCancel),
      ),
      FilledButton(
        key: const ValueKey('team-request-submit'),
        onPressed: roles.isEmpty
            ? null
            : () {
                if (form.currentState!.validate()) {
                  Navigator.pop(
                    context,
                    _TeamRequestDraft(
                      title: title.text.trim(),
                      description: description.text.trim(),
                      roles: Set.of(roles),
                      files: files,
                    ),
                  );
                }
              },
        child: AppText(context.l10n.companysendRequest),
      ),
    ],
  );
}

class _TeamContractDialog extends StatefulWidget {
  const _TeamContractDialog({required this.talent});

  final List<Map<String, dynamic>> talent;

  @override
  State<_TeamContractDialog> createState() => _TeamContractDialogState();
}

class _TeamContractDialogState extends State<_TeamContractDialog> {
  final form = GlobalKey<FormState>();
  final title = TextEditingController();
  final scope = TextEditingController();
  final terms = TextEditingController();
  final Map<String, TextEditingController> amounts = {};
  final Set<String> selected = {};
  DateTime? deadline;

  @override
  void initState() {
    super.initState();
    for (final item in widget.talent) {
      final id = (_map(item['user'])?['id'] as String?) ?? '';
      if (id.isNotEmpty) amounts[id] = TextEditingController();
    }
  }

  @override
  void dispose() {
    title.dispose();
    scope.dispose();
    terms.dispose();
    for (final controller in amounts.values) {
      controller.dispose();
    }
    super.dispose();
  }

  int get totalMinor {
    var total = 0;
    for (final id in selected) {
      total += parseEgpMinor(amounts[id]?.text ?? '') ?? 0;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: AppText(context.l10n.companyfullTeamContract),
    content: SizedBox(
      width: 560,
      child: SingleChildScrollView(
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const ValueKey('team-contract-title'),
                controller: title,
                decoration: InputDecoration(
                  labelText: context.l10n.companyContractTitle,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('team-contract-scope'),
                controller: scope,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: context.l10n.companyScopeDeliverables,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('team-contract-terms'),
                controller: terms,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: context.l10n.companyContractTerms,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              AppText(
                context.l10n.companyparticipantsAndShares,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              for (final item in widget.talent) _participantRow(item),
              const SizedBox(height: 6),
              AppText(context.l10n.companyTotalContractValue(egp(totalMinor))),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const ValueKey('team-contract-deadline'),
                onPressed: () async {
                  final now = DateTime.now();
                  final result = await showDatePicker(
                    context: context,
                    initialDate: deadline ?? now,
                    firstDate: now,
                    lastDate: now.add(const Duration(days: 730)),
                  );
                  if (result != null && mounted) {
                    setState(() => deadline = result);
                  }
                },
                icon: const Icon(Icons.calendar_today),
                label: AppText(
                  deadline == null
                      ? 'Select contract deadline'
                      : MaterialLocalizations.of(
                          context,
                        ).formatMediumDate(deadline!),
                ),
              ),
              const SizedBox(height: 8),
              AppText(
                context.l10n.companytheContractIsADraft,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: AppText(context.l10n.commonCancel),
      ),
      FilledButton(
        key: const ValueKey('team-contract-submit'),
        onPressed: selected.isEmpty || deadline == null
            ? null
            : () {
                if (!form.currentState!.validate()) return;
                final participants = <Map<String, dynamic>>[];
                for (final id in selected) {
                  final amount = parseEgpMinor(amounts[id]?.text ?? '');
                  if (amount == null) return;
                  final item = widget.talent.firstWhere(
                    (candidate) => _map(candidate['user'])?['id'] == id,
                  );
                  final profile = _map(item['profile']) ?? const {};
                  participants.add({
                    'userId': id,
                    'roleTitle': profile['headline'] as String? ?? '',
                    'amountMinor': amount,
                  });
                }
                Navigator.pop(context, <String, dynamic>{
                  'title': title.text.trim(),
                  'scope': scope.text.trim(),
                  'terms': terms.text.trim(),
                  'deadline': deadline!.toUtc().toIso8601String(),
                  'participants': participants,
                });
              },
        child: AppText(context.l10n.companycreateContract),
      ),
    ],
  );

  Widget _participantRow(Map<String, dynamic> item) {
    final person = _map(item['user']) ?? const {};
    final profile = _map(item['profile']) ?? const {};
    final id = person['id'] as String? ?? '';
    if (id.isEmpty) return const SizedBox.shrink();
    final name = person['name'] as String? ?? context.l10n.enumFreelancer;
    return Column(
      key: ValueKey('team-contract-participant-row-$id'),
      children: [
        CheckboxListTile(
          key: ValueKey('team-contract-participant-$id'),
          contentPadding: EdgeInsets.zero,
          value: selected.contains(id),
          onChanged: (value) => setState(() {
            if (value == true) {
              selected.add(id);
            } else {
              selected.remove(id);
            }
          }),
          title: AppText(name),
          subtitle: AppText(
            profile['headline'] as String? ?? context.l10n.commonCreative,
          ),
        ),
        if (selected.contains(id))
          Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 8),
            child: TextFormField(
              key: ValueKey('team-contract-amount-$id'),
              controller: amounts[id],
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: context.l10n.companyShareEgp,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              validator: (value) => parseEgpMinor(value ?? '') == null
                  ? 'Enter a valid positive amount'
                  : null,
            ),
          ),
      ],
    );
  }
}
