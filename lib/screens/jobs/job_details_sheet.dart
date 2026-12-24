import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../data/account_store.dart';
import '../../data/payment_data.dart';
import '../../l10n/enum_labels.dart';
import '../../widgets/common.dart';

/// Scrollable opportunity details with save, interest and apply actions.
class JobDetailsSheet extends StatefulWidget {
  const JobDetailsSheet({
    super.key,
    required this.item,
    required this.project,
    required this.onToggleSave,
    required this.onToggleInterest,
    required this.onApplyJob,
    required this.onApplyProject,
    required this.onWithdraw,
  });

  final Map<String, dynamic> item;
  final bool project;
  final Future<void> Function(VoidCallback refresh) onToggleSave;
  final Future<void> Function(VoidCallback refresh) onToggleInterest;
  final Future<void> Function(VoidCallback refresh) onApplyJob;
  final Future<void> Function(VoidCallback refresh) onApplyProject;
  final Future<void> Function(VoidCallback refresh) onWithdraw;

  @override
  State<JobDetailsSheet> createState() => _JobDetailsSheetState();
}

class _JobDetailsSheetState extends State<JobDetailsSheet> {
  Map<String, dynamic> get _viewer =>
      (widget.item['viewer'] as Map<String, dynamic>?) ?? const {};

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final item = widget.item;
    final viewer = _viewer;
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
                          widget.project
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
                    onPressed: () => widget.onToggleSave(_refresh),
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
                widget.project ? 'Project Information' : 'Job Information',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: dark ? canvas : navy,
                ),
              ),
              const SizedBox(height: 14),
              if ((item['location'] as String? ?? '').isNotEmpty)
                _detailRow(Icons.location_on_outlined, item['location']),
              if (!widget.project)
                _detailRow(
                  Icons.work_outline,
                  localizedEnumLabel(context, item['employmentType']),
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
                  context.l10n.deadlineLabel(
                    DateFormat.yMMMd(
                      Localizations.localeOf(context).toString(),
                    ).format(DateTime.parse(item['deadline'] as String)),
                  ),
                ),
              if (!widget.project && sponsoredLabel(context, item) != null)
                _detailRow(
                  Icons.campaign_outlined,
                  sponsoredLabel(context, item)!,
                ),
              if (widget.project)
                _detailRow(
                  Icons.people_outline,
                  context.l10n.jobsInterestedCount(
                    (item['interestCount'] as num?)?.toInt() ?? 0,
                  ),
                ),
              const SizedBox(height: 18),
              if ((item['description'] as String? ?? '').isNotEmpty) ...[
                AppText(
                  context.l10n.jobsaboutThisOpportunity,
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
                  context.l10n.jobsRequiredSkills(skills.join(', ')),
                ),
              if ((item['deliverables'] as String? ?? '').isNotEmpty)
                _detailRow(
                  Icons.assignment_outlined,
                  context.l10n.jobsDeliverablesValue(
                    item['deliverables'] as String,
                  ),
                ),
              if ((item['experience'] as String? ?? '').isNotEmpty)
                _detailRow(
                  Icons.workspace_premium_outlined,
                  context.l10n.jobsExperienceValue(
                    item['experience'] as String,
                  ),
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
                        context.l10n.jobsApplicationStatus(
                          localizedEnumLabel(context, status ?? 'applied'),
                        ),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (!withdrawn) ...[
                        const SizedBox(height: 8),
                        OutlinedButton(
                          key: const ValueKey('withdraw-application'),
                          onPressed: () => widget.onWithdraw(_refresh),
                          child: AppText(context.l10n.jobswithdrawApplication),
                        ),
                      ],
                    ],
                  ),
                )
              else ...[
                if (!canApply)
                  Row(
                    children: [
                      const Icon(Icons.lock_outline, size: 20, color: orange),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AppText(
                          AccountStore.instance.applicationRestrictionMessage,
                          style: const TextStyle(color: orange),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 10),
                if (widget.project)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          key: const ValueKey('details-interest'),
                          onPressed: !canApply
                              ? null
                              : () => widget.onToggleInterest(_refresh),
                          child: AppText(
                            item['interested'] == true
                                ? context.l10n.feedInterestedCheck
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
                              : () => widget.onApplyProject(_refresh),
                          child: AppText(context.l10n.jobsapplyNow),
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
                          : () => widget.onApplyJob(_refresh),
                      child: AppText(context.l10n.jobsapplyNow),
                    ),
                  ),
              ],
            ],
          ),
        ),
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
}
