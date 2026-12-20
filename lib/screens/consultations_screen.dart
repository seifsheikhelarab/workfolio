import 'package:flutter/material.dart';
import '../data/account_store.dart';
import '../data/api_client.dart';
import '../widgets/common.dart';

class Consultation {
  Consultation({
    this.id = '',
    required this.subject,
    required this.category,
    required this.question,
    required this.submitted,
    this.attachment,
    this.response,
    this.responded,
  });
  final String id;
  final String subject, category, question;
  final DateTime submitted;
  final String? attachment;
  String? response;
  DateTime? responded;
  bool get answered => response != null;
}

class ConsultationsPage extends StatefulWidget {
  const ConsultationsPage({super.key});
  @override
  State<ConsultationsPage> createState() => _ConsultationsPageState();
}

class _ConsultationsPageState extends State<ConsultationsPage> {
  List<Consultation> items = [];
  bool _loading = true;
  String? _error;
  bool admin = false;
  bool? filter;
  Consultation? selected;

  @override
  void initState() {
    super.initState();
    _loadMine();
  }

  Future<void> _loadMine() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await ApiClient.instance.consultations();
      final list = (data['data'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>();
      if (!mounted) return;
      setState(() {
        items
          ..clear()
          ..addAll(list.map(_fromServer));
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = context.l10n.noticeCouldNotLoadConsultations;
        });
      }
    }
  }

  Future<void> _loadAdmin() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await ApiClient.instance.adminConsultations();
      final list = (data['data'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>();
      if (!mounted) return;
      setState(() {
        items
          ..clear()
          ..addAll(list.map(_fromServer));
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = context.l10n.noticeCouldNotLoadConsultationDashboard;
        });
      }
    }
  }

  Consultation _fromServer(Map<String, dynamic> json) => Consultation(
    id: json['id'] as String? ?? '',
    subject: json['subject'] as String? ?? '',
    category: _displayCategory(json['category'] as String? ?? 'other'),
    question: json['question'] as String? ?? '',
    submitted:
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    attachment: json['attachmentKey'] as String?,
    response: json['response'] as String?,
    responded: DateTime.tryParse(json['respondedAt'] as String? ?? ''),
  );

  String _displayCategory(String value) => switch (value) {
    'career_guidance' => 'Career guidance',
    'contracts_payments' => context.l10n.workspaceContractsPayments,
    'profile_portfolio' => context.l10n.profileAndPortfolio,
    'platform_support' => 'Platform support',
    _ => 'Other',
  };

  String _serverCategory(String value) {
    if (value == 'Career guidance') return 'career_guidance';
    if (value == context.l10n.workspaceContractsPayments) {
      return 'contracts_payments';
    }
    if (value == context.l10n.profileAndPortfolio) return 'profile_portfolio';
    if (value == 'Platform support') return 'platform_support';
    return 'other';
  }

  @override
  Widget build(BuildContext context) {
    if (selected != null) return _details(selected!);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          admin
                              ? 'Admin Consultation Dashboard'
                              : 'Consultations',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color:
                                (Theme.of(context).brightness == Brightness.dark
                                ? canvas
                                : navy),
                            fontFamily: displayFont,
                          ),
                        ),
                        const SizedBox(height: 5),
                        AppText(
                          admin
                              ? context.l10n.consultReviewQuestions
                              : context.l10n.consultGetGuidance,
                          style: TextStyle(
                            color:
                                (Theme.of(context).brightness == Brightness.dark
                                ? orange
                                : Colors.black54),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (AccountStore.instance.isAdmin)
                    OutlinedButton.icon(
                      key: const ValueKey('consultations-dashboard-toggle'),
                      onPressed: () {
                        setState(() {
                          admin = !admin;
                          filter = null;
                        });
                        if (admin) {
                          _loadAdmin();
                        } else {
                          _loadMine();
                        }
                      },
                      icon: Icon(
                        admin
                            ? Icons.person_outline
                            : Icons.admin_panel_settings_outlined,
                      ),
                      label: AppText(
                        admin ? 'My consultations' : 'Team dashboard',
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              if (!admin)
                Row(
                  children: [
                    AppText(
                      context.l10n.consultmyConsultations,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? canvas
                            : ink),
                      ),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: _newConsultation,
                      icon: const Icon(Icons.add),
                      label: AppText(context.l10n.consultnewConsultation),
                    ),
                  ],
                )
              else
                Wrap(
                  spacing: 8,
                  children: [
                    _filter('All', null),
                    _filter('Pending', false),
                    _filter('Answered', true),
                  ],
                ),
              const SizedBox(height: 14),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Expanded(child: AppText(_error!)),
                      TextButton(
                        onPressed: admin ? _loadAdmin : _loadMine,
                        child: AppText(context.l10n.commonRetry),
                      ),
                    ],
                  ),
                ),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.all(28),
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                for (final item
                    in items
                        .where(
                          (i) =>
                              !admin || filter == null || i.answered == filter,
                        )
                        .toList()
                        .reversed)
                  _card(item),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filter(String label, bool? value) => ChoiceChip(
    label: AppText(label),
    selected: filter == value,
    onSelected: (_) => setState(() => filter = value),
    selectedColor: Theme.of(context).brightness == Brightness.dark
        ? navy
        : const Color(0xffe5edf8),
  );
  Widget _card(Consultation item) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: GlassSurface(
      radius: 16,
      padding: EdgeInsets.zero,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: item.answered
              ? const Color(0xffe8f4ec)
              : const Color(0xfffff0e8),
          child: Icon(
            item.answered ? Icons.check : Icons.schedule,
            color: item.answered ? Colors.green : orange,
          ),
        ),
        title: AppText(
          item.subject,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: (Theme.of(context).brightness == Brightness.dark
                ? canvas
                : ink),
          ),
        ),
        subtitle: AppText('${item.category}  ·  ${_date(item.submitted)}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _status(item.answered),
            const Icon(Icons.chevron_right, size: 19),
          ],
        ),
        onTap: () => setState(() => selected = item),
      ),
    ),
  );
  Widget _status(bool done) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: done ? const Color(0xffe8f4ec) : const Color(0xfffff0e8),
      borderRadius: BorderRadius.circular(20),
    ),
    child: AppText(
      done ? 'Answered' : 'Pending',
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: done ? Colors.green : const Color(0xffb95026),
      ),
    ),
  );

  Widget _details(Consultation item) {
    final response = TextEditingController();
    return StatefulBuilder(
      builder: (context, refresh) => SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextButton.icon(
                  onPressed: () => setState(() => selected = null),
                  icon: const Icon(Icons.arrow_back),
                  label: AppText(admin ? 'Dashboard' : 'My consultations'),
                ),
                Row(
                  children: [
                    Expanded(
                      child: AppText(
                        item.subject,
                        style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w800,
                          color:
                              (Theme.of(context).brightness == Brightness.dark
                              ? canvas
                              : navy),
                          fontFamily: displayFont,
                        ),
                      ),
                    ),
                    _status(item.answered),
                  ],
                ),
                const SizedBox(height: 18),
                _panel([
                  _field('Category', item.category),
                  _field('Submission date', _date(item.submitted)),
                  _field(
                    'Current status',
                    item.answered ? 'Answered' : 'Pending',
                  ),
                  _field('Original question', item.question),
                  if (item.attachment != null)
                    _field('Attachment', item.attachment!),
                ]),
                if (item.answered)
                  _panel([
                    AppText(
                      context.l10n.consultteamResponse,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? canvas
                            : navy),
                      ),
                    ),
                    const SizedBox(height: 10),
                    AppText(
                      item.response!,
                      style: TextStyle(
                        height: 1.5,
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? canvas
                            : ink),
                      ),
                    ),
                    const SizedBox(height: 12),
                    AppText(
                      'Response date · ${_date(item.responded!)}',
                      style: TextStyle(
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? orange
                            : Colors.black54),
                        fontSize: 12,
                      ),
                    ),
                  ])
                else ...[
                  _panel([
                    AppText(
                      admin ? 'Pending response' : 'Consultation status',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? canvas
                            : navy),
                      ),
                    ),
                    const SizedBox(height: 8),
                    AppText(
                      admin
                          ? context.l10n.consultReadAndRespond
                          : context.l10n.consultTeamNotAnswered,
                      style: TextStyle(
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? orange
                            : Colors.black54),
                      ),
                    ),
                  ]),
                  if (admin)
                    _panel([
                      AppText(
                        context.l10n.consultwriteAResponse,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color:
                              (Theme.of(context).brightness == Brightness.dark
                              ? canvas
                              : navy),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: response,
                        minLines: 4,
                        maxLines: 8,
                        decoration: InputDecoration(
                          hintText: context.l10n.consultResponseHint,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.icon(
                          onPressed: () async {
                            final text = response.text.trim();
                            if (text.isEmpty) return;
                            final messenger = ScaffoldMessenger.of(context);
                            final l10n = context.l10n;
                            try {
                              final data = await ApiClient.instance
                                  .answerConsultation(item.id, text);
                              setState(() {
                                item.response =
                                    data['response'] as String? ?? text;
                                item.responded =
                                    DateTime.tryParse(
                                      data['respondedAt'] as String? ?? '',
                                    ) ??
                                    DateTime.now();
                              });
                            } on ApiException catch (error) {
                              messenger.showSnackBar(
                                SnackBar(content: AppText(error.message)),
                              );
                            } catch (_) {
                              messenger.showSnackBar(
                                SnackBar(
                                  content: AppText(l10n.serverUnreachable),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.send),
                          label: AppText(context.l10n.consultsubmitResponse),
                        ),
                      ),
                    ]),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _panel(List<Widget> children) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: GlassSurface(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    ),
  );
  Widget _field(String title, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          title,
          style: TextStyle(
            fontSize: 12,
            color: (Theme.of(context).brightness == Brightness.dark
                ? orange
                : Colors.black54),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        AppText(
          value,
          style: TextStyle(
            color: (Theme.of(context).brightness == Brightness.dark
                ? canvas
                : ink),
            height: 1.45,
          ),
        ),
      ],
    ),
  );
  Future<void> _newConsultation() async {
    final result = await showDialog<Consultation>(
      context: context,
      builder: (_) => const _NewDialog(),
    );
    if (result == null) return;
    try {
      await ApiClient.instance.createConsultation(
        category: _serverCategory(result.category),
        subject: result.subject,
        question: result.question,
      );
      await _loadMine();
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText(error.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: AppText(context.l10n.serverUnreachable)),
      );
    }
  }

  String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}

class _NewDialog extends StatefulWidget {
  const _NewDialog();
  @override
  State<_NewDialog> createState() => _NewDialogState();
}

class _NewDialogState extends State<_NewDialog> {
  final subject = TextEditingController(), question = TextEditingController();
  List<String> get categories => [
    'Career guidance',
    context.l10n.workspaceContractsPayments,
    context.l10n.profileAndPortfolio,
    'Platform support',
    'Other',
  ];
  String category = 'Career guidance';
  String? attachment;
  @override
  void dispose() {
    subject.dispose();
    question.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: AppText(context.l10n.consultnewConsultation),
    content: SizedBox(
      width: 480,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: category,
              decoration: InputDecoration(
                labelText: context.l10n.consultCategory,
              ),
              items: categories
                  .map((c) => DropdownMenuItem(value: c, child: AppText(c)))
                  .toList(),
              onChanged: (v) => setState(() => category = v!),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: subject,
              decoration: InputDecoration(
                labelText: context.l10n.subject,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: question,
              minLines: 4,
              maxLines: 7,
              decoration: InputDecoration(
                labelText: context.l10n.consultYourQuestion,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: null,
                icon: const Icon(Icons.attach_file),
                label: AppText(context.l10n.consultattachmentsComingSoon),
              ),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: AppText(context.l10n.commonCancel),
      ),
      FilledButton(
        onPressed: () {
          if (subject.text.trim().isEmpty || question.text.trim().isEmpty) {
            return;
          }
          Navigator.pop(
            context,
            Consultation(
              subject: subject.text.trim(),
              category: category,
              question: question.text.trim(),
              submitted: DateTime.now(),
              attachment: attachment,
            ),
          );
        },
        child: AppText(context.l10n.consultsubmitRequest),
      ),
    ],
  );
}
