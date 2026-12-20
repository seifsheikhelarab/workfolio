import 'dart:async';

import 'package:flutter/material.dart';

import '../data/api_client.dart';
import '../data/feed_store.dart';
import '../widgets/common.dart';
import '../widgets/post_translation.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({
    super.key,
    required this.query,
    required this.onProfile,
    required this.onJobs,
  });

  final String query;
  final ValueChanged<String> onProfile;
  final void Function(String, bool) onJobs;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  static const _categories = [
    'All',
    'Professionals',
    'Companies',
    'Jobs',
    'Projects',
    'Posts',
  ];

  late final TextEditingController _search = TextEditingController(
    text: widget.query,
  );
  Timer? _debounce;
  String category = 'All';
  Map<String, dynamic> _results = const {};
  bool _loading = false;
  String? _error;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _runSearch();
  }

  @override
  void didUpdateWidget(covariant SearchPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query != oldWidget.query && widget.query != _search.text) {
      _search.text = widget.query;
      _runSearch();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onQueryChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _runSearch);
  }

  Future<void> _runSearch() async {
    _debounce?.cancel();
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await ApiClient.instance.search(
        q: _search.text.trim(),
        category: category.toLowerCase(),
      );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _results = data;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _error = 'Could not load search results.';
        _loading = false;
      });
    }
  }

  List<Map<String, dynamic>> _items(String key) =>
      (_results[key] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>();

  bool _shows(String name) => category == 'All' || category == name;

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText(
            'Search & discovery',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _search,
            onChanged: _onQueryChanged,
            onSubmitted: (_) => _runSearch(),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              labelText: 'Professionals, skills, companies, opportunities',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final name in _categories)
                ChoiceChip(
                  label: AppText(name),
                  selected: category == name,
                  onSelected: (_) {
                    setState(() => category = name);
                    _runSearch();
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            CardBox(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(_error!),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _runSearch,
                      child: const AppText('Retry'),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            if (_shows('Professionals')) _professionalsSection(),
            if (_shows('Companies')) _companiesSection(),
            if (_shows('Jobs')) _jobsSection(),
            if (_shows('Projects')) _projectsSection(),
            if (_shows('Posts')) _postsSection(),
          ],
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: AppText(
      title,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
    ),
  );

  Widget _empty(String message) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: AppText(message),
  );

  Widget _professionalsSection() {
    final items = _items('professionals');
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Professionals'),
          if (items.isEmpty) _empty('No professionals found.'),
          for (final item in items) _professionalTile(item),
        ],
      ),
    );
  }

  Widget _professionalTile(Map<String, dynamic> item) {
    final person = item['user'] as Map<String, dynamic>? ?? const {};
    final profile = item['profile'] as Map<String, dynamic>? ?? const {};
    final name = person['name'] as String? ?? 'Professional';
    final headline = profile['headline'] as String? ?? '';
    final skills = (profile['skills'] as List<dynamic>? ?? const [])
        .cast<String>();
    return CardBox(
      child: ListTile(
        leading: Avatar(initials: _initials(name)),
        title: AppText(name),
        subtitle: AppText(
          [
            if (headline.isNotEmpty) headline,
            if (skills.isNotEmpty) skills.take(3).join(', '),
          ].join(' · '),
        ),
        onTap: () => widget.onProfile(person['id'] as String? ?? ''),
        trailing: IconButton(
          tooltip: 'View profile',
          onPressed: () => widget.onProfile(person['id'] as String? ?? ''),
          icon: const Icon(Icons.chevron_right),
        ),
      ),
    );
  }

  Widget _companiesSection() {
    final items = _items('companies');
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Companies'),
          if (items.isEmpty) _empty('No companies found.'),
          for (final item in items)
            CardBox(
              child: ListTile(
                leading: Avatar(
                  initials: _initials(item['name'] as String? ?? ''),
                  color: const Color(0xffffe3d8),
                  image: (item['logoUrl'] as String? ?? '').isEmpty
                      ? null
                      : NetworkImage(item['logoUrl'] as String),
                ),
                title: AppText(item['name'] as String? ?? 'Company'),
                subtitle: AppText(
                  [
                    item['industry'] as String? ?? '',
                    item['location'] as String? ?? '',
                  ].where((value) => value.isNotEmpty).join(' · '),
                ),
                onTap: () => _showCompanyDetails(item),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
        ],
      ),
    );
  }

  void _showCompanyDetails(Map<String, dynamic> item) {
    final name = item['name'] as String? ?? 'Company';
    final logoUrl = item['logoUrl'] as String? ?? '';
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          MediaQuery.of(sheetContext).viewInsets.bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Avatar(
                    initials: _initials(name),
                    color: const Color(0xffffe3d8),
                    image: logoUrl.isEmpty ? null : NetworkImage(logoUrl),
                    size: 52,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          name,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        AppText(
                          [
                            item['industry'] as String? ?? '',
                            item['location'] as String? ?? '',
                          ].where((value) => value.isNotEmpty).join(' · '),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if ((item['about'] as String? ?? '').isNotEmpty) ...[
                AppText(
                  item['about'] as String,
                  style: const TextStyle(height: 1.5),
                ),
                const SizedBox(height: 16),
              ],
              const AppText(
                'Open jobs',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              FutureBuilder<Map<String, dynamic>>(
                future: ApiClient.instance.jobs(q: name),
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final jobs =
                      (snapshot.data?['items'] as List<dynamic>? ?? const [])
                          .cast<Map<String, dynamic>>();
                  if (jobs.isEmpty) {
                    return const AppText('No open jobs right now.');
                  }
                  return Column(
                    children: [
                      for (final job in jobs)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: AppText(job['title'] as String? ?? ''),
                          subtitle: AppText(job['location'] as String? ?? ''),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            _showOpportunityDetails(job, project: false);
                          },
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Wrap(
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      child: const AppText('Close'),
                    ),
                    FilledButton(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        widget.onJobs(name, false);
                      },
                      child: const AppText('Search all jobs'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _jobsSection() {
    final items = _items('jobs');
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Job vacancies'),
          if (items.isEmpty) _empty('No jobs found.'),
          for (final item in items)
            CardBox(
              child: ListTile(
                leading: Avatar(
                  initials: _initials(item['companyName'] as String? ?? ''),
                ),
                title: AppText(item['title'] as String? ?? 'Job'),
                subtitle: AppText(
                  [
                    item['companyName'] as String? ?? '',
                    item['location'] as String? ?? '',
                    item['salaryText'] as String? ?? '',
                  ].where((value) => value.isNotEmpty).join(' · '),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showOpportunityDetails(item, project: false),
              ),
            ),
        ],
      ),
    );
  }

  Widget _projectsSection() {
    final items = _items('projects');
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Freelance projects'),
          if (items.isEmpty) _empty('No projects found.'),
          for (final item in items)
            CardBox(
              child: ListTile(
                leading: Avatar(
                  initials: _initials(item['ownerName'] as String? ?? ''),
                ),
                title: AppText(item['title'] as String? ?? 'Project'),
                subtitle: AppText(
                  [
                    item['ownerName'] as String? ?? '',
                    item['budgetText'] as String? ?? '',
                    item['location'] as String? ?? '',
                  ].where((value) => value.isNotEmpty).join(' · '),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showOpportunityDetails(item, project: true),
              ),
            ),
        ],
      ),
    );
  }

  Widget _postsSection() {
    final items = _items('posts');
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Posts'),
          if (items.isEmpty) _empty('No posts found.'),
          for (final item in items) _postTile(item),
        ],
      ),
    );
  }

  Widget _postTile(Map<String, dynamic> item) {
    final post = FeedPost.fromJson(item);
    return CardBox(
      child: ListTile(
        leading: Avatar(initials: post.initials),
        title: AppText(post.authorName),
        subtitle: PostTranslation(
          postId: post.id,
          text: post.displayBody,
          style: const TextStyle(height: 1.4),
        ),
      ),
    );
  }

  void _showOpportunityDetails(
    Map<String, dynamic> item, {
    required bool project,
  }) {
    final skills = (item['skills'] as List<dynamic>? ?? const [])
        .cast<String>();
    final rows = <(String, String)>[
      (
        project ? 'Client' : 'Company',
        project
            ? item['ownerName'] as String? ?? ''
            : item['companyName'] as String? ?? '',
      ),
      ('Location', item['location'] as String? ?? ''),
      (
        project ? 'Budget' : 'Salary',
        project
            ? item['budgetText'] as String? ?? ''
            : item['salaryText'] as String? ?? '',
      ),
      (
        project ? 'Specialty' : 'Type',
        project
            ? item['specialty'] as String? ?? ''
            : item['employmentType'] as String? ?? '',
      ),
      if (skills.isNotEmpty) ('Skills', skills.join(', ')),
    ].where((row) => row.$2.isNotEmpty).toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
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
              AppText(
                item['title'] as String? ?? 'Untitled',
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              for (final row in rows) ...[
                AppText(
                  '${row.$1}: ${row.$2}',
                  style: const TextStyle(height: 1.5),
                ),
                const SizedBox(height: 4),
              ],
              const SizedBox(height: 10),
              const AppText(
                'Description',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              AppText(
                item['description'] as String? ?? 'No description provided.',
                style: const TextStyle(height: 1.5),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const AppText('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _initials(String name) {
  final initials = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();
  return initials.isEmpty ? 'WF' : initials;
}
