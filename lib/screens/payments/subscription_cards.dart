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
          AppText(context.l10n.perYear(egp(amount))),
          AppText(
            active
                ? expiresAt == null
                      ? context.l10n.paymentsActiveUntilServerTermEnd
                      : context.l10n.paymentsActiveUntil(
                          DateFormat.yMMMd(
                            Localizations.localeOf(context).toString(),
                          ).format(expiresAt),
                        )
                : status == 'none'
                ? context.l10n.paymentsNotSubscribed
                : context.l10n.paymentsStatus(
                    localizedEnumLabel(context, status),
                  ),
            style: TextStyle(color: active ? sky : orange),
          ),
          if (!canManage) ...[
            const SizedBox(height: 6),
            AppText(
              context.l10n.companyonlyCompanyOwnersAndAdmins,
              style: const TextStyle(fontSize: 12),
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
        Row(
          children: [
            const Icon(Icons.campaign_outlined, color: sky, size: 30),
            const SizedBox(width: 12),
            Expanded(
              child: AppText(
                context.l10n.hiringsponsoredJobAdvertisements,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        AppText(context.l10n.paymentsfeatureAnOpenJobIn),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          key: const ValueKey('sponsor-jobs'),
          onPressed: () => showSponsorJobPicker(context, launcher: launcher),
          icon: const Icon(Icons.campaign_outlined),
          label: AppText(context.l10n.paymentssponsorAJob),
        ),
      ],
    ),
  );
}
