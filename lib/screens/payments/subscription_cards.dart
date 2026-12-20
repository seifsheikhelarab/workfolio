part of '../payments_screen.dart';

class _SubscriptionCard extends StatelessWidget {
  const _SubscriptionCard({
    required this.subscription,
    required this.organizationId,
    required this.onCheckout,
  });

  final Map<String, dynamic>? subscription;
  final String? organizationId;
  final ValueChanged<PaymentQuote> onCheckout;

  @override
  Widget build(BuildContext context) {
    final active = subscription?['active'] == true;
    final status = subscription?['status'] as String? ?? 'none';
    final expiresAt = DateTime.tryParse(
      subscription?['expiresAt'] as String? ?? '',
    );
    final amount =
        (subscription?['amountMinor'] as num?)?.toInt() ??
        businessSuiteAnnualMinor;
    final canManage = AccountStore.instance.canManageCompany;
    return CardBox(
      key: const ValueKey('company-subscription-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.business_outlined, color: sky, size: 30),
              SizedBox(width: 12),
              Expanded(
                child: AppText(
                  businessSuiteName,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppText('${egp(amount)} / year'),
          AppText(
            active
                ? 'Active until ${expiresAt == null ? 'the server term end' : DateFormat.yMMMd().format(expiresAt)}'
                : status == 'none'
                ? 'Not subscribed'
                : 'Status: $status',
            style: TextStyle(color: active ? sky : orange),
          ),
          if (!canManage) ...[
            const SizedBox(height: 6),
            const AppText(
              'Only company owners and admins can manage the subscription.',
              style: TextStyle(fontSize: 12),
            ),
          ] else ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const ValueKey('subscription-checkout'),
              onPressed: active || organizationId == null
                  ? null
                  : () => onCheckout(
                      companyQuote(
                        organizationId: organizationId,
                        amountMinor: amount,
                      ),
                    ),
              icon: const Icon(Icons.payments_outlined),
              label: AppText(
                active ? 'Subscription active' : 'Pay annual subscription',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SponsoredJobsCard extends StatelessWidget {
  const _SponsoredJobsCard({this.launcher});

  final CheckoutLauncher? launcher;

  @override
  Widget build(BuildContext context) => CardBox(
    key: const ValueKey('sponsored-jobs-card'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.campaign_outlined, color: sky, size: 30),
            SizedBox(width: 12),
            Expanded(
              child: AppText(
                'Sponsored job advertisements',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const AppText(
          'Feature an open job in the feed. Sponsorship is purchased per job and activated after the provider confirms payment.',
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          key: const ValueKey('sponsor-jobs'),
          onPressed: () => showSponsorJobPicker(context, launcher: launcher),
          icon: const Icon(Icons.campaign_outlined),
          label: const AppText('Sponsor a job'),
        ),
      ],
    ),
  );
}
