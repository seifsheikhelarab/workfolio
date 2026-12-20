part of '../admin_screen.dart';

// ---------------------------------------------------------------------------
// Consultations queue.
// ---------------------------------------------------------------------------

class AdminConsultationsQueue extends StatefulWidget {
  const AdminConsultationsQueue({super.key});

  @override
  State<AdminConsultationsQueue> createState() =>
      _AdminConsultationsQueueState();
}

class _AdminConsultationsQueueState extends State<AdminConsultationsQueue> {
  String? _status;
  List<Map<String, dynamic>> _items = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await ApiClient.instance.adminConsultations(status: _status);
      final items = (data['data'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>();
      if (!mounted) return;
      setState(() {
        _items = items;
        _error = null;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _adminError(context, error);
        _loading = false;
      });
    }
  }

  Future<void> _answer(Map<String, dynamic> item) async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => _ConsultationAnswerDialog(item: item),
    );
    if (changed == true) await _load();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AppText(
        context.l10n.adminquestionsSentToTheWorkfolio,
        style: const TextStyle(fontSize: 13),
      ),
      const SizedBox(height: 10),
      _QueueFilters(
        options: const [
          ('All', null),
          ('Pending', 'pending'),
          ('Answered', 'answered'),
        ],
        selected: _status,
        onSelected: (value) {
          setState(() => _status = value);
          _load();
        },
      ),
      const SizedBox(height: 14),
      _QueueBody(
        loading: _loading,
        error: _error,
        onRetry: _load,
        empty: context.l10n.consultNoConsultationsFilter,
        children: [
          for (final item in _items)
            CardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AppText(
                          item['subject'] as String? ?? 'Consultation',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _StatusChip(item['status'] as String? ?? 'pending'),
                    ],
                  ),
                  const SizedBox(height: 5),
                  AppText(
                    context.l10n.metaPair(
                      _adminTitle(context, item['category'] as String? ?? ''),
                      _adminDate(context, item['createdAt']),
                    ),
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  AppText(
                    item['question'] as String? ?? '',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if ((item['response'] as String? ?? '').isNotEmpty)
                    AppText(
                      context.l10n.adminAnswerValue(item['response'] as String),
                      style: const TextStyle(fontSize: 12),
                    ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: OutlinedButton.icon(
                      key: ValueKey('consultation-open-${item['id']}'),
                      onPressed: () => _answer(item),
                      icon: const Icon(Icons.reply_outlined, size: 18),
                      label: AppText(
                        item['status'] == 'answered' ? 'View' : 'Answer',
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ],
  );
}

class _ConsultationAnswerDialog extends StatefulWidget {
  const _ConsultationAnswerDialog({required this.item});
  final Map<String, dynamic> item;

  @override
  State<_ConsultationAnswerDialog> createState() =>
      _ConsultationAnswerDialogState();
}

class _ConsultationAnswerDialogState extends State<_ConsultationAnswerDialog> {
  final _response = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _response.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _response.text.trim();
    if (text.isEmpty) return;
    final confirmed = await _confirmAdminAction(
      context,
      title: context.l10n.adminSendAnswerConfirm,
      message: context.l10n.adminConsultationAnsweredNotice,
      confirmLabel: 'Send answer',
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ApiClient.instance.answerConsultation(
        widget.item['id'] as String,
        text,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = _adminError(context, error);
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: AppText(
      widget.item['subject'] as String? ?? context.l10n.enumConsultation,
    ),
    content: SizedBox(
      width: 560,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(widget.item['question'] as String? ?? ''),
            const Divider(height: 22),
            if ((widget.item['response'] as String? ?? '').isNotEmpty)
              AppText(
                context.l10n.adminExistingAnswer(
                  widget.item['response'] as String,
                ),
              )
            else
              TextField(
                key: const ValueKey('consultation-response'),
                controller: _response,
                minLines: 4,
                maxLines: 8,
                maxLength: 4000,
                decoration: InputDecoration(
                  labelText: context.l10n.adminResponse,
                  border: const OutlineInputBorder(),
                ),
              ),
            if (_error != null)
              AppText(_error!, style: const TextStyle(color: orange)),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: AppText(context.l10n.profileclose),
      ),
      if ((widget.item['response'] as String? ?? '').isEmpty)
        FilledButton(
          key: const ValueKey('consultation-answer-confirm'),
          onPressed: _busy ? null : _submit,
          child: AppText(context.l10n.adminsendAnswer),
        ),
    ],
  );
}
