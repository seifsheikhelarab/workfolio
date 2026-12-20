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
      setState(() => _error = context.l10n.adminEnterUserId);
      return;
    }
    final ban = _action == 'ban';
    final days = ban ? _expiresInDays : null;
    final confirmed = await _confirmAdminAction(
      context,
      title: ban
          ? days == null
                ? context.l10n.adminBanUserConfirm
                : context.l10n.adminSuspendUserDays(days)
          : context.l10n.adminUnbanUserConfirm,
      message: ban
          ? days == null
                ? context.l10n.adminBanMessagePermanent
                : context.l10n.adminBanMessageDays
          : context.l10n.adminBanLifted,
      confirmLabel: ban
          ? (days == null
                ? context.l10n.adminBanLabel
                : context.l10n.adminSuspendLabel)
          : context.l10n.adminunban,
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
        _error = _adminError(context, error);
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => CardBox(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          context.l10n.adminbanSuspendOrUnbanA,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
          decoration: InputDecoration(
            labelText: context.l10n.adminUserId,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                key: const ValueKey('moderation-action'),
                initialValue: _action,
                decoration: InputDecoration(
                  labelText: context.l10n.adminAction,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'ban',
                    child: AppText(context.l10n.adminbanSuspend),
                  ),
                  DropdownMenuItem(
                    value: 'unban',
                    child: AppText(context.l10n.adminunban),
                  ),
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
                  decoration: InputDecoration(
                    labelText: context.l10n.adminDuration,
                    border: const OutlineInputBorder(),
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
          decoration: InputDecoration(
            labelText: context.l10n.adminReasonStored,
            border: const OutlineInputBorder(),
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
                ? context.l10n.adminUserBannedReason(
                    '${_result!['banReason'] ?? ''}',
                  )
                : context.l10n.adminUserNotBanned,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          if (_result!['banExpires'] != null)
            AppText(
              context.l10n.adminBanExpires(
                _adminDate(context, _result!['banExpires']),
              ),
            ),
        ],
        const SizedBox(height: 10),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton.icon(
            key: const ValueKey('moderation-submit'),
            onPressed: _busy ? null : _submit,
            icon: const Icon(Icons.manage_accounts_outlined, size: 18),
            label: AppText(context.l10n.adminapplyModeration),
          ),
        ),
      ],
    ),
  );
}
