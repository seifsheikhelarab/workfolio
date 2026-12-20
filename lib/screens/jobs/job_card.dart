import 'package:flutter/material.dart';

import '../../data/payment_data.dart';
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
