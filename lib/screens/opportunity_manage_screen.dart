import 'package:material_ui/material_ui.dart';

import '../data/api_client.dart';
import '../data/payment_data.dart';
import '../l10n/enum_labels.dart';
import '../widgets/common.dart';
import 'opportunity_form.dart';
import 'payments_screen.dart';

/// Hirer/company management surface for the opportunities they published.
class OpportunityManagePage extends StatelessWidget {
  const OpportunityManagePage({super.key, this.initialProjects = false});

  final bool initialProjects;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    body: SafeArea(
      bottom: false,
      child: PageFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextButton.icon(
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(Icons.arrow_back),
              label: AppText(context.l10n.workspaceback),
            ),
            const SizedBox(height: 4),
            AppText(
              context.l10n.hiringhiringProjects,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            OpportunityManageView(initialProjects: initialProjects),
          ],
        ),
      ),
    ),
  );
}

class OpportunityManageView extends StatefulWidget {
  const OpportunityManageView({super.key, this.initialProjects = false});

  final bool initialProjects;

  @override
  State<OpportunityManageView> createState() => _OpportunityManageViewState();
}

class _OpportunityManageViewState extends State<OpportunityManageView> {
  late bool _projectsOnly = widget.initialProjects;
  List<Map<String, dynamic>> _items = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = _projectsOnly
          ? await ApiClient.instance.myProjects()
          : await ApiClient.instance.myJobs();
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = context.l10n.noticeCouldNotLoadYourOpportunities;
        _loading = false;
      });
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: AppText(message)));
  }

  Future<void> _edit(Map<String, dynamic> item) async {
    final updated = await showOpportunityForm(
      context,
      initialProject: _projectsOnly,
      existing: item,
    );
    if (updated != null && mounted) _load();
  }

  Future<void> _toggleStatus(Map<String, dynamic> item) async {
    final id = item['id'] as String;
    final closing = item['status'] == 'open';
    try {
      final updated = _projectsOnly
          ? await ApiClient.instance.updateProject(id, {
              'status': closing ? 'closed' : 'open',
            })
          : await ApiClient.instance.updateJob(id, {
              'status': closing ? 'closed' : 'open',
            });
      if (!mounted) return;
      setState(() {
        final index = _items.indexWhere((entry) => entry['id'] == id);
        if (index >= 0) _items[index] = updated;
      });
      _snack(closing ? 'Opportunity closed' : 'Opportunity reopened');
    } on ApiException catch (error) {
      if (mounted) _snack(error.message);
    } catch (_) {
      if (mounted) _snack('Could not reach the server.');
    }
  }

  Future<void> _delete(Map<String, dynamic> item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: AppText(context.l10n.workspacedeleteThisOpportunity),
        content: AppText(item['title'] as String? ?? ''),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: AppText(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: AppText(context.l10n.workspacedelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      if (_projectsOnly) {
        await ApiClient.instance.deleteProject(item['id'] as String);
      } else {
        await ApiClient.instance.deleteJob(item['id'] as String);
      }
      if (!mounted) return;
      setState(
        () => _items = [
          for (final entry in _items)
            if (entry['id'] != item['id']) entry,
        ],
      );
      _snack('Opportunity deleted');
    } on ApiException catch (error) {
      if (mounted) _snack(error.message);
    } catch (_) {
      if (mounted) _snack('Could not reach the server.');
    }
  }

  Future<void> _applications(Map<String, dynamic> item) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ApplicationsSheet(
        project: _projectsOnly,
        listingId: item['id'] as String,
        title: item['title'] as String? ?? 'Applications',
      ),
    );
  }

  Future<void> _sponsor(Map<String, dynamic> item) async {
    final result = await startJobSponsorship(context, item);
    if (result != null && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(
              value: false,
              label: AppText(context.l10n.workspacemyJobs),
            ),
            ButtonSegment(
              value: true,
              label: AppText(context.l10n.workspacemyProjects),
            ),
          ],
          selected: {_projectsOnly},
          onSelectionChanged: (values) {
            setState(() => _projectsOnly = values.first);
            _load();
          },
        ),
        const SizedBox(height: 16),
        if (_loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_error != null)
          Column(
            children: [
              AppText(_error!),
              TextButton(
                onPressed: _load,
                child: AppText(context.l10n.commonRetry),
              ),
            ],
          )
        else if (_items.isEmpty)
          CardBox(
            child: AppText(
              _projectsOnly
                  ? context.l10n.workspaceNoPublishedProjects
                  : context.l10n.workspaceNoPublishedJobs,
            ),
          )
        else
          for (final item in _items)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CardBox(
                key: ValueKey('manage-${item['id']}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: AppText(
                            item['title'] as String? ?? '',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: dark ? canvas : navy,
                            ),
                          ),
                        ),
                        Chip(
                          label: AppText(
                            localizedEnumLabel(
                              context,
                              item['status'] ?? 'open',
                            ),
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    AppText(
                      [
                        item['category'] as String? ??
                            item['specialty'] as String? ??
                            '',
                        egp(item['compensationMinor'] as int? ?? 0),
                        if (item['deadline'] != null)
                          context.l10n.jobsDeadlineShort(
                            MaterialLocalizations.of(context).formatMediumDate(
                              DateTime.parse(item['deadline'] as String),
                            ),
                          ),
                      ].where((value) => value.isNotEmpty).join(' · '),
                      style: TextStyle(
                        fontSize: 12,
                        color: dark ? orange : Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (!_projectsOnly &&
                        sponsoredLabel(context, item) != null) ...[
                      Row(
                        children: [
                          Icon(
                            item['sponsored'] == true
                                ? Icons.campaign
                                : Icons.campaign_outlined,
                            size: 18,
                            color: item['sponsored'] == true ? sky : orange,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: AppText(
                              sponsoredLabel(context, item)!,
                              style: TextStyle(
                                fontSize: 12,
                                color: item['sponsored'] == true ? sky : orange,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (!_projectsOnly && item['status'] == 'open')
                          OutlinedButton.icon(
                            key: ValueKey('sponsor-${item['id']}'),
                            onPressed: () => _sponsor(item),
                            icon: const Icon(Icons.campaign_outlined, size: 18),
                            label: AppText(
                              item['sponsored'] == true
                                  ? 'Extend sponsorship'
                                  : 'Sponsor',
                            ),
                          ),
                        OutlinedButton.icon(
                          onPressed: () => _edit(item),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: AppText(context.l10n.workspaceedit),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _applications(item),
                          icon: const Icon(Icons.people_outline, size: 18),
                          label: AppText(context.l10n.workspaceapplications),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _toggleStatus(item),
                          icon: Icon(
                            item['status'] == 'open'
                                ? Icons.pause_circle_outline
                                : Icons.play_circle_outline,
                            size: 18,
                          ),
                          label: AppText(
                            item['status'] == 'open' ? 'Close' : 'Reopen',
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => _delete(item),
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: AppText(context.l10n.workspacedelete),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

class _ApplicationsSheet extends StatefulWidget {
  const _ApplicationsSheet({
    required this.project,
    required this.listingId,
    required this.title,
  });

  final bool project;
  final String listingId;
  final String title;

  @override
  State<_ApplicationsSheet> createState() => _ApplicationsSheetState();
}

class _ApplicationsSheetState extends State<_ApplicationsSheet> {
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
      final items = widget.project
          ? await ApiClient.instance.projectApplications(widget.listingId)
          : await ApiClient.instance.jobApplications(widget.listingId);
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = context.l10n.noticeCouldNotLoadApplications;
        _loading = false;
      });
    }
  }

  Future<void> _setStatus(
    Map<String, dynamic> application,
    String status,
  ) async {
    try {
      final updated = widget.project
          ? await ApiClient.instance.updateProjectApplication(
              widget.listingId,
              application['id'] as String,
              status,
            )
          : await ApiClient.instance.updateJobApplication(
              widget.listingId,
              application['id'] as String,
              status,
            );
      if (!mounted) return;
      setState(() {
        final index = _items.indexWhere(
          (entry) => entry['id'] == application['id'],
        );
        if (index >= 0) _items[index] = {..._items[index], ...updated};
      });
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: AppText(error.message)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: AppText(context.l10n.serverUnreachable)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return GlassSurface(
      radius: 24,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * .8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: AppText(
                      context.l10n.companyApplicationsTitle(widget.title),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: dark ? canvas : navy,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_error != null)
                AppText(_error!)
              else if (_items.isEmpty)
                AppText(context.l10n.emptyNoApplications)
              else
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        for (final application in _items)
                          _ApplicationTile(
                            application: application,
                            project: widget.project,
                            onStatus: (status) =>
                                _setStatus(application, status),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ApplicationTile extends StatelessWidget {
  const _ApplicationTile({
    required this.application,
    required this.project,
    required this.onStatus,
  });

  final Map<String, dynamic> application;
  final bool project;
  final ValueChanged<String> onStatus;

  @override
  Widget build(BuildContext context) {
    final applicant =
        application['applicant'] as Map<String, dynamic>? ?? const {};
    final status = application['status'] as String? ?? 'pending';
    final message = application[project ? 'proposal' : 'note'] as String? ?? '';
    return CardBox(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  applicant['name'] as String? ?? context.l10n.commonApplicant,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Chip(
                label: AppText(localizedEnumLabel(context, status)),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          AppText(
            [
              applicant['headline'] as String? ?? '',
              applicant['email'] as String? ?? '',
            ].where((value) => value.isNotEmpty).join(' · '),
            style: const TextStyle(fontSize: 12),
          ),
          if (message.isNotEmpty) ...[
            const SizedBox(height: 6),
            AppText(message, style: const TextStyle(height: 1.4)),
          ],
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            children: [
              for (final option in const ['reviewing', 'accepted', 'rejected'])
                TextButton(
                  onPressed: status == option ? null : () => onStatus(option),
                  child: AppText(switch (option) {
                    'reviewing' => context.l10n.commonReview,
                    'accepted' => context.l10n.commonAccept,
                    _ => context.l10n.commonReject,
                  }),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
