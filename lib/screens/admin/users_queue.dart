part of '../admin_screen.dart';

// ---------------------------------------------------------------------------
// User moderation.
// ---------------------------------------------------------------------------

class AdminUserModeration extends StatefulWidget {
  const AdminUserModeration({super.key});

  @override
  State<AdminUserModeration> createState() => _AdminUserModerationState();
}

class _AdminUserModerationState extends State<AdminUserModeration> {
  final _userId = TextEditingController();
  final _reason = TextEditingController();
  String _action = 'ban';
  String _duration = 'permanent';
  bool _busy = false;
  String? _error;
  Map<String, dynamic>? _result;

  static const _durations = <(String, int?)>[
    ('permanent', null),
    ('7 days', 7),
    ('30 days', 30),
    ('90 days', 90),
  ];

  @override
  void dispose() {
    _userId.dispose();
    _reason.dispose();
    super.dispose();
  }

  int? get _expiresInDays => switch (_duration) {
    '7 days' => 7,
    '30 days' => 30,
    '90 days' => 90,
    _ => null,
  };

  Future<void> _submit() async {
    final id = _userId.text.trim();
    if (id.isEmpty) {
      setState(() => _error = 'Enter the user id.');
      return;
    }
    final ban = _action == 'ban';
    final days = ban ? _expiresInDays : null;
    final confirmed = await _confirmAdminAction(
      context,
      title: ban
          ? days == null
                ? 'Ban this user?'
                : 'Suspend this user for $days days?'
          : 'Unban this user?',
      message: ban
          ? 'The user is signed out of app access until '
                '${days == null ? 'an admin unbans them' : 'the suspension expires'}. '
                'The reason is stored on the account.'
          : 'The ban is lifted and the user can sign in again.',
      confirmLabel: ban ? (days == null ? 'Ban' : 'Suspend') : 'Unban',
      destructive: ban,
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
      _result = null;
    });
    try {
      final result = await ApiClient.instance.adminModerateUser(
        id,
        action: _action,
        reason: _reason.text.trim(),
        expiresInDays: days,
      );
      if (!mounted) return;
      setState(() {
        _result = result;
        _busy = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _adminError(error);
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => CardBox(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppText(
          'Ban, suspend or unban a user',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        const AppText(
          'The server moderates by user id: open a profile, a report or a '
          'safety alert to find it. Suspending is a ban with an expiry.',
          style: TextStyle(fontSize: 12),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('moderation-user-id'),
          controller: _userId,
          decoration: const InputDecoration(
            labelText: 'User id',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                key: const ValueKey('moderation-action'),
                initialValue: _action,
                decoration: const InputDecoration(
                  labelText: 'Action',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'ban',
                    child: AppText('Ban / suspend'),
                  ),
                  DropdownMenuItem(value: 'unban', child: AppText('Unban')),
                ],
                onChanged: (value) => setState(() => _action = value ?? 'ban'),
              ),
            ),
            if (_action == 'ban') ...[
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: const ValueKey('moderation-duration'),
                  initialValue: _duration,
                  decoration: const InputDecoration(
                    labelText: 'Duration',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final option in _durations)
                      DropdownMenuItem(
                        value: option.$1,
                        child: AppText(option.$1),
                      ),
                  ],
                  onChanged: (value) =>
                      setState(() => _duration = value ?? 'permanent'),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          key: const ValueKey('moderation-reason'),
          controller: _reason,
          maxLength: 500,
          decoration: const InputDecoration(
            labelText: 'Reason (stored on the account)',
            border: OutlineInputBorder(),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          AppText(_error!, style: const TextStyle(color: orange)),
        ],
        if (_result != null) ...[
          const SizedBox(height: 8),
          AppText(
            _result!['banned'] == true
                ? 'User banned: ${_result!['banReason'] ?? ''}'
                : 'User is not banned.',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          if (_result!['banExpires'] != null)
            AppText('Expires ${_adminDate(_result!['banExpires'])}'),
        ],
        const SizedBox(height: 10),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton.icon(
            key: const ValueKey('moderation-submit'),
            onPressed: _busy ? null : _submit,
            icon: const Icon(Icons.manage_accounts_outlined, size: 18),
            label: const AppText('Apply moderation'),
          ),
        ),
      ],
    ),
  );
}
