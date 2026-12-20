import 'package:flutter/material.dart';

import '../../data/account_store.dart';
import '../../data/business_suite.dart';
import '../../data/payment_data.dart';
import '../../widgets/common.dart';
import '../payments_screen.dart';

/// Business Suite Pro pricing and checkout for company accounts.
class CompanySubscriptionCard extends StatelessWidget {
  const CompanySubscriptionCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AccountStore.instance,
      builder: (context, _) {
        final account = AccountStore.instance;
        if (account.accountType != 'Company') {
          return const SizedBox.shrink();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            const Divider(),
            const AppText(
              'Business Suite Pro',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            AppText(
              '${egp(account.companySubscription.amountMinor ?? businessSuiteAnnualMinor)} / year',
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            AppText(
              account.companySubscriptionActive
                  ? 'Active · Business Suite Pro'
                  : account.isVerified
                  ? 'Awaiting payment · ${account.companySubscription.status}'
                  : 'Locked · legal approval required',
            ),
            const AppText(
              'Exclusive hiring dashboard, unlimited posts and offers, candidate recommendations and full project team matching.',
            ),
            const SizedBox(height: 10),
            AppText(
              'Subscription start: ${account.companySubscription.startsAt == null ? '—' : MaterialLocalizations.of(context).formatMediumDate(account.companySubscription.startsAt!)}',
            ),
            AppText(
              account.companySubscriptionExpiresAt == null
                  ? 'Expiration / renewal: —'
                  : 'Expiration / renewal: ${MaterialLocalizations.of(context).formatMediumDate(account.companySubscriptionExpiresAt!)}',
            ),
            const SizedBox(height: 10),
            if (account.canManageCompany)
              FilledButton.icon(
                key: const ValueKey('profile-subscription-checkout'),
                onPressed: account.companySubscriptionActive
                    ? null
                    : () => openPaymentCheckout(
                        context,
                        companyQuote(
                          organizationId:
                              account.activeOrganizationId ??
                              account.company?.id,
                          amountMinor:
                              account.companySubscription.amountMinor ??
                              businessSuiteAnnualMinor,
                        ),
                      ),
                icon: Icon(
                  account.isVerified
                      ? Icons.payments_outlined
                      : Icons.lock_outline,
                ),
                label: AppText(
                  account.companySubscriptionActive
                      ? 'Subscription active'
                      : account.isVerified
                      ? 'Pay annual subscription'
                      : 'View subscription plan',
                ),
              )
            else
              const AppText(
                'Only company owners and admins can manage the subscription.',
                style: TextStyle(fontSize: 12),
              ),
          ],
        );
      },
    );
  }
}
