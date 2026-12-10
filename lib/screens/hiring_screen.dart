import 'package:flutter/material.dart';
import '../widgets/common.dart';
import '../data/api_client.dart';

class HiringPage extends StatefulWidget {
  const HiringPage({super.key, required this.onChoose});

  final ValueChanged<String> onChoose;

  @override
  State<HiringPage> createState() => _HiringPageState();
}

class _HiringPageState extends State<HiringPage> {
  String selectedSpecialty = 'All';

  final List<String> specialties = [
    'All',
    'Graphic design',
    'UI / UX design',
    'Illustration',
    'Motion design',
    'Photography',
    'Writing',
  ];

  final List<(String, String, String, String, String)> freelancers = [];
  bool _loadingFreelancers = true;
  String? _freelancersError;

  @override
  void initState() {
    super.initState();
    _loadFreelancers();
  }

  Future<void> _loadFreelancers() async {
    try {
      final data = await ApiClient.instance.freelancers();
      final items = (data['data'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>();
      final people = <(String, String, String, String, String)>[];
      for (final item in items) {
        final person = item['user'] as Map<String, dynamic>? ?? const {};
        final profile = item['profile'] as Map<String, dynamic>? ?? const {};
        final name = person['name'] as String? ?? 'Freelancer';
        final initials = name
            .trim()
            .split(RegExp(r'\s+'))
            .where((part) => part.isNotEmpty)
            .take(2)
            .map((part) => part[0].toUpperCase())
            .join();
        people.add((
          person['id'] as String? ?? '',
          name,
          profile['headline'] as String? ?? 'Creative',
          '',
          initials.isEmpty ? 'WF' : initials,
        ));
      }
      if (!mounted) return;
      setState(() {
        freelancers
          ..clear()
          ..addAll(people);
        _loadingFreelancers = false;
        _freelancersError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingFreelancers = false;
        _freelancersError = 'Could not load freelancers.';
      });
    }
  }

  List<(String, String, String, String, String)> get filteredFreelancers {
    if (selectedSpecialty == 'All') return freelancers;

    return freelancers.where((person) {
      final role = person.$3.toLowerCase();

      switch (selectedSpecialty) {
        case 'Graphic design':
          return role.contains('brand') || role.contains('graphic');
        case 'UI / UX design':
          return role.contains('ui') || role.contains('ux');
        case 'Illustration':
          return role.contains('illustrator');
        case 'Motion design':
          return role.contains('motion');
        case 'Photography':
          return role.contains('photograph');
        case 'Writing':
          return role.contains('writing') || role.contains('writer');
        default:
          return true;
      }
    }).toList();
  }

  void selectSpecialty(String specialty) {
    setState(() {
      selectedSpecialty = selectedSpecialty == specialty && specialty != 'All'
          ? 'All'
          : specialty;
    });
  }

  Future<void> showProjectForm() async {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final budgetController = TextEditingController();

    String category = 'Graphic design';

    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: GlassSurface(
                radius: 24,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(26),
                    child: Form(
                      key: formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(11),
                                decoration: BoxDecoration(
                                  color:
                                      Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? const Color(0xff243b57)
                                      : const Color(0xffe6f0f8),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: Icon(
                                  Icons.add_task_rounded,
                                  color:
                                      (Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? sky
                                      : navy),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: AppText(
                                  'Post a project',
                                  style: TextStyle(
                                    color:
                                        (Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? canvas
                                        : navy),
                                    fontSize: 21,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: displayFont,
                                    fontFamilyFallback: const [
                                      'Roboto',
                                      'Arial',
                                    ],
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, false),
                                icon: const Icon(Icons.close),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          AppText(
                            'Tell freelancers what you need and find the right person for your project.',
                            style: TextStyle(
                              color:
                                  (Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? orange
                                  : Colors.black54),
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 23),
                          const _FormLabel('Project title'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: titleController,
                            decoration: _inputDecoration(
                              context,
                              'e.g. Brand identity for a new business',
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return appString(
                                  context,
                                  'Please enter a project title',
                                );
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 17),
                          const _FormLabel('Specialty'),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            initialValue: category,
                            decoration: _inputDecoration(
                              context,
                              'Select specialty',
                            ),
                            items: specialties
                                .where((s) => s != 'All')
                                .map(
                                  (s) => DropdownMenuItem(
                                    value: s,
                                    child: AppText(s),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setDialogState(() => category = value);
                              }
                            },
                          ),
                          const SizedBox(height: 17),
                          const _FormLabel('Project description'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: descriptionController,
                            maxLines: 4,
                            decoration: _inputDecoration(
                              context,
                              'Describe your project, requirements and expectations...',
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return appString(
                                  context,
                                  'Please describe your project',
                                );
                              }
                              if (value.trim().length < 10) {
                                return appString(
                                  context,
                                  'Add a little more detail',
                                );
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 17),
                          const _FormLabel('Budget (optional)'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: budgetController,
                            keyboardType: TextInputType.number,
                            decoration: _inputDecoration(
                              context,
                              'e.g. 5000 EGP',
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: FilledButton(
                              onPressed: () {
                                if (formKey.currentState!.validate()) {
                                  Navigator.pop(dialogContext, true);
                                }
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: navy,
                                foregroundColor:
                                    (Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? canvas
                                    : Colors.white),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(13),
                                ),
                              ),
                              child: const AppText(
                                'Submit project',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    final projectTitle = titleController.text.trim();
    final projectDescription = descriptionController.text.trim();
    final projectBudget = budgetController.text.trim();
    final projectCategory = category;

    titleController.dispose();
    descriptionController.dispose();
    budgetController.dispose();

    if (!mounted) return;

    if (submitted == true) {
      try {
        await ApiClient.instance.createProject(
          title: projectTitle,
          specialty: projectCategory,
          description: projectDescription,
          budgetText: projectBudget,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: AppText('Project published!'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } on ApiException catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: AppText(error.message)),
        );
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: AppText('Could not reach the server.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            'Find the right creative',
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
          const SizedBox(height: 8),
          AppText(
            'Bring your ideas to life with talented people ready to make them happen.',
            style: TextStyle(
              color: (Theme.of(context).brightness == Brightness.dark
                  ? orange
                  : Colors.black54),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 25),

          // Hero section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(22),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 430;

                final textContent = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      'Make your next idea real.',
                      style: TextStyle(
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? canvas
                            : Colors.white),
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        fontFamily: displayFont,
                        fontFamilyFallback: const ['Roboto', 'Arial'],
                      ),
                    ),
                    const SizedBox(height: 8),
                    const AppText(
                      'Post your project, explore creative specialists and find the perfect match.',
                      style: TextStyle(
                        color: Color(0xffd1ddf2),
                        height: 1.5,
                        fontSize: 13,
                      ),
                    ),
                  ],
                );

                final button = FilledButton.icon(
                  onPressed: showProjectForm,
                  style: FilledButton.styleFrom(
                    backgroundColor: orange,
                    foregroundColor:
                        (Theme.of(context).brightness == Brightness.dark
                        ? canvas
                        : navy),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 17,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.add, size: 19),
                  label: const AppText(
                    'Post a project',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                );

                if (isNarrow) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [textContent, const SizedBox(height: 19), button],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: textContent),
                    const SizedBox(width: 15),
                    button,
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 30),

          // Browse by specialty
          Row(
            children: [
              Expanded(
                child: AppText(
                  'Browse by specialty',
                  style: TextStyle(
                    color: (Theme.of(context).brightness == Brightness.dark
                        ? canvas
                        : navy),
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    fontFamily: displayFont,
                    fontFamilyFallback: const ['Roboto', 'Arial'],
                  ),
                ),
              ),
              AppText(
                'Choose a category',
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? orange
                      : Colors.grey.shade600,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),

          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: [
              _SpecialtyChip(
                label: 'All',
                icon: Icons.grid_view_rounded,
                selected: selectedSpecialty == 'All',
                onTap: () => selectSpecialty('All'),
              ),
              _SpecialtyChip(
                label: 'Graphic design',
                icon: Icons.palette_outlined,
                selected: selectedSpecialty == 'Graphic design',
                onTap: () => selectSpecialty('Graphic design'),
              ),
              _SpecialtyChip(
                label: 'UI / UX design',
                icon: Icons.devices_outlined,
                selected: selectedSpecialty == 'UI / UX design',
                onTap: () => selectSpecialty('UI / UX design'),
              ),
              _SpecialtyChip(
                label: 'Illustration',
                icon: Icons.draw_outlined,
                selected: selectedSpecialty == 'Illustration',
                onTap: () => selectSpecialty('Illustration'),
              ),
              _SpecialtyChip(
                label: 'Motion design',
                icon: Icons.movie_outlined,
                selected: selectedSpecialty == 'Motion design',
                onTap: () => selectSpecialty('Motion design'),
              ),
              _SpecialtyChip(
                label: 'Photography',
                icon: Icons.camera_alt_outlined,
                selected: selectedSpecialty == 'Photography',
                onTap: () => selectSpecialty('Photography'),
              ),
              _SpecialtyChip(
                label: 'Writing',
                icon: Icons.edit_note_outlined,
                selected: selectedSpecialty == 'Writing',
                onTap: () => selectSpecialty('Writing'),
              ),
            ],
          ),
          const SizedBox(height: 30),

          // Recommended freelancers
          Row(
            children: [
              Expanded(
                child: AppText(
                  'Recommended freelancers',
                  style: TextStyle(
                    color: (Theme.of(context).brightness == Brightness.dark
                        ? canvas
                        : navy),
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    fontFamily: displayFont,
                    fontFamilyFallback: const ['Roboto', 'Arial'],
                  ),
                ),
              ),
              AppText(
                '${filteredFreelancers.length} found',
                style: TextStyle(
                  color: (Theme.of(context).brightness == Brightness.dark
                      ? orange
                      : Colors.black54),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          AppText(
            selectedSpecialty == 'All'
                ? 'Discover creatives you might want to work with.'
                : 'Showing freelancers in $selectedSpecialty.',
            style: TextStyle(
              color: (Theme.of(context).brightness == Brightness.dark
                  ? orange
                  : Colors.black54),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 15),

          if (_loadingFreelancers)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_freelancersError != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  AppText(_freelancersError!),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _loadingFreelancers = true;
                        _freelancersError = null;
                      });
                      _loadFreelancers();
                    },
                    child: const AppText('Retry'),
                  ),
                ],
              ),
            )
          else if (filteredFreelancers.isEmpty)
            _EmptyFreelancers(
              specialty: selectedSpecialty,
              onReset: () => selectSpecialty('All'),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final columns = width >= 850
                    ? 4
                    : width >= 560
                    ? 2
                    : 1;

                const spacing = 13.0;
                final cardWidth = (width - (spacing * (columns - 1))) / columns;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final person in filteredFreelancers)
                      SizedBox(
                        width: cardWidth,
                        child: FreelancerCard(
                          person: person,
                          onTap: () => widget.onChoose(person.$1),
                        ),
                      ),
                  ],
                );
              },
            ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// Freelancer card
class FreelancerCard extends StatelessWidget {
  const FreelancerCard({super.key, required this.person, required this.onTap});

  final (String, String, String, String, String) person;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(initials: person.$5, size: 50),
              const Spacer(),
              const Icon(Icons.verified_rounded, size: 18, color: sky),
            ],
          ),
          const SizedBox(height: 15),
          AppText(
            person.$2,
            style: TextStyle(
              color: (Theme.of(context).brightness == Brightness.dark
                  ? canvas
                  : navy),
              fontWeight: FontWeight.bold,
              fontSize: 15,
              fontFamily: displayFont,
              fontFamilyFallback: const ['Roboto', 'Arial'],
            ),
          ),
          const SizedBox(height: 4),
          AppText(
            person.$3,
            style: TextStyle(
              color: (Theme.of(context).brightness == Brightness.dark
                  ? orange
                  : Colors.black54),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.star_rounded,
                color: (Theme.of(context).brightness == Brightness.dark
                    ? sky
                    : orange),
                size: 18,
              ),
              const SizedBox(width: 4),
              AppText(
                person.$4.isEmpty ? 'New' : person.$4,
                style: TextStyle(
                  color: (Theme.of(context).brightness == Brightness.dark
                      ? canvas
                      : ink),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 7),
              Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: Colors.black26,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              AppText(
                person.$4.isEmpty ? 'Available' : 'Top rated',
                style: TextStyle(
                  color: (Theme.of(context).brightness == Brightness.dark
                      ? orange
                      : Colors.black54),
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                foregroundColor:
                    (Theme.of(context).brightness == Brightness.dark
                    ? canvas
                    : navy),
                side: const BorderSide(color: Color(0xffdce3ed)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: const AppText(
                'View profile',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Specialty chips - Orange theme
class _SpecialtyChip extends StatelessWidget {
  const _SpecialtyChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: selected
          ? orange
          : (dark
                ? canvas.withValues(alpha: .12)
                : Colors.white.withValues(alpha: .48)),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? orange : const Color(0xffe5e8ee),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: dark ? sky : (selected ? navy : orange),
              ),
              const SizedBox(width: 7),
              AppText(
                label,
                style: TextStyle(
                  color: dark ? (selected ? canvas : sky) : navy,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Empty state
class _EmptyFreelancers extends StatelessWidget {
  const _EmptyFreelancers({required this.specialty, required this.onReset});

  final String specialty;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      decoration: BoxDecoration(
        color:
            (Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xff202b3a)
                    : Colors.white)
                .withValues(alpha: .48),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xffe8edf4)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.person_search_rounded,
            color: (Theme.of(context).brightness == Brightness.dark
                ? sky
                : navy),
            size: 38,
          ),
          const SizedBox(height: 12),
          AppText(
            'No freelancers found yet',
            style: TextStyle(
              color: (Theme.of(context).brightness == Brightness.dark
                  ? canvas
                  : navy),
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          AppText(
            'There are no recommended freelancers in $specialty right now.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: (Theme.of(context).brightness == Brightness.dark
                  ? orange
                  : Colors.black54),
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: onReset,
            child: const AppText('Show all freelancers'),
          ),
        ],
      ),
    );
  }
}

class _FormLabel extends StatelessWidget {
  const _FormLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return AppText(
      label,
      style: TextStyle(
        color: (Theme.of(context).brightness == Brightness.dark
            ? canvas
            : navy),
        fontWeight: FontWeight.w700,
        fontSize: 13,
      ),
    );
  }
}

InputDecoration _inputDecoration(BuildContext context, String hint) {
  return InputDecoration(
    hintText: appString(context, hint),
    hintStyle: TextStyle(
      color: (Theme.of(context).brightness == Brightness.dark
          ? sky
          : ink.withValues(alpha: .72)),
      fontSize: 12,
    ),
    filled: true,
    fillColor: Theme.of(context).brightness == Brightness.dark
        ? const Color(0xff182536).withValues(alpha: .48)
        : Colors.white.withValues(alpha: .72),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.white24
            : const Color(0xffcbd9e5),
      ),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.white24
            : const Color(0xffcbd9e5),
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: navy, width: 1.4),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.redAccent),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.redAccent),
    ),
  );
}
