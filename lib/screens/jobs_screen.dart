import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/account_store.dart';
import '../data/api_client.dart';
import '../widgets/common.dart';
import 'jobs/application_sheet.dart';
import 'jobs/job_card.dart';
import 'jobs/job_details_sheet.dart';
import 'jobs/job_filters_sheet.dart';
import 'jobs/saved_opportunities_sheet.dart';
import 'opportunity_form.dart';
import 'opportunity_manage_screen.dart';

class JobsPage extends StatefulWidget {
  const JobsPage({super.key, this.search = '', this.initialProjects = false});

  final String search;
  final bool initialProjects;

  @override
  State<JobsPage> createState() => _JobsPageState();
}

enum _OpportunityScope { browse, manage }

class _JobsPageState extends State<JobsPage> {
  late final TextEditingController searchController;
  Timer? _debounce;
  _OpportunityScope _scope = _OpportunityScope.browse;
  late bool _projectsOnly = widget.initialProjects;
  String _selectedMode = 'All';
  List<Map<String, dynamic>> _items = const [];
  String? _nextCursor;
  bool _loading = true;
  String? _error;
  int _loadGeneration = 0;

  bool get _canManage =>
      AccountStore.instance.accountRole != AccountRole.freelancer;

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController(text: widget.search);
    _loadBrowse();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    searchController.dispose();
    super.dispose();
  }

  String? get _workModeParam => switch (_selectedMode) {
    'Remote' => 'remote',
    'On-site' => 'onsite',
    'Hybrid' => 'hybrid',
    _ => null,
  };

  Future<void> _loadBrowse({bool refresh = true}) async {
    final generation = ++_loadGeneration;
    final projects = _projectsOnly;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final cursor = refresh ? null : _nextCursor;
      final query = searchController.text.trim();
      final data = projects
          ? await ApiClient.instance.projects(
              q: query,
              workMode: _workModeParam,
              cursor: cursor,
            )
          : await ApiClient.instance.jobs(
              q: query,
              workMode: _workModeParam,
              cursor: cursor,
            );
      final page = (data['items'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>();
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _items = refresh ? page : [..._items, ...page];
        _nextCursor = data['nextCursor'] as String?;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _error = projects
            ? context.l10n.noticeCouldNotLoadProjects
            : context.l10n.noticeCouldNotLoadJobs;
        _loading = false;
      });
    }
  }

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _loadBrowse);
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: AppText(message)));
  }

  void _replaceItem(String id, Map<String, dynamic> updated) {
    final index = _items.indexWhere((item) => item['id'] == id);
    if (index < 0) return;
    setState(() => _items[index].addAll(updated));
  }

  Map<String, dynamic> _viewerOf(Map<String, dynamic> item) =>
      (item['viewer'] as Map<String, dynamic>?) ?? const {};

  Future<bool> _toggleSave(
    Map<String, dynamic> item, {
    required VoidCallback refreshSheet,
  }) async {
    try {
      final saved = _projectsOnly
          ? await ApiClient.instance.toggleProjectSave(item['id'] as String)
          : await ApiClient.instance.toggleJobSave(item['id'] as String);
      final value = saved['saved'] as bool? ?? false;
      _replaceItem(item['id'] as String, {
        'viewer': {..._viewerOf(item), 'saved': value},
      });
      refreshSheet();
      _snack(value ? 'Saved' : 'Removed from saved');
      return value;
    } on ApiException catch (error) {
      _snack(error.message);
    } catch (_) {
      _snack('Could not reach the server.');
    }
    return false;
  }

  Future<void> _toggleInterest(
    Map<String, dynamic> item, {
    required VoidCallback refreshSheet,
  }) async {
    try {
      final result = await ApiClient.instance.toggleProjectInterest(
        item['id'] as String,
      );
      final interested = result['interested'] as bool? ?? false;
      _replaceItem(item['id'] as String, {
        'interested': interested,
        'interestCount':
            ((item['interestCount'] as int? ?? 0) + (interested ? 1 : -1))
                .clamp(0, 1 << 30),
      });
      refreshSheet();
    } on ApiException catch (error) {
      _snack(error.message);
    } catch (_) {
      _snack('Could not reach the server.');
    }
  }

  Future<void> _applyJob(
    Map<String, dynamic> item, {
    required VoidCallback refreshSheet,
  }) async {
    final note = await _promptText(
      title: context.l10n.jobsApplyForThisJob,
      message: context.l10n.jobsApplyConfirm(item['title'] as String? ?? ''),
      hint: context.l10n.workspaceHirerNoteOptional,
      action: 'Send application',
      required: false,
    );
    if (note == null) return;
    try {
      final result = await ApiClient.instance.applyToJob(
        item['id'] as String,
        note: note,
      );
      _replaceItem(item['id'] as String, {
        'viewer': {
          ..._viewerOf(item),
          'applied': true,
          'applicationStatus': result['status'] ?? 'applied',
        },
      });
      refreshSheet();
      if (mounted) _snack(context.l10n.jobsApplicationSubmitted);
    } on ApiException catch (error) {
      _snack(error.message);
    } catch (_) {
      _snack('Could not reach the server.');
    }
  }

  Future<void> _applyProject(
    Map<String, dynamic> item, {
    required VoidCallback refreshSheet,
  }) async {
    final proposal = await _promptText(
      title: context.l10n.jobsSubmitProposal,
      message:
          '${context.l10n.jobsTellApproach(item['ownerName'] as String? ?? context.l10n.hiringTheOwner, item['title'] as String? ?? context.l10n.jobsJobLabel)}.',
      hint: 'Your proposal',
      action: 'Send proposal',
      required: true,
    );
    if (proposal == null) return;
    try {
      final result = await ApiClient.instance.applyToProject(
        item['id'] as String,
        proposal: proposal,
      );
      _replaceItem(item['id'] as String, {
        'viewer': {
          ..._viewerOf(item),
          'applied': true,
          'applicationStatus': result['status'] ?? 'pending',
        },
      });
      refreshSheet();
      if (mounted) _snack(context.l10n.jobsProposalSent);
    } on ApiException catch (error) {
      _snack(error.message);
    } catch (_) {
      _snack('Could not reach the server.');
    }
  }

  Future<void> _withdraw(
    Map<String, dynamic> item, {
    required VoidCallback refreshSheet,
  }) async {
    try {
      final result = _projectsOnly
          ? await ApiClient.instance.withdrawProjectApplication(
              item['id'] as String,
            )
          : await ApiClient.instance.withdrawJobApplication(
              item['id'] as String,
            );
      _replaceItem(item['id'] as String, {
        'viewer': {
          ..._viewerOf(item),
          'applicationStatus': result['status'] ?? 'withdrawn',
        },
      });
      refreshSheet();
      if (mounted) _snack(context.l10n.jobsApplicationWithdrawn);
    } on ApiException catch (error) {
      _snack(error.message);
    } catch (_) {
      _snack('Could not reach the server.');
    }
  }

  Future<String?> _promptText({
    required String title,
    required String message,
    required String hint,
    required String action,
    required bool required,
  }) => showDialog<String>(
    context: context,
    builder: (_) => ApplicationPromptDialog(
      title: title,
      message: message,
      hint: hint,
      action: action,
      required: required,
    ),
  );

  void _showDetails(Map<String, dynamic> item) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => JobDetailsSheet(
        item: item,
        project: _projectsOnly,
        onToggleSave: (refresh) => _toggleSave(item, refreshSheet: refresh),
        onToggleInterest: (refresh) =>
            _toggleInterest(item, refreshSheet: refresh),
        onApplyJob: (refresh) => _applyJob(item, refreshSheet: refresh),
        onApplyProject: (refresh) => _applyProject(item, refreshSheet: refresh),
        onWithdraw: (refresh) => _withdraw(item, refreshSheet: refresh),
      ),
    );
  }

  Future<void> _showSaved() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const SavedOpportunitiesSheet(),
  );

  Future<void> _showApplications() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const ApplicationsSheet(),
  );

  Future<void> _showFilters() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => JobFiltersSheet(initialMode: _selectedMode),
    );
    if (result != null && result != _selectedMode) {
      setState(() => _selectedMode = result);
      _loadBrowse();
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AccountStore.instance,
    builder: (context, _) => SliverPageFrame(
      slivers: [
        SliverToBoxAdapter(child: _header(context)),
        if (_scope == _OpportunityScope.manage)
          SliverToBoxAdapter(
            child: OpportunityManageView(initialProjects: _projectsOnly),
          )
        else ...[
          SliverToBoxAdapter(child: _browseControls(context)),
          if (_loading && _items.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              ),
            )
          else if (_error != null)
            SliverToBoxAdapter(
              child: Column(
                children: [
                  AppText(_error!),
                  TextButton(
                    onPressed: _loadBrowse,
                    child: AppText(context.l10n.commonRetry),
                  ),
                ],
              ),
            )
          else if (_items.isEmpty)
            SliverToBoxAdapter(child: _emptyState(context))
          else
            SliverList.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: JobCard(
                    key: ValueKey('$_projectsOnly:${item['id']}'),
                    item: item,
                    project: _projectsOnly,
                    isSaved: _viewerOf(item)['saved'] == true,
                    onTap: () => _showDetails(item),
                    onBookmark: () => _toggleSave(item, refreshSheet: () {}),
                  ),
                );
              },
            ),
          if (_nextCursor != null && !_loading)
            SliverToBoxAdapter(
              child: Center(
                child: TextButton(
                  key: const ValueKey('load-more'),
                  onPressed: () => _loadBrowse(refresh: false),
                  child: AppText(context.l10n.feedloadMore),
                ),
              ),
            ),
          if (_loading && _items.isNotEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 20)),
      ],
    ),
  );

  Widget _header(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AppText(
        context.l10n.jobsfindYourNextOpportunity,
        style: TextStyle(
          fontSize: 28,
          color: Theme.of(context).brightness == Brightness.dark
              ? canvas
              : navy,
          fontWeight: FontWeight.w800,
          fontFamily: displayFont,
          fontFamilyFallback: const ['Roboto', 'Arial'],
        ),
      ),
      const SizedBox(height: 7),
      AppText(
        context.l10n.jobscuratedRolesWhereYourIdeas,
        style: TextStyle(
          color: Theme.of(context).brightness == Brightness.dark
              ? orange
              : Colors.black54,
        ),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          if (_canManage)
            Flexible(
              child: OpportunityPostingButton(initialProject: _projectsOnly),
            ),
          const Spacer(),
          IconButton(
            key: const ValueKey('my-applications'),
            tooltip: context.l10n.jobsmyApplications,
            onPressed: _showApplications,
            icon: const Icon(Icons.send_outlined),
          ),
          IconButton(
            key: const ValueKey('saved-opportunities'),
            tooltip: context.l10n.jobssavedOpportunities,
            onPressed: _showSaved,
            icon: const Icon(Icons.bookmarks_outlined),
          ),
        ],
      ),
      if (_canManage) ...[
        const SizedBox(height: 12),
        SegmentedButton<_OpportunityScope>(
          segments: [
            ButtonSegment(
              value: _OpportunityScope.browse,
              label: AppText(context.l10n.jobsbrowse),
              icon: const Icon(Icons.search),
            ),
            ButtonSegment(
              value: _OpportunityScope.manage,
              label: AppText(context.l10n.jobsmanage),
              icon: const Icon(Icons.work_outline),
            ),
          ],
          selected: {_scope},
          onSelectionChanged: (values) => setState(() => _scope = values.first),
        ),
      ],
      const SizedBox(height: 16),
    ],
  );

  Widget _browseControls(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SegmentedButton<bool>(
        segments: [
          ButtonSegment(
            value: false,
            label: AppText(context.l10n.jobsjobVacancies),
          ),
          ButtonSegment(
            value: true,
            label: AppText(context.l10n.jobsfreelanceProjects),
          ),
        ],
        selected: {_projectsOnly},
        onSelectionChanged: (values) {
          setState(() => _projectsOnly = values.first);
          _loadBrowse();
        },
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 46,
              child: GlassSurface(
                radius: 12,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Icon(
                      Icons.search,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? sky
                          : Colors.black45,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: TextField(
                        controller: searchController,
                        onChanged: _onSearchChanged,
                        decoration: InputDecoration(
                          hintText: context.l10n.jobsSearchHint,
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    if (searchController.text.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          searchController.clear();
                          _loadBrowse();
                        },
                        child: Icon(
                          Icons.close,
                          size: 19,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? sky
                              : Colors.black45,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          OutlinedButton.icon(
            onPressed: _showFilters,
            icon: const Icon(Icons.tune, size: 18),
            label: AppText(context.l10n.jobsfilters),
          ),
        ],
      ),
      if (_selectedMode != 'All') ...[
        const SizedBox(height: 10),
        Chip(
          label: AppText(_selectedMode),
          deleteIcon: const Icon(Icons.close, size: 16),
          onDeleted: () {
            setState(() => _selectedMode = 'All');
            _loadBrowse();
          },
        ),
      ],
      const SizedBox(height: 20),
    ],
  );

  Widget _emptyState(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 30),
    child: Center(
      child: Column(
        children: [
          Icon(
            Icons.search_off,
            size: 42,
            color: Theme.of(context).brightness == Brightness.dark
                ? sky
                : Colors.black26,
          ),
          const SizedBox(height: 10),
          AppText(
            context.l10n.jobsnoOpportunitiesFound,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          AppText(context.l10n.jobstryChangingYourSearchOr),
        ],
      ),
    ),
  );
}
