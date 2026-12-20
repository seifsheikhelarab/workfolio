import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/account_store.dart';
import '../data/api_client.dart';
import '../data/payment_data.dart';
import '../widgets/common.dart';

part 'admin/shared.dart';
part 'admin/verification_queue.dart';
part 'admin/reports_queue.dart';
part 'admin/feedback_queue.dart';
part 'admin/disputes_queue.dart';
part 'admin/payouts_queue.dart';
part 'admin/safety_queue.dart';
part 'admin/consultations_queue.dart';
part 'admin/users_queue.dart';

/// Admin console: the platform moderation queues.
///
/// Every queue calls `/api/v1/admin/*`; the server is the authority and answers
/// 403 for non-admins. The section is only linked for [AccountRole.platformAdmin]
/// and the page also guards itself, so a stale navigation state cannot render
/// admin data to anyone else.
class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  static const _queues = <(String, String, IconData)>[
    ('verification', 'Verification', Icons.verified_user_outlined),
    ('reports', 'Reports', Icons.flag_outlined),
    ('feedback', 'Feedback', Icons.feedback_outlined),
    ('disputes', 'Disputes', Icons.gavel_outlined),
    ('payouts', 'Payouts', Icons.account_balance_wallet_outlined),
    ('safety', 'Chat safety', Icons.shield_outlined),
    ('consultations', 'Consultations', Icons.support_agent_rounded),
    ('users', 'Users', Icons.manage_accounts_outlined),
  ];

  String _selected = 'verification';

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AccountStore.instance,
    builder: (context, _) {
      if (!AccountStore.instance.isAdmin) {
        return const PageFrame(
          child: CardBox(
            key: ValueKey('admin-access-denied'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  'Admin access required',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 8),
                AppText(
                  'This area is restricted to platform administrators. '
                  'You do not have permission to view admin screens or data.',
                ),
              ],
            ),
          ),
        );
      }
      return PageFrame(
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
                        'Admin console',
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
                      const AppText(
                        'Moderation queues. Sensitive actions ask for confirmation '
                        'and a reason, and the server records the reviewer.',
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final queue in _queues)
                  ChoiceChip(
                    key: ValueKey('admin-queue-${queue.$1}'),
                    avatar: Icon(queue.$3, size: 17),
                    label: AppText(queue.$2),
                    selected: _selected == queue.$1,
                    onSelected: (_) => setState(() => _selected = queue.$1),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            switch (_selected) {
              'reports' => const AdminReportsQueue(),
              'feedback' => const AdminFeedbackQueue(),
              'disputes' => const AdminDisputesQueue(),
              'payouts' => const AdminPayoutsQueue(),
              'safety' => const AdminSafetyAlertsQueue(),
              'consultations' => const AdminConsultationsQueue(),
              'users' => const AdminUserModeration(),
              _ => const AdminVerificationQueue(),
            },
          ],
        ),
      );
    },
  );
}
