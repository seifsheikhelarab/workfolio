import 'package:material_ui/material_ui.dart';

import '../../data/payment_data.dart';
import '../../l10n/enum_labels.dart';
import '../../widgets/common.dart';

/// Compact job or project row used in the jobs browse list.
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
  String _subtitle(BuildContext context) => project
      ? (item['ownerName'] as String? ?? context.l10n.commonHirer)
      : (item['companyName'] as String? ?? '');
  String get _location => item['location'] as String? ?? '';
  String get _price => (item['salaryText'] as String? ?? '').isNotEmpty
      ? item['salaryText'] as String
      : egp(item['compensationMinor'] as int? ?? 0);
  String _tag(BuildContext context) => project
      ? (item['category'] as String? ?? item['specialty'] as String? ?? '')
      : localizedEnumLabel(context, item['employmentType']);
  String _initials(BuildContext context) {
    final source = _subtitle(context).trim();
    final initials = source
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return initials.isEmpty ? 'WF' : initials;
  }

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
                    _initials(context),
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
                      _location.isEmpty
                          ? _subtitle(context)
                          : context.l10n.metaPair(
                              _subtitle(context),
                              _location,
                            ),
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
                        if (_tag(context).isNotEmpty) Tag(_tag(context)),
                        Tag(_price),
                        if (!project && item['sponsored'] == true)
                          Tag(context.l10n.jobsSponsored),
                        if (project)
                          Tag(
                            context.l10n.jobsInterestedCount(
                              (item['interestCount'] as num?)?.toInt() ?? 0,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: onBookmark,
                tooltip: isSaved
                    ? context.l10n.jobsremoveFromSaved
                    : context.l10n.jobsSaveJob,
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
