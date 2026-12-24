import 'package:material_ui/material_ui.dart';

import '../../data/api_client.dart';
import '../../widgets/common.dart';

/// Bottom sheet listing the viewer's saved jobs and projects.
class SavedOpportunitiesSheet extends StatefulWidget {
  const SavedOpportunitiesSheet({super.key});

  @override
  State<SavedOpportunitiesSheet> createState() =>
      _SavedOpportunitiesSheetState();
}

class _SavedOpportunitiesSheetState extends State<SavedOpportunitiesSheet> {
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
        _error = context.l10n.noticeCouldNotLoadSavedOpportunities;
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
                    child: AppText(context.l10n.jobsremoveFromSaved),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    child: AppText(context.l10n.profileclose),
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
                Expanded(
                  child: AppText(
                    context.l10n.jobssavedOpportunities,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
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
                      AppText(
                        context.l10n.jobssavedJobs,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (_jobs.isEmpty) AppText(context.l10n.jobsnoSavedJobs),
                      for (final job in _jobs)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: AppText(job['title'] as String? ?? ''),
                          subtitle: AppText(
                            job['companyName'] as String? ?? '',
                          ),
                          trailing: IconButton(
                            tooltip: context.l10n.jobsremoveFromSaved,
                            icon: const Icon(Icons.bookmark),
                            onPressed: () => _unsave(job, project: false),
                          ),
                          onTap: () => _open(job, project: false),
                        ),
                      const Divider(height: 24),
                      AppText(
                        context.l10n.jobssavedProjects,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (_projects.isEmpty)
                        AppText(context.l10n.jobsnoSavedProjects),
                      for (final project in _projects)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: AppText(project['title'] as String? ?? ''),
                          subtitle: AppText(
                            project['ownerName'] as String? ?? '',
                          ),
                          trailing: IconButton(
                            tooltip: context.l10n.jobsremoveFromSaved,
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
