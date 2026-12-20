import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/account_store.dart';
import '../data/api_client.dart';
import '../data/payment_data.dart';
import '../widgets/common.dart';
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

  static const _employmentLabels = {
    'full_time': 'Full time',
    'part_time': 'Part time',
    'freelance': 'Freelance',
    'contract': 'Contract',
  };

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
        _error = projects ? 'Could not load projects.' : 'Could not load jobs.';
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
      title: 'Apply for this job?',
      message: 'You are about to apply for ${item['title']}.',
      hint: 'Add a note for the hirer (optional)',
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
      _snack('Application submitted.');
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
      title: 'Submit a proposal',
      message:
          'Tell ${item['ownerName'] ?? 'the owner'} how you would approach ${item['title']}.',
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
      _snack('Proposal sent.');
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
      _snack('Application withdrawn.');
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
    builder: (_) => _TextPromptDialog(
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
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          final dark = Theme.of(context).brightness == Brightness.dark;
          final viewer = _viewerOf(item);
          final saved = viewer['saved'] == true;
          final applied = viewer['applied'] == true;
          final status = viewer['applicationStatus'] as String?;
          final withdrawn = status == 'withdrawn';
          final canApply = AccountStore.instance.canApplyForOpportunities;
          final skills = (item['skills'] as List<dynamic>? ?? const [])
              .cast<String>();
          return GlassSurface(
            radius: 24,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                24,
                24,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(
                                item['title'] as String? ?? '',
                                style: TextStyle(
                                  fontSize: 19,
                                  color: dark ? canvas : navy,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: displayFont,
                                ),
                              ),
                              const SizedBox(height: 4),
                              AppText(
                                _projectsOnly
                                    ? (item['ownerName'] as String? ?? 'Hirer')
                                    : (item['companyName'] as String? ?? ''),
                                style: TextStyle(
                                  color: dark ? orange : Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          key: const ValueKey('details-save'),
                          tooltip: saved ? 'Remove from saved' : 'Save',
                          onPressed: () async {
                            await _toggleSave(
                              item,
                              refreshSheet: () => setSheetState(() {}),
                            );
                          },
                          icon: Icon(
                            saved ? Icons.bookmark : Icons.bookmark_border,
                            color: saved ? navy : Colors.black45,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 10),
                    AppText(
                      _projectsOnly ? 'Project Information' : 'Job Information',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: dark ? canvas : navy,
                      ),
                    ),
                    const SizedBox(height: 14),
                    if ((item['location'] as String? ?? '').isNotEmpty)
                      _detailRow(Icons.location_on_outlined, item['location']),
                    if (!_projectsOnly)
                      _detailRow(
                        Icons.work_outline,
                        _employmentLabels[item['employmentType']] ??
                            (item['employmentType'] as String? ?? ''),
                      ),
                    _detailRow(
                      Icons.star_outline,
                      (item['salaryText'] as String? ?? '').isNotEmpty
                          ? item['salaryText'] as String
                          : egp(item['compensationMinor'] as int? ?? 0),
                    ),
                    if (item['deadline'] != null)
                      _detailRow(
                        Icons.calendar_month,
                        'Deadline: ${DateFormat.yMMMd().format(DateTime.parse(item['deadline'] as String))}',
                      ),
                    if (!_projectsOnly && sponsoredLabel(item) != null)
                      _detailRow(
                        Icons.campaign_outlined,
                        sponsoredLabel(item)!,
                      ),
                    if (_projectsOnly)
                      _detailRow(
                        Icons.people_outline,
                        '${item['interestCount'] ?? 0} interested',
                      ),
                    const SizedBox(height: 18),
                    if ((item['description'] as String? ?? '').isNotEmpty) ...[
                      AppText(
                        'About this opportunity',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: dark ? canvas : navy,
                        ),
                      ),
                      const SizedBox(height: 8),
                      AppText(
                        item['description'] as String,
                        style: TextStyle(
                          color: dark ? orange : Colors.black54,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (skills.isNotEmpty)
                      _detailRow(
                        Icons.checklist,
                        'Required skills: ${skills.join(', ')}',
                      ),
                    if ((item['deliverables'] as String? ?? '').isNotEmpty)
                      _detailRow(
                        Icons.assignment_outlined,
                        'Deliverables: ${item['deliverables']}',
                      ),
                    if ((item['experience'] as String? ?? '').isNotEmpty)
                      _detailRow(
                        Icons.workspace_premium_outlined,
                        'Experience: ${item['experience']}',
                      ),
                    if ((item['requirements'] as String? ?? '').isNotEmpty)
                      _detailRow(Icons.info_outline, item['requirements']),
                    const SizedBox(height: 20),
                    if (applied)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: dark
                              ? const Color(0xff243b57)
                              : const Color(0xffedf3fa),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppText(
                              'Application status: ${status ?? 'applied'}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (!withdrawn) ...[
                              const SizedBox(height: 8),
                              OutlinedButton(
                                key: const ValueKey('withdraw-application'),
                                onPressed: () async {
                                  await _withdraw(
                                    item,
                                    refreshSheet: () => setSheetState(() {}),
                                  );
                                },
                                child: const AppText('Withdraw application'),
                              ),
                            ],
                          ],
                        ),
                      )
                    else ...[
                      if (!canApply)
                        Row(
                          children: [
                            const Icon(
                              Icons.lock_outline,
                              size: 20,
                              color: orange,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: AppText(
                                AccountStore
                                    .instance
                                    .applicationRestrictionMessage,
                                style: const TextStyle(color: orange),
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 10),
                      if (_projectsOnly)
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                key: const ValueKey('details-interest'),
                                onPressed: !canApply
                                    ? null
                                    : () => _toggleInterest(
                                        item,
                                        refreshSheet: () =>
                                            setSheetState(() {}),
                                      ),
                                child: AppText(
                                  item['interested'] == true
                                      ? 'Interested ✓'
                                      : 'I am interested',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                key: const ValueKey('apply-now'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: navy,
                                  foregroundColor: dark ? canvas : Colors.white,
                                ),
                                onPressed: !canApply
                                    ? null
                                    : () => _applyProject(
                                        item,
                                        refreshSheet: () =>
                                            setSheetState(() {}),
                                      ),
                                child: const AppText('Apply Now'),
                              ),
                            ),
                          ],
                        )
                      else
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            key: const ValueKey('apply-now'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: navy,
                              foregroundColor: dark ? canvas : Colors.white,
                            ),
                            onPressed: !canApply
                                ? null
                                : () => _applyJob(
                                    item,
                                    refreshSheet: () => setSheetState(() {}),
                                  ),
                            child: const AppText('Apply Now'),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _detailRow(IconData icon, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: Theme.of(context).brightness == Brightness.dark ? sky : navy,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AppText(
              value,
              style: TextStyle(
                color: Theme.of(context).brightness == Brightness.dark
                    ? orange
                    : Colors.black54,
              ),
            ),
          ),
        ],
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
    builder: (_) => const _SavedOpportunitiesSheet(),
  );

  Future<void> _showApplications() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _ApplicationsSheet(),
  );

  Future<void> _showFilters() async {
    String tempMode = _selectedMode;
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => GlassSurface(
          radius: 24,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const AppText(
                      'Filter',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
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
                const SizedBox(height: 12),
                const AppText(
                  'Work Mode',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 9,
                  runSpacing: 9,
                  children: ['All', 'Remote', 'On-site', 'Hybrid'].map((mode) {
                    final selected = tempMode == mode;
                    return ChoiceChip(
                      label: AppText(mode),
                      selected: selected,
                      onSelected: (_) => setModalState(() => tempMode = mode),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context, 'All'),
                        child: const AppText('Reset'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context, tempMode),
                        child: const AppText('Apply Filters'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
    if (result != null && result != _selectedMode) {
      setState(() => _selectedMode = result);
      _loadBrowse();
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AccountStore.instance,
    builder: (context, _) => PageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            'Find your next opportunity',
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
            'Curated roles where your ideas can make a difference.',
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
                  child: OpportunityPostingButton(
                    initialProject: _projectsOnly,
                  ),
                ),
              const Spacer(),
              IconButton(
                key: const ValueKey('my-applications'),
                tooltip: 'My applications',
                onPressed: _showApplications,
                icon: const Icon(Icons.send_outlined),
              ),
              IconButton(
                key: const ValueKey('saved-opportunities'),
                tooltip: 'Saved opportunities',
                onPressed: _showSaved,
                icon: const Icon(Icons.bookmarks_outlined),
              ),
            ],
          ),
          if (_canManage) ...[
            const SizedBox(height: 12),
            SegmentedButton<_OpportunityScope>(
              segments: const [
                ButtonSegment(
                  value: _OpportunityScope.browse,
                  label: AppText('Browse'),
                  icon: Icon(Icons.search),
                ),
                ButtonSegment(
                  value: _OpportunityScope.manage,
                  label: AppText('Manage'),
                  icon: Icon(Icons.work_outline),
                ),
              ],
              selected: {_scope},
              onSelectionChanged: (values) =>
                  setState(() => _scope = values.first),
            ),
          ],
          const SizedBox(height: 16),
          if (_scope == _OpportunityScope.manage)
            OpportunityManageView(initialProjects: _projectsOnly)
          else ...[
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: AppText('Job vacancies')),
                ButtonSegment(
                  value: true,
                  label: AppText('Freelance projects'),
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
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? sky
                                : Colors.black45,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: TextField(
                              controller: searchController,
                              onChanged: _onSearchChanged,
                              decoration: InputDecoration(
                                hintText: appString(
                                  context,
                                  'Title, skill, or company',
                                ),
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
                                color:
                                    Theme.of(context).brightness ==
                                        Brightness.dark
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
                  label: const AppText('Filters'),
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
            if (_loading && _items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Column(
                children: [
                  AppText(_error!),
                  TextButton(
                    onPressed: _loadBrowse,
                    child: const AppText('Retry'),
                  ),
                ],
              )
            else if (_items.isEmpty)
              Padding(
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
                      const AppText(
                        'No opportunities found',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const AppText('Try changing your search or filters.'),
                    ],
                  ),
                ),
              )
            else
              for (final item in _items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: JobCard(
                    key: ValueKey('$_projectsOnly:${item['id']}'),
                    item: item,
                    project: _projectsOnly,
                    isSaved: _viewerOf(item)['saved'] == true,
                    onTap: () => _showDetails(item),
                    onBookmark: () => _toggleSave(item, refreshSheet: () {}),
                  ),
                ),
            if (_nextCursor != null && !_loading)
              Center(
                child: TextButton(
                  key: const ValueKey('load-more'),
                  onPressed: () => _loadBrowse(refresh: false),
                  child: const AppText('Load more'),
                ),
              ),
            if (_loading && _items.isNotEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
          const SizedBox(height: 20),
        ],
      ),
    ),
  );
}

class JobCard extends StatelessWidget {
  const JobCard({
    super.key,
    required this.item,
    required this.project,
    required this.isSaved,
    required this.onTap,
    required this.onBookmark,
  });

  final Map<String, dynamic> item;
  final bool project;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onBookmark;

  String get _title => item['title'] as String? ?? '';
  String get _subtitle => project
      ? (item['ownerName'] as String? ?? 'Hirer')
      : (item['companyName'] as String? ?? '');
  String get _location => item['location'] as String? ?? '';
  String get _price => (item['salaryText'] as String? ?? '').isNotEmpty
      ? item['salaryText'] as String
      : egp(item['compensationMinor'] as int? ?? 0);
  String get _tag => project
      ? (item['category'] as String? ?? item['specialty'] as String? ?? '')
      : (_employmentTypeLabel(item['employmentType'] as String? ?? ''));
  String get _initials {
    final source = _subtitle.trim();
    final initials = source
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return initials.isEmpty ? 'WF' : initials;
  }

  static String _employmentTypeLabel(String value) => switch (value) {
    'full_time' => 'Full time',
    'part_time' => 'Part time',
    'freelance' => 'Freelance',
    'contract' => 'Contract',
    _ => value,
  };

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return CardBox(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 49,
                height: 49,
                decoration: BoxDecoration(
                  color: dark
                      ? const Color(0xff243b57)
                      : const Color(0xffedf3fa),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Center(
                  child: AppText(
                    _initials,
                    style: TextStyle(
                      color: dark ? canvas : navy,
                      fontWeight: FontWeight.bold,
                      fontFamily: displayFont,
                      fontFamilyFallback: const ['Roboto', 'Arial'],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      _title,
                      style: TextStyle(
                        fontSize: 16,
                        color: dark ? canvas : navy,
                        fontWeight: FontWeight.bold,
                        fontFamily: displayFont,
                        fontFamilyFallback: const ['Roboto', 'Arial'],
                      ),
                    ),
                    const SizedBox(height: 3),
                    AppText(
                      '$_subtitle${_location.isEmpty ? '' : '  ·  $_location'}',
                      style: TextStyle(
                        color: dark ? orange : Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 11),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: [
                        if (_tag.isNotEmpty) Tag(_tag),
                        Tag(_price),
                        if (!project && item['sponsored'] == true)
                          const Tag('Sponsored'),
                        if (project)
                          Tag('${item['interestCount'] ?? 0} interested'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: onBookmark,
                tooltip: appString(
                  context,
                  isSaved ? 'Remove from saved' : 'Save job',
                ),
                icon: Icon(
                  isSaved ? Icons.bookmark : Icons.bookmark_border,
                  color: isSaved ? navy : Colors.black45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TextPromptDialog extends StatefulWidget {
  const _TextPromptDialog({
    required this.title,
    required this.message,
    required this.hint,
    required this.action,
    required this.required,
  });

  final String title, message, hint, action;
  final bool required;

  @override
  State<_TextPromptDialog> createState() => _TextPromptDialogState();
}

class _TextPromptDialogState extends State<_TextPromptDialog> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: AppText(widget.title),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(widget.message),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('application-message'),
          controller: controller,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: widget.hint,
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const AppText('Cancel'),
      ),
      ElevatedButton(
        onPressed: () {
          final value = controller.text.trim();
          if (widget.required && value.isEmpty) return;
          Navigator.pop(context, value);
        },
        child: AppText(widget.action),
      ),
    ],
  );
}

class _SavedOpportunitiesSheet extends StatefulWidget {
  const _SavedOpportunitiesSheet();

  @override
  State<_SavedOpportunitiesSheet> createState() =>
      _SavedOpportunitiesSheetState();
}

class _SavedOpportunitiesSheetState extends State<_SavedOpportunitiesSheet> {
  List<Map<String, dynamic>> _jobs = const [];
  List<Map<String, dynamic>> _projects = const [];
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
      final results = await Future.wait([
        ApiClient.instance.savedJobs(),
        ApiClient.instance.savedProjects(),
      ]);
      if (!mounted) return;
      setState(() {
        _jobs = results[0];
        _projects = results[1];
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load saved opportunities.';
        _loading = false;
      });
    }
  }

  Future<void> _unsave(
    Map<String, dynamic> item, {
    required bool project,
  }) async {
    final id = item['id'] as String? ?? '';
    try {
      if (project) {
        await ApiClient.instance.toggleProjectSave(id);
      } else {
        await ApiClient.instance.toggleJobSave(id);
      }
      if (!mounted) return;
      setState(() {
        if (project) {
          _projects = [
            for (final entry in _projects)
              if (entry['id'] != id) entry,
          ];
        } else {
          _jobs = [
            for (final entry in _jobs)
              if (entry['id'] != id) entry,
          ];
        }
      });
    } on ApiException catch (error) {
      if (mounted) _showError(error.message);
    } catch (_) {
      if (mounted) _showError('Could not reach the server.');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: AppText(message)));
  }

  void _open(Map<String, dynamic> item, {required bool project}) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => GlassSurface(
        radius: 24,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                item['title'] as String? ?? 'Untitled',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              AppText(
                [
                  project
                      ? item['ownerName'] as String? ?? ''
                      : item['companyName'] as String? ?? '',
                  item['location'] as String? ?? '',
                ].where((value) => value.isNotEmpty).join(' · '),
              ),
              if ((item['description'] as String? ?? '').isNotEmpty) ...[
                const SizedBox(height: 12),
                AppText(
                  item['description'] as String,
                  style: const TextStyle(height: 1.5),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () async {
                      await _unsave(item, project: project);
                      if (sheetContext.mounted) Navigator.pop(sheetContext);
                    },
                    child: const AppText('Remove from saved'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    child: const AppText('Close'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => GlassSurface(
    radius: 24,
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * .75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: AppText(
                    'Saved opportunities',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              AppText(_error!)
            else
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppText(
                        'Saved jobs',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (_jobs.isEmpty) const AppText('No saved jobs.'),
                      for (final job in _jobs)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: AppText(job['title'] as String? ?? ''),
                          subtitle: AppText(
                            job['companyName'] as String? ?? '',
                          ),
                          trailing: IconButton(
                            tooltip: 'Remove from saved',
                            icon: const Icon(Icons.bookmark),
                            onPressed: () => _unsave(job, project: false),
                          ),
                          onTap: () => _open(job, project: false),
                        ),
                      const Divider(height: 24),
                      const AppText(
                        'Saved projects',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (_projects.isEmpty)
                        const AppText('No saved projects.'),
                      for (final project in _projects)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: AppText(project['title'] as String? ?? ''),
                          subtitle: AppText(
                            project['ownerName'] as String? ?? '',
                          ),
                          trailing: IconButton(
                            tooltip: 'Remove from saved',
                            icon: const Icon(Icons.bookmark),
                            onPressed: () => _unsave(project, project: true),
                          ),
                          onTap: () => _open(project, project: true),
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

class _ApplicationsSheet extends StatefulWidget {
  const _ApplicationsSheet();

  @override
  State<_ApplicationsSheet> createState() => _ApplicationsSheetState();
}

class _ApplicationsSheetState extends State<_ApplicationsSheet> {
  List<Map<String, dynamic>> _jobs = const [];
  List<Map<String, dynamic>> _projects = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        ApiClient.instance.myJobApplications(),
        ApiClient.instance.myProjectApplications(),
      ]);
      if (!mounted) return;
      setState(() {
        _jobs = results[0];
        _projects = results[1];
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load your applications.';
        _loading = false;
      });
    }
  }

  Future<void> _withdraw(
    Map<String, dynamic> item, {
    required bool project,
  }) async {
    final id = item['id'] as String? ?? '';
    try {
      if (project) {
        await ApiClient.instance.withdrawProjectApplication(
          item['projectId'] as String? ?? '',
        );
      } else {
        await ApiClient.instance.withdrawJobApplication(
          item['jobId'] as String? ?? '',
        );
      }
      if (!mounted) return;
      setState(() {
        final updated = {...item, 'status': 'withdrawn'};
        if (project) {
          _projects = [
            for (final entry in _projects) entry['id'] == id ? updated : entry,
          ];
        } else {
          _jobs = [
            for (final entry in _jobs) entry['id'] == id ? updated : entry,
          ];
        }
      });
    } on ApiException catch (error) {
      if (mounted) _showError(error.message);
    } catch (_) {
      if (mounted) _showError('Could not reach the server.');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: AppText(message)));
  }

  Widget _applicationTile(Map<String, dynamic> item, {required bool project}) {
    final status = item['status'] as String? ?? 'applied';
    final canWithdraw = status != 'withdrawn' && status != 'rejected';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: AppText(
        item[project ? 'projectTitle' : 'jobTitle'] as String? ?? '',
      ),
      subtitle: AppText(
        [
          status,
          if (!project) item['companyName'] as String? ?? '',
          item['createdAt'] as String? ?? '',
        ].where((value) => value.isNotEmpty).join(' · '),
      ),
      trailing: canWithdraw
          ? TextButton(
              onPressed: () => _withdraw(item, project: project),
              child: const AppText('Withdraw'),
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) => GlassSurface(
    radius: 24,
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * .75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: AppText(
                    'My applications',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              AppText(_error!)
            else
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppText(
                        'Job applications',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (_jobs.isEmpty) const AppText('No job applications.'),
                      for (final item in _jobs)
                        _applicationTile(item, project: false),
                      const Divider(height: 24),
                      const AppText(
                        'Project proposals',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (_projects.isEmpty)
                        const AppText('No project proposals.'),
                      for (final item in _projects)
                        _applicationTile(item, project: true),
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
