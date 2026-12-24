import 'package:material_ui/material_ui.dart';

import '../data/account_store.dart';
import '../data/api_client.dart';
import '../data/payment_data.dart';
import '../widgets/common.dart';

/// Opens the server-backed opportunity composer. Returns the created or
/// updated listing JSON, or null when the account cannot publish.
Future<Map<String, dynamic>?> showOpportunityForm(
  BuildContext context, {
  bool initialProject = false,
  Map<String, dynamic>? existing,
}) async {
  if (!AccountStore.instance.canPublishOpportunities) return null;
  return showDialog<Map<String, dynamic>>(
    context: context,
    builder: (_) =>
        _OpportunityDialog(initialProject: initialProject, existing: existing),
  );
}

class OpportunityPostingButton extends StatelessWidget {
  const OpportunityPostingButton({
    super.key,
    this.initialProject = false,
    this.onPublished,
    this.hero = false,
  });
  final bool initialProject, hero;
  final ValueChanged<Map<String, dynamic>>? onPublished;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AccountStore.instance,
    builder: (context, _) {
      final account = AccountStore.instance;
      if (!account.canOpenOpportunityComposer) return const SizedBox.shrink();
      final allowed = account.canPublishOpportunities;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton.icon(
            key: const ValueKey('post-opportunity'),
            onPressed: !allowed
                ? null
                : () async {
                    final listing = await showOpportunityForm(
                      context,
                      initialProject: initialProject,
                    );
                    if (listing == null || !context.mounted) return;
                    onPublished?.call(listing);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: AppText(
                          context.l10n.workspaceopportunityPublished,
                        ),
                      ),
                    );
                  },
            style: hero
                ? FilledButton.styleFrom(
                    backgroundColor: orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  )
                : null,
            icon: Icon(allowed ? Icons.add : Icons.lock_outline),
            label: AppText(allowed ? 'Post an opportunity' : 'Verify to post'),
          ),
          if (account.companySubscriptionActive)
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: AppText(
                context.l10n.workspaceunlimitedOffersBusinessSuitePro,
                style: TextStyle(
                  fontSize: 12,
                  color: hero ? Colors.white : null,
                ),
              ),
            ),
        ],
      );
    },
  );
}

class _OpportunityDialog extends StatefulWidget {
  const _OpportunityDialog({required this.initialProject, this.existing});
  final bool initialProject;
  final Map<String, dynamic>? existing;
  @override
  State<_OpportunityDialog> createState() => _OpportunityDialogState();
}

class _OpportunityDialogState extends State<_OpportunityDialog> {
  final _form = GlobalKey<FormState>();
  final _fields = {
    for (final label in [
      'title',
      'description',
      'skills',
      'price',
      'deliverables',
      'requirements',
      'experience',
      'location',
    ])
      label: TextEditingController(),
  };
  static const _categories = [
    'Graphic design',
    'UI / UX design',
    'Illustration',
    'Motion design',
    'Photography',
    'Writing',
    'Marketing',
    'Development',
    'Other',
  ];
  static const _employmentTypes = {
    'full_time': 'Full time',
    'part_time': 'Part time',
    'freelance': 'Freelance',
    'contract': 'Contract',
  };
  late bool isProject = widget.initialProject;
  String category = 'Graphic design';
  String salaryPeriod = 'Monthly';
  String workMode = 'onsite';
  String employmentType = 'full_time';
  DateTime? deadline;
  bool saving = false;
  String? formError;
  int? quotaLimit;
  int? quotaUsed;
  int? remainingOffers;
  bool quotaLoaded = false;

  bool get editing => widget.existing != null;
  int? get amount => parseEgpMinor(_fields['price']!.text);
  String text(String key) => _fields[key]!.text.trim();
  List<String> get skills => text('skills')
      .split(RegExp(r'[,\n]'))
      .map((skill) => skill.trim())
      .where((skill) => skill.isNotEmpty)
      .toList();

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      isProject =
          existing.containsKey('deliverables') &&
          !existing.containsKey('employmentType');
      _fields['title']!.text = existing['title'] as String? ?? '';
      _fields['description']!.text = existing['description'] as String? ?? '';
      _fields['skills']!.text =
          (existing['skills'] as List<dynamic>? ?? const []).join(', ');
      final minor = existing['compensationMinor'] as int? ?? 0;
      _fields['price']!.text = minor == 0
          ? ''
          : (minor / 100)
                .toStringAsFixed(2)
                .replaceFirst(RegExp(r'\.?0+$'), '');
      _fields['deliverables']!.text = existing['deliverables'] as String? ?? '';
      _fields['requirements']!.text = existing['requirements'] as String? ?? '';
      _fields['experience']!.text = existing['experience'] as String? ?? '';
      _fields['location']!.text = existing['location'] as String? ?? '';
      category =
          existing['category'] as String? ??
          existing['specialty'] as String? ??
          category;
      if (!_categories.contains(category)) category = 'Other';
      salaryPeriod = existing['salaryPeriod'] as String? ?? salaryPeriod;
      workMode = existing['workMode'] as String? ?? workMode;
      employmentType = existing['employmentType'] as String? ?? employmentType;
      deadline = DateTime.tryParse(existing['deadline'] as String? ?? '');
    }
    _loadQuota();
  }

  Future<void> _loadQuota() async {
    try {
      final data = await ApiClient.instance.opportunityQuota();
      if (!mounted) return;
      setState(() {
        quotaLimit = data['limit'] as int?;
        quotaUsed = data['used'] as int?;
        remainingOffers = data['remainingWeeklyOffers'] as int?;
        quotaLoaded = true;
      });
    } catch (_) {
      if (mounted) setState(() => quotaLoaded = true);
    }
  }

  @override
  void dispose() {
    for (final field in _fields.values) {
      field.dispose();
    }
    super.dispose();
  }

  Map<String, dynamic> _body() {
    final account = AccountStore.instance;
    final organizationId = account.accountRole == AccountRole.company
        ? account.activeOrganizationId
        : null;
    final common = {
      'title': text('title'),
      'category': category,
      'description': text('description'),
      'skills': skills,
      'compensationMinor': amount,
      'deadline': deadline!.toIso8601String(),
      'experience': text('experience'),
      'requirements': text('requirements'),
      'workMode': workMode,
      'location': text('location'),
      if (organizationId != null) 'organizationId': organizationId,
    };
    if (isProject) {
      return {...common, 'deliverables': text('deliverables')};
    }
    return {
      ...common,
      'companyName': account.companyName.isNotEmpty
          ? account.companyName
          : account.accountName,
      'employmentType': employmentType,
      'salaryText': '',
      'salaryPeriod': salaryPeriod,
    };
  }

  Future<void> _submit() async {
    if (saving || !AccountStore.instance.canPublishOpportunities) return;
    if (!_form.currentState!.validate()) return;
    if (amount == null) {
      setState(() => formError = context.l10n.paymentsEnterValidPrice);
      return;
    }
    if (deadline == null) {
      setState(() => formError = context.l10n.workspaceSelectDeadlinePublish);
      return;
    }
    setState(() {
      saving = true;
      formError = null;
    });
    try {
      final existing = widget.existing;
      final listing = existing == null
          ? (isProject
                ? await ApiClient.instance.createProject(_body())
                : await ApiClient.instance.createJob(_body()))
          : (isProject
                ? await ApiClient.instance.updateProject(
                    existing['id'] as String,
                    _body(),
                  )
                : await ApiClient.instance.updateJob(
                    existing['id'] as String,
                    _body(),
                  ));
      if (!mounted) return;
      Navigator.pop(context, listing);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        formError = error.message;
        if (error.statusCode == 429) remainingOffers = 0;
      });
    } catch (_) {
      if (mounted) {
        setState(() => formError = context.l10n.noticeCouldNotSaveOpportunity);
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Widget _field(
    String key,
    String label, {
    int lines = 1,
    bool required = true,
    String? hint,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      key: ValueKey('opportunity-$key'),
      controller: _fields[key],
      maxLines: lines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        final trimmed = (value ?? '').trim();
        if (required && trimmed.isEmpty) return 'Required';
        if (key == 'description' && trimmed.length < 10) {
          return 'Add a little more detail';
        }
        if (key == 'skills' && skills.isEmpty) return 'Add at least one skill';
        return null;
      },
    ),
  );

  Widget _dropdown<T>({
    required String label,
    required T value,
    required Map<T, String> options,
    required ValueChanged<T> onChanged,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: DropdownButtonFormField<T>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: options.entries
          .map(
            (entry) =>
                DropdownMenuItem(value: entry.key, child: AppText(entry.value)),
          )
          .toList(),
      onChanged: saving
          ? null
          : (selected) {
              if (selected != null) onChanged(selected);
            },
    ),
  );

  @override
  Widget build(BuildContext context) => Dialog(
    insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: ListenableBuilder(
          listenable: AccountStore.instance,
          builder: (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: AppText(
                      editing ? 'Edit opportunity' : 'Publish an opportunity',
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        fontFamily: displayFont,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: saving ? null : () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    tooltip: context.l10n.profileclose,
                  ),
                ],
              ),
              if (!editing) ...[
                const SizedBox(height: 8),
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(
                      value: false,
                      label: AppText(context.l10n.workspacejobVacancy),
                    ),
                    ButtonSegment(
                      value: true,
                      label: AppText(context.l10n.workspacefreelanceProject),
                    ),
                  ],
                  selected: {isProject},
                  onSelectionChanged: saving
                      ? null
                      : (values) => setState(() {
                          isProject = values.first;
                          _fields['price']!.clear();
                          formError = null;
                        }),
                ),
              ],
              const SizedBox(height: 14),
              Flexible(
                child: SingleChildScrollView(
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _field(
                          'title',
                          isProject
                              ? context.l10n.profileProjectTitle
                              : context.l10n.profileJobTitle,
                        ),
                        _dropdown<String>(
                          label: context.l10n.opportunitySpecialty,
                          value: category,
                          options: {
                            for (final value in _categories) value: value,
                          },
                          onChanged: (value) =>
                              setState(() => category = value),
                        ),
                        _field(
                          'description',
                          isProject
                              ? context.l10n.opportunityProjectDescription
                              : context.l10n.opportunityJobDescription,
                          lines: 3,
                        ),
                        _field(
                          'skills',
                          context.l10n.opportunityRequiredSkills,
                          hint: context.l10n.opportunitySkillsHint,
                        ),
                        TextFormField(
                          key: const ValueKey('opportunity-price'),
                          controller: _fields['price'],
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: isProject
                                ? context
                                      .l10n
                                      .opportunityTotalProjectFeeRequired
                                : context.l10n.opportunitySalaryRequired,
                            hintText: context.l10n.sharedEgpHint,
                            prefixText: 'EGP ',
                            border: const OutlineInputBorder(),
                          ),
                          validator: (value) =>
                              parseEgpMinor(value ?? '') == null
                              ? 'Enter a valid positive price'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        if (!isProject) ...[
                          _dropdown<String>(
                            label: context.l10n.opportunitySalaryPeriod,
                            value: salaryPeriod,
                            options: const {
                              'Monthly': 'Monthly',
                              'Hourly': 'Hourly',
                              'Weekly': 'Weekly',
                              'Yearly': 'Yearly',
                            },
                            onChanged: (value) =>
                                setState(() => salaryPeriod = value),
                          ),
                          _dropdown<String>(
                            label: context.l10n.opportunityEmploymentType,
                            value: employmentType,
                            options: _employmentTypes,
                            onChanged: (value) =>
                                setState(() => employmentType = value),
                          ),
                        ],
                        _dropdown<String>(
                          label: context.l10n.jobsworkMode,
                          value: workMode,
                          options: const {
                            'remote': 'Remote',
                            'onsite': 'On-site',
                            'hybrid': 'Hybrid',
                          },
                          onChanged: (value) =>
                              setState(() => workMode = value),
                        ),
                        if (isProject) ...[
                          _field(
                            'deliverables',
                            context.l10n.opportunityExpectedDeliverables,
                            lines: 2,
                          ),
                          _field(
                            'requirements',
                            context.l10n.opportunityAdditionalRequirements,
                            lines: 2,
                            required: false,
                          ),
                          _field(
                            'experience',
                            context.l10n.opportunityExperienceLevel,
                            required: false,
                          ),
                          _field(
                            'location',
                            context.l10n.opportunityWorkLocation,
                            required: false,
                          ),
                        ] else ...[
                          _field(
                            'experience',
                            context.l10n.opportunityExperienceLevel,
                          ),
                          _field(
                            'location',
                            context.l10n.opportunityWorkLocation,
                            required: false,
                          ),
                          _field(
                            'requirements',
                            context.l10n.opportunityApplicationRequirements,
                            lines: 2,
                            required: false,
                          ),
                        ],
                        if (isProject && amount != null) ...[
                          AppText(context.l10n.totalProjectFee(egp(amount!))),
                          AppText(
                            context.l10n.commissionAmount(
                              egp(projectCommissionMinor(amount!)),
                            ),
                          ),
                          AppText(
                            context.l10n.freelancerNetEarnings(
                              egp(projectNetMinor(amount!)),
                            ),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 14),
                        ],
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final now = _today();
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: deadline ?? now,
                              firstDate: now,
                              lastDate: now.add(const Duration(days: 730)),
                            );
                            if (picked != null && mounted) {
                              setState(() => deadline = picked);
                            }
                          },
                          icon: const Icon(Icons.calendar_month),
                          label: AppText(
                            deadline == null
                                ? (isProject
                                      ? 'Project deadline'
                                      : 'Application deadline')
                                : MaterialLocalizations.of(
                                    context,
                                  ).formatMediumDate(deadline!),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (!AccountStore.instance.canPublishOpportunities)
                AppText(
                  context.l10n.workspaceonlyVerifiedIndividualHirersAnd,
                  style: const TextStyle(color: orange),
                )
              else if (quotaLoaded && remainingOffers != null)
                AppText(
                  remainingOffers == 0
                      ? context.l10n.workspaceWeeklyOfferLimit
                      : quotaUsed == null
                      ? context.l10n.workspaceOffersRemaining(
                          remainingOffers!,
                          quotaLimit ?? 5,
                        )
                      : context.l10n.workspaceOffersRemainingUsed(
                          remainingOffers!,
                          quotaLimit ?? 5,
                          quotaUsed!,
                        ),
                  style: TextStyle(
                    color: remainingOffers == 0 ? orange : null,
                    fontSize: 12,
                  ),
                ),
              if (formError != null)
                AppText(formError!, style: const TextStyle(color: orange)),
              const SizedBox(height: 10),
              FilledButton(
                key: const ValueKey('publish-opportunity'),
                onPressed:
                    saving ||
                        amount == null ||
                        !AccountStore.instance.canPublishOpportunities ||
                        remainingOffers == 0
                    ? null
                    : _submit,
                child: AppText(
                  saving
                      ? context.l10n.workspacePublishing
                      : editing
                      ? 'Save changes'
                      : 'Publish opportunity',
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

DateTime _today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}
