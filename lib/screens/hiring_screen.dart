import 'package:material_ui/material_ui.dart';

import '../widgets/common.dart';
import '../data/api_client.dart';
import '../data/account_store.dart';
import 'payments_screen.dart';
import 'opportunity_form.dart';
import 'opportunity_manage_screen.dart';

class HiringPage extends StatefulWidget {
  const HiringPage({super.key, required this.onChoose, this.onWorkspace});

  final ValueChanged<String> onChoose;
  final VoidCallback? onWorkspace;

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
      final items = await ApiClient.instance.freelancers();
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
        _freelancersError = context.l10n.noticeCouldNotLoadFreelancers;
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

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (AccountStore.instance.canPublishOpportunities)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: OutlinedButton.icon(
                key: const ValueKey('hiring-sponsor-job'),
                onPressed: () => showSponsorJobPicker(context),
                icon: const Icon(Icons.campaign_outlined),
                label: AppText(context.l10n.hiringsponsoredJobAdvertisements),
              ),
            ),
          if (widget.onWorkspace != null)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: OutlinedButton.icon(
                onPressed: widget.onWorkspace,
                icon: const Icon(Icons.work_outline),
                label: AppText(context.l10n.hiringhiringProjects),
              ),
            ),
          if (AccountStore.instance.accountRole != AccountRole.freelancer)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: OutlinedButton.icon(
                key: const ValueKey('manage-opportunities'),
                onPressed: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const OpportunityManagePage(),
                  ),
                ),
                icon: const Icon(Icons.folder_open_outlined),
                label: AppText(context.l10n.hiringmyOpportunities),
              ),
            ),

          AppText(
            context.l10n.hiringfindTheRightCreative,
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
            context.l10n.hiringbringYourIdeasToLife,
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
                      context.l10n.hiringmakeYourNextIdeaReal,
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
                    AppText(
                      (AccountStore.instance.canOpenOpportunityComposer)
                          ? context.l10n.hirePostProjectDescription
                          : context.l10n.hireExploreSpecialists,
                      style: const TextStyle(
                        color: Color(0xffd1ddf2),
                        height: 1.5,
                        fontSize: 13,
                      ),
                    ),
                  ],
                );

                const button = OpportunityPostingButton(
                  initialProject: true,
                  hero: true,
                );

                if (isNarrow) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      textContent,
                      if ((AccountStore
                          .instance
                          .canOpenOpportunityComposer)) ...[
                        const SizedBox(height: 19),
                        button,
                      ],
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: textContent),
                    if ((AccountStore.instance.canOpenOpportunityComposer)) ...[
                      const SizedBox(width: 15),
                      button,
                    ],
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
                  context.l10n.hiringbrowseBySpecialty,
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
                context.l10n.hiringchooseACategory,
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
                label: context.l10n.hiringAll,
                icon: Icons.grid_view_rounded,
                selected: selectedSpecialty == 'All',
                onTap: () => selectSpecialty('All'),
              ),
              _SpecialtyChip(
                label: context.l10n.hiringGraphicDesign,
                icon: Icons.palette_outlined,
                selected: selectedSpecialty == 'Graphic design',
                onTap: () => selectSpecialty('Graphic design'),
              ),
              _SpecialtyChip(
                label: context.l10n.hiringUiUxDesign,
                icon: Icons.devices_outlined,
                selected: selectedSpecialty == 'UI / UX design',
                onTap: () => selectSpecialty('UI / UX design'),
              ),
              _SpecialtyChip(
                label: context.l10n.hiringIllustration,
                icon: Icons.draw_outlined,
                selected: selectedSpecialty == 'Illustration',
                onTap: () => selectSpecialty('Illustration'),
              ),
              _SpecialtyChip(
                label: context.l10n.hiringMotionDesign,
                icon: Icons.movie_outlined,
                selected: selectedSpecialty == 'Motion design',
                onTap: () => selectSpecialty('Motion design'),
              ),
              _SpecialtyChip(
                label: context.l10n.hiringPhotography,
                icon: Icons.camera_alt_outlined,
                selected: selectedSpecialty == 'Photography',
                onTap: () => selectSpecialty('Photography'),
              ),
              _SpecialtyChip(
                label: context.l10n.hiringWriting,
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
                  context.l10n.hiringrecommendedFreelancers,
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
                context.l10n.foundCount(filteredFreelancers.length),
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
                ? context.l10n.hireDiscoverCreatives
                : context.l10n.showingFreelancersIn(selectedSpecialty),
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
                    child: AppText(context.l10n.commonRetry),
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
              child: AppText(
                context.l10n.hiringviewProfile,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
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
            context.l10n.emptyNoFreelancers,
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
            context.l10n.noRecommendedFreelancersIn(specialty),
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
            child: AppText(context.l10n.hiringshowAllFreelancers),
          ),
        ],
      ),
    );
  }
}
