import 'package:material_ui/material_ui.dart';

import '../../data/account_store.dart';
import '../../data/business_suite.dart';
import '../../data/payment_data.dart';
import '../../l10n/enum_labels.dart';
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
            AppText(
              context.l10n.navBusinessSuitePro,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            AppText(
              context.l10n.perYear(
                egp(
                  account.companySubscription.amountMinor ??
                      businessSuiteAnnualMinor,
                ),
              ),
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            AppText(
              account.companySubscriptionActive
                  ? context.l10n.companyActiveBusinessSuitePro
                  : account.isVerified
                  ? context.l10n.profileAwaitingPaymentStatus(
                      localizedEnumLabel(
                        context,
                        account.companySubscription.status,
                      ),
                    )
                  : context.l10n.companyLockedLegalApproval,
            ),
            AppText(context.l10n.profileexclusiveHiringDashboardUnlimitedPosts),
            const SizedBox(height: 10),
            AppText(
              context.l10n.profileSubscriptionStart(
                account.companySubscription.startsAt == null
                    ? '—'
                    : MaterialLocalizations.of(
                        context,
                      ).formatMediumDate(account.companySubscription.startsAt!),
              ),
            ),
            AppText(
              account.companySubscriptionExpiresAt == null
                  ? context.l10n.companyExpirationRenewal
                  : context.l10n.profileSubscriptionRenewal(
                      MaterialLocalizations.of(
                        context,
                      ).formatMediumDate(account.companySubscriptionExpiresAt!),
                    ),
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
              AppText(
                context.l10n.companyonlyCompanyOwnersAndAdmins,
                style: const TextStyle(fontSize: 12),
              ),
          ],
        );
      },
    );
  }
}
