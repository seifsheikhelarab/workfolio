part of '../admin_screen.dart';

// ---------------------------------------------------------------------------
// Feedback queue.
// ---------------------------------------------------------------------------

class AdminFeedbackQueue extends StatefulWidget {
  const AdminFeedbackQueue({super.key});

  @override
  State<AdminFeedbackQueue> createState() => _AdminFeedbackQueueState();
}

class _AdminFeedbackQueueState extends State<AdminFeedbackQueue> {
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
      final items = await ApiClient.instance.adminFeedback(status: _status);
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

  Future<void> _triage(Map<String, dynamic> item) async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => _FeedbackTriageDialog(item: item),
    );
    if (changed == true) await _load();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AppText(
        context.l10n.adminproductFeedbackSubmittedByUsers,
        style: const TextStyle(fontSize: 13),
      ),
      const SizedBox(height: 10),
      _QueueFilters(
        options: const [
          ('All', null),
          ('Open', 'open'),
          ('Triaged', 'triaged'),
          ('Resolved', 'resolved'),
          ('Dismissed', 'dismissed'),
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
        empty: context.l10n.adminNoFeedbackFilter,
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
                          item['subject'] as String? ?? 'Feedback',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _StatusChip(item['status'] as String? ?? 'open'),
                    ],
                  ),
                  const SizedBox(height: 5),
                  AppText(
                    context.l10n.metaTriple(
                      _adminTitle(context, item['type'] as String? ?? ''),
                      '${item['userName'] ?? item['userEmail'] ?? context.l10n.commonGuest}',
                      _adminDate(context, item['createdAt']),
                    ),
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  AppText(
                    item['body'] as String? ?? '',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if ((item['reviewNote'] as String? ?? '').isNotEmpty)
                    AppText(
                      context.l10n.adminReviewNoteValue(
                        item['reviewNote'] as String,
                      ),
                      style: const TextStyle(fontSize: 12),
                    ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: OutlinedButton.icon(
                      key: ValueKey('feedback-open-${item['id']}'),
                      onPressed: () => _triage(item),
                      icon: const Icon(Icons.rate_review_outlined, size: 18),
                      label: AppText(context.l10n.admintriage),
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

class _FeedbackTriageDialog extends StatefulWidget {
  const _FeedbackTriageDialog({required this.item});
  final Map<String, dynamic> item;

  @override
  State<_FeedbackTriageDialog> createState() => _FeedbackTriageDialogState();
}

class _FeedbackTriageDialogState extends State<_FeedbackTriageDialog> {
  final _note = TextEditingController();
  late String _status = widget.item['status'] as String? ?? 'open';
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ApiClient.instance.adminTriageFeedback(
        widget.item['id'] as String,
        status: _status,
        note: _note.text.trim(),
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
  Widget build(BuildContext context) {
    final item = widget.item;
    return AlertDialog(
      title: AppText(item['subject'] as String? ?? context.l10n.commonFeedback),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailRow(
                'From',
                item['userName'] as String? ?? context.l10n.commonGuest,
              ),
              _DetailRow('Email', item['userEmail'] as String? ?? '—'),
              _DetailRow(
                'Type',
                _adminTitle(context, item['type'] as String? ?? ''),
              ),
              const SizedBox(height: 6),
              AppText(item['body'] as String? ?? ''),
              const Divider(height: 22),
              DropdownButtonFormField<String>(
                key: const ValueKey('feedback-status'),
                initialValue: _status,
                decoration: InputDecoration(
                  labelText: context.l10n.adminStatus,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'open',
                    child: AppText(context.l10n.adminopen),
                  ),
                  DropdownMenuItem(
                    value: 'triaged',
                    child: AppText(context.l10n.admintriaged),
                  ),
                  DropdownMenuItem(
                    value: 'resolved',
                    child: AppText(context.l10n.adminresolved),
                  ),
                  DropdownMenuItem(
                    value: 'dismissed',
                    child: AppText(context.l10n.admindismissed),
                  ),
                ],
                onChanged: (value) => setState(() => _status = value ?? 'open'),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const ValueKey('feedback-note'),
                controller: _note,
                maxLength: 2000,
                minLines: 2,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: context.l10n.adminReviewNote,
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
          child: AppText(context.l10n.commonCancel),
        ),
        FilledButton(
          key: const ValueKey('feedback-confirm'),
          onPressed: _busy ? null : _submit,
          child: AppText(context.l10n.adminsaveTriage),
        ),
      ],
    );
  }
}
