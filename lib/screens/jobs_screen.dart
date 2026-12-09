import 'package:flutter/material.dart';
import '../widgets/common.dart';
import '../data/app_data.dart';

class JobsPage extends StatefulWidget {
  const JobsPage({super.key, this.search = ''});

  final String search;

  @override
  State<JobsPage> createState() => _JobsPageState();
}

class _JobsPageState extends State<JobsPage> {
  late TextEditingController searchController;

  final Set<String> savedJobs = {};

  String selectedMode = 'All';

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController(text: widget.search);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  String jobId((String, String, String, String, String, String) job) {
    return '${job.$1}_${job.$2}';
  }

  List<(String, String, String, String, String, String)> getFilteredJobs(
    List<(String, String, String, String, String, String)> jobs,
  ) {
    final query = searchController.text.toLowerCase().trim();

    return jobs.where((job) {
      final searchable = [
        job.$1,
        job.$2,
        job.$3,
        job.$4,
        job.$5,
      ].join(' ').toLowerCase();

      final matchesSearch = query.isEmpty || searchable.contains(query);

      final matchesMode =
          selectedMode == 'All' ||
          searchable.contains(selectedMode.toLowerCase());

      return matchesSearch && matchesMode;
    }).toList();
  }

  void toggleBookmark((String, String, String, String, String, String) job) {
    setState(() {
      final id = jobId(job);

      if (savedJobs.contains(id)) {
        savedJobs.remove(id);
      } else {
        savedJobs.add(id);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: AppText(
          savedJobs.contains(jobId(job))
              ? 'Job added to saved jobs'
              : 'Job removed from saved jobs',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> showFilters() async {
    String tempMode = selectedMode;

    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return GlassSurface(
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
                        AppText(
                          'Filter Jobs',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color:
                                (Theme.of(context).brightness == Brightness.dark
                                ? canvas
                                : navy),
                            fontFamily: displayFont,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const AppText(
                      'Work Mode',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 9,
                      runSpacing: 9,
                      children: ['All', 'Remote', 'On-site', 'Hybrid'].map((
                        mode,
                      ) {
                        final selected = tempMode == mode;

                        return ChoiceChip(
                          label: AppText(mode),
                          selected: selected,
                          onSelected: (_) {
                            setModalState(() {
                              tempMode = mode;
                            });
                          },
                          selectedColor:
                              Theme.of(context).brightness == Brightness.dark
                              ? navy
                              : const Color(0xffdcebf7),
                          labelStyle: TextStyle(
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? (selected ? canvas : orange)
                                : (selected ? navy : Colors.black87),
                            fontWeight: selected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(context, 'All');
                            },
                            child: const AppText('Reset'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: navy,
                              foregroundColor:
                                  (Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? canvas
                                  : Colors.white),
                            ),
                            onPressed: () {
                              Navigator.pop(context, tempMode);
                            },
                            child: const AppText('Apply Filters'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (result != null) {
      setState(() {
        selectedMode = result;
      });
    }
  }

  void showJobDetails((String, String, String, String, String, String) job) {
    final isSaved = savedJobs.contains(jobId(job));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final saved = savedJobs.contains(jobId(job));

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
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              color:
                                  Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? const Color(0xff243b57)
                                  : const Color(0xffedf3fa),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Center(
                              child: AppText(
                                job.$6,
                                style: TextStyle(
                                  color:
                                      (Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? canvas
                                      : navy),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                  fontFamily: displayFont,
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
                                  job.$1,
                                  style: TextStyle(
                                    fontSize: 19,
                                    color:
                                        (Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? canvas
                                        : navy),
                                    fontWeight: FontWeight.bold,
                                    fontFamily: displayFont,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                AppText(
                                  job.$2,
                                  style: TextStyle(
                                    color:
                                        (Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? orange
                                        : Colors.black54),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              toggleBookmark(job);
                              setSheetState(() {});
                            },
                            icon: Icon(
                              saved ? Icons.bookmark : Icons.bookmark_border,
                              color: saved ? navy : Colors.black45,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 14),
                      AppText(
                        'Job Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color:
                              (Theme.of(context).brightness == Brightness.dark
                              ? canvas
                              : navy),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _detailRow(Icons.location_on_outlined, job.$3),
                      const SizedBox(height: 12),
                      _detailRow(Icons.work_outline, job.$4),
                      const SizedBox(height: 12),
                      _detailRow(Icons.star_outline, job.$5),
                      const SizedBox(height: 24),
                      AppText(
                        'About this opportunity',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color:
                              (Theme.of(context).brightness == Brightness.dark
                              ? canvas
                              : navy),
                        ),
                      ),
                      const SizedBox(height: 8),
                      AppText(
                        'Explore this opportunity and find out if it matches '
                        'your skills and career goals.',
                        style: TextStyle(
                          color:
                              (Theme.of(context).brightness == Brightness.dark
                              ? orange
                              : Colors.black54),
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: navy,
                            foregroundColor:
                                (Theme.of(context).brightness == Brightness.dark
                                ? canvas
                                : Colors.white),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            showApplyMessage(job);
                          },
                          child: const AppText(
                            'Apply Now',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _detailRow(IconData icon, String value) {
    return Row(
      children: [
        Icon(
          icon,
          color: (Theme.of(context).brightness == Brightness.dark ? sky : navy),
          size: 20,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: AppText(
            value,
            style: TextStyle(
              color: (Theme.of(context).brightness == Brightness.dark
                  ? orange
                  : Colors.black54),
            ),
          ),
        ),
      ],
    );
  }

  void showApplyMessage((String, String, String, String, String, String) job) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('Apply for this job?'),
        content: AppText('You are about to apply for ${job.$1}.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const AppText('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: navy,
              foregroundColor: (Theme.of(context).brightness == Brightness.dark
                  ? canvas
                  : Colors.white),
            ),
            onPressed: () {
              Navigator.pop(context);

              ScaffoldMessenger.of(this.context).showSnackBar(
                const SnackBar(
                  content: AppText('Application flow is not connected yet.'),
                ),
              );
            },
            child: const AppText('Continue'),
          ),
        ],
      ),
    );
  }

  Widget buildJobList(
    List<(String, String, String, String, String, String)> jobs,
  ) {
    if (jobs.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 30),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.search_off,
                size: 42,
                color: (Theme.of(context).brightness == Brightness.dark
                    ? sky
                    : Colors.black26),
              ),
              const SizedBox(height: 10),
              AppText(
                'No jobs found',
                style: TextStyle(
                  color: (Theme.of(context).brightness == Brightness.dark
                      ? orange
                      : Colors.black54),
                  fontWeight: FontWeight.w600,
                ),
              ),
              AppText(
                'Try changing your search or filters.',
                style: TextStyle(
                  color: (Theme.of(context).brightness == Brightness.dark
                      ? orange
                      : Colors.black38),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: jobs.map((job) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: JobCard(
            job: job,
            isSaved: savedJobs.contains(jobId(job)),
            onTap: () => showJobDetails(job),
            onBookmark: () => toggleBookmark(job),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recommended = getFilteredJobs(jobsData);
    final recent = getFilteredJobs(recentJobs);

    return PageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            'Find your next opportunity',
            style: TextStyle(
              fontSize: 28,
              color: (Theme.of(context).brightness == Brightness.dark
                  ? canvas
                  : navy),
              fontWeight: FontWeight.w800,
              fontFamily: displayFont,
              fontFamilyFallback: const ['Roboto', 'Arial'],
            ),
          ),
          const SizedBox(height: 7),
          AppText(
            'Curated roles where your ideas can make a difference.',
            style: TextStyle(
              color: (Theme.of(context).brightness == Brightness.dark
                  ? orange
                  : Colors.black54),
            ),
          ),
          const SizedBox(height: 20),

          // Search and Filters
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: GlassSurface(
                    radius: 12,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: Center(
                            child: Icon(
                              Icons.search,
                              color:
                                  Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? sky
                                  : Colors.black45,
                            ),
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: TextField(
                            controller: searchController,
                            textAlignVertical: TextAlignVertical.center,
                            onChanged: (_) => setState(() {}),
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
                              setState(() {});
                            },
                            child: Icon(
                              Icons.close,
                              color:
                                  (Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? sky
                                  : Colors.black45),
                              size: 19,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: showFilters,
                icon: const Icon(Icons.tune, size: 18),
                label: const AppText('Filters'),
              ),
            ],
          ),

          if (selectedMode != 'All') ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Chip(
                  label: AppText(selectedMode),
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: () {
                    setState(() => selectedMode = 'All');
                  },
                ),
              ],
            ),
          ],

          const SizedBox(height: 24),

          // Recommended
          AppText(
            'Recommended for you',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: displayFont,
              fontFamilyFallback: const ['Roboto', 'Arial'],
              color: (Theme.of(context).brightness == Brightness.dark
                  ? canvas
                  : navy),
            ),
          ),
          const SizedBox(height: 12),

          buildJobList(recommended),

          const SizedBox(height: 8),

          // Recently added
          AppText(
            'Recently added',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: displayFont,
              fontFamilyFallback: const ['Roboto', 'Arial'],
              color: (Theme.of(context).brightness == Brightness.dark
                  ? canvas
                  : navy),
            ),
          ),
          const SizedBox(height: 12),

          buildJobList(recent),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class JobCard extends StatelessWidget {
  const JobCard({
    super.key,
    required this.job,
    required this.isSaved,
    required this.onTap,
    required this.onBookmark,
  });

  final (String, String, String, String, String, String) job;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onBookmark;

  @override
  Widget build(BuildContext context) {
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
                  color: Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xff243b57)
                      : const Color(0xffedf3fa),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Center(
                  child: AppText(
                    job.$6,
                    style: TextStyle(
                      color: (Theme.of(context).brightness == Brightness.dark
                          ? canvas
                          : navy),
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
                      job.$1,
                      style: TextStyle(
                        fontSize: 16,
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? canvas
                            : navy),
                        fontWeight: FontWeight.bold,
                        fontFamily: displayFont,
                        fontFamilyFallback: const ['Roboto', 'Arial'],
                      ),
                    ),
                    const SizedBox(height: 3),
                    AppText(
                      '${job.$2}  ·  ${job.$3}',
                      style: TextStyle(
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? orange
                            : Colors.black54),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 11),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: [Tag(job.$4), Tag(job.$5)],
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
