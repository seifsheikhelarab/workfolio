import 'package:material_ui/material_ui.dart';

import '../../data/api_client.dart';
import '../../l10n/enum_labels.dart';
import '../../widgets/common.dart';

/// Free-text prompt used for job applications and project proposals.
class ApplicationPromptDialog extends StatefulWidget {
  const ApplicationPromptDialog({
    super.key,
    required this.title,
    required this.message,
    required this.hint,
    required this.action,
    required this.required,
  });

  final String title, message, hint, action;
  final bool required;

  @override
  State<ApplicationPromptDialog> createState() =>
      _ApplicationPromptDialogState();
}

class _ApplicationPromptDialogState extends State<ApplicationPromptDialog> {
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
        child: AppText(context.l10n.commonCancel),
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

/// Bottom sheet listing the viewer's job applications and project proposals.
class ApplicationsSheet extends StatefulWidget {
  const ApplicationsSheet({super.key});

  @override
  State<ApplicationsSheet> createState() => _ApplicationsSheetState();
}

class _ApplicationsSheetState extends State<ApplicationsSheet> {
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
        _error = context.l10n.noticeCouldNotLoadYourApplications;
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
    final createdAt = DateTime.tryParse(item['createdAt'] as String? ?? '');
    final date = createdAt == null
        ? (item['createdAt'] as String? ?? '')
        : MaterialLocalizations.of(
            context,
          ).formatMediumDate(createdAt.toLocal());
    final statusLabel = localizedEnumLabel(context, status);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: AppText(
        item[project ? 'projectTitle' : 'jobTitle'] as String? ?? '',
      ),
      subtitle: AppText(
        project
            ? context.l10n.metaPair(statusLabel, date)
            : context.l10n.metaTriple(
                statusLabel,
                item['companyName'] as String? ?? '',
                date,
              ),
      ),
      trailing: canWithdraw
          ? TextButton(
              onPressed: () => _withdraw(item, project: project),
              child: AppText(context.l10n.workspacewithdraw),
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
                Expanded(
                  child: AppText(
                    context.l10n.jobsmyApplications,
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
                        context.l10n.jobsjobApplications,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (_jobs.isEmpty)
                        AppText(context.l10n.jobsnoJobApplications),
                      for (final item in _jobs)
                        _applicationTile(item, project: false),
                      const Divider(height: 24),
                      AppText(
                        context.l10n.jobsprojectProposals,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (_projects.isEmpty)
                        AppText(context.l10n.jobsnoProjectProposals),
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
